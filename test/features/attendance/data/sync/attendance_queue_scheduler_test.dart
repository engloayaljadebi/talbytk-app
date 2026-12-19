import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_outbox_local_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;
import 'package:talbytk/features/attendance/data/sync/attendance_queue_scheduler.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_retry_policy.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_push_remote_datasource.dart';

import '../datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final owner = id(1),
      business = id(2),
      member = id(3),
      location = id(4),
      client = id(5),
      server = id(6);
  final inKey = 'attendance:check_in:$client',
      outKey = 'attendance:check_out:$client';
  final inTime = DateTime.utc(2026, 12, 4, 5),
      outTime = DateTime.utc(2026, 12, 4, 13);
  late AppDatabase db;
  late AttendanceLocalDataSource local;
  late AttendanceOutboxLocalDataSource outbox;
  late AttendanceQueueScheduler scheduler;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    outbox = AttendanceOutboxLocalDataSource(db);
    scheduler = AttendanceQueueScheduler(db);
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: owner,
            businessMembershipId: member,
            userId: id(7),
            businessId: business,
            status: 'active',
            roleCodesJson: '["staff"]',
            joinedAt: inTime,
            cacheExpiresAt: outTime.add(const Duration(days: 1)),
            lastSyncedAt: inTime,
          ),
        );
    await local.persistValidatedCheckIn(
      lease: fence.capture(),
      id: client,
      membershipId: member,
      locationId: location,
      timezone: 'Asia/Aden',
      workDate: '2026-12-04',
      reportedAt: inTime,
    );
  });
  tearDown(() async => db.close());
  Future<AttendanceQueuedEvent> prepare() => outbox.prepare(
    lease: fence.capture(),
    businessId: business,
    operationId: inKey,
  );
  api.AttendanceEventReceipt receipt({bool unlinked = false}) =>
      api.AttendanceEventReceipt(
        (b) => b
          ..idempotencyKey = inKey
          ..clientAttendanceId = client
          ..operation = api.AttendanceEventReceiptOperationEnum.checkIn
          ..serverAttendanceId = unlinked ? null : server
          ..serverEventId = id(7)
          ..sequence = 1
          ..payloadSha256 =
              'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
          ..acceptedVersion = 1
          ..acceptedAt = '2026-12-04T05:01:00Z'
          ..replayed = false,
      );
  Future<void> ack(AttendanceQueuedEvent ticket, {bool unlinked = false}) =>
      outbox.acknowledge(
        lease: fence.capture(),
        ticket: ticket,
        receipt: receipt(unlinked: unlinked),
      );
  Future<List<SyncOperation>> queue() => db.select(db.syncOperations).get();
  Future<void> checkout() async {
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: client,
      reportedAt: outTime,
    );
  }

  Future<List<AttendanceScheduledEvent>> due({
    DateTime? now,
    String? scope,
    AccountSessionLease? lease,
    int limit = 25,
  }) => scheduler.due(
    lease: lease ?? fence.capture(),
    businessId: scope ?? business,
    now: now ?? outTime,
    limit: limit,
  );
  Future<AttendanceRetryDecision> fail(
    AttendanceScheduledEvent event,
    Object error, {
    DateTime? now,
    AccountSessionLease? lease,
  }) => scheduler.recordFailure(
    lease: lease ?? fence.capture(),
    event: event,
    failure: error,
    now: now ?? outTime,
  );
  Future<void> patch(SyncOperationsCompanion values) async {
    await (db.update(
      db.syncOperations,
    )..where((t) => t.id.equals(inKey))).write(values);
  }

  test(
    'selects only due owned attendance and leaves database unchanged',
    () async {
      final before = await queue();
      final event = (await due()).single;
      expect(event.operationId, inKey);
      expect(event.previousFailures, 0);
      expect(event.businessId, business);
      expect(await queue(), before);
    },
  );
  test('checkout is not due until check-in acknowledgment', () async {
    await checkout();
    expect((await due()).single.operationId, inKey);
    await ack(await prepare());
    expect((await due()).single.operationId, outKey);
  });
  test('unlinked accepted check-in makes its checkout eligible', () async {
    await checkout();
    expect((await due()).single.operationId, inKey);

    await ack(await prepare(), unlinked: true);

    expect((await due()).single.operationId, outKey);
  });
  test('retry persists original envelope and exponential deadline', () async {
    final before = (await queue()).single;
    final event = (await due()).single;
    final decision = await fail(event, const AttendancePushFailure(null));
    final saved = (await queue()).single;
    expect(decision.disposition, AttendanceRetryDisposition.retryLater);
    expect(saved.payloadJson, before.payloadJson);
    expect(saved.id, before.id);
    expect(saved.status, SyncOperationStatuses.retrying);
    expect(saved.attempts, 1);
    expect(saved.lastError, 'transport_unavailable');
    expect(
      saved.nextAttemptAt?.toUtc(),
      outTime.add(const Duration(seconds: 10)),
    );
    expect(await due(now: outTime.add(const Duration(seconds: 9))), isEmpty);
    final later = outTime.add(const Duration(seconds: 10));
    await fail(
      (await due(now: later)).single,
      const AttendancePushFailure(503),
      now: later,
    );
    expect(
      (await queue()).single.nextAttemptAt?.toUtc(),
      later.add(const Duration(seconds: 20)),
    );
  });
  test('rate limit persists conservative rounded deadline', () async {
    final now = outTime.add(const Duration(milliseconds: 123));
    await fail(
      (await due(now: now)).single,
      const AttendancePushFailure(429),
      now: now,
    );
    expect(
      (await queue()).single.nextAttemptAt?.toUtc(),
      outTime.add(const Duration(seconds: 61)),
    );
  });
  test('conflict holds original operation without automatic retry', () async {
    final before = (await queue()).single;
    final result = await fail(
      (await due()).single,
      const AttendancePushFailure(409, code: 'attendance_already_exists'),
    );
    final saved = (await queue()).single;
    expect(result.disposition, AttendanceRetryDisposition.reconcile);
    expect(saved.status, SyncOperationStatuses.permanentFailure);
    expect(saved.lastError, 'attendance_already_exists');
    expect(saved.nextAttemptAt, isNull);
    expect(saved.payloadJson, before.payloadJson);
    expect(await due(), isEmpty);
  });
  test('authentication hold retains queue', () async {
    await fail((await due()).single, const AttendancePushFailure(401));
    expect((await queue()).single.lastError, 'authentication_required');
    expect(await due(), isEmpty);
  });
  test(
    'local error is sanitized and not treated as server rejection',
    () async {
      final result = await fail(
        (await due()).single,
        StateError('sensitive payload'),
      );
      expect(result.disposition, AttendanceRetryDisposition.blocked);
      expect((await queue()).single.lastError, 'local_or_session_blocked');
      expect(await due(), isEmpty);
    },
  );
  test('wrong business and absent membership are deferred unchanged', () async {
    final before = await queue();
    expect(await due(scope: id(9)), isEmpty);
    await db.delete(db.businessMembershipCacheRecords).go();
    expect(await due(), isEmpty);
    expect(await queue(), before);
  });
  test('foreign account and stale lease cannot update selection', () async {
    final lease = fence.capture();
    final event = (await due(lease: lease)).single;
    final before = await queue();
    session = makeSession(id(9));
    expect(await due(), isEmpty);
    await expectLater(
      fail(event, const AttendancePushFailure(503), lease: lease),
      throwsStateError,
    );
    await expectLater(
      fail(event, const AttendancePushFailure(503)),
      throwsStateError,
    );
    expect(await queue(), before);
  });
  test('stale selection cannot overwrite newer retry metadata', () async {
    final event = (await due()).single;
    await fail(event, const AttendancePushFailure(503));
    final saved = await queue();
    await expectLater(
      fail(event, const AttendancePushFailure(503)),
      throwsStateError,
    );
    expect(await queue(), saved);
  });
  test('accepted event cannot be recreated by failure recording', () async {
    final event = (await due()).single;
    await ack(await prepare());
    await expectLater(
      fail(event, const AttendancePushFailure(503)),
      throwsStateError,
    );
    expect(await queue(), isEmpty);
  });
  test(
    'other entity operations are untouched and future retries excluded',
    () async {
      await db
          .into(db.syncOperations)
          .insert(
            SyncOperationsCompanion.insert(
              id: 'order-example',
              ownerUserId: Value(owner),
              entityType: 'order',
              entityId: 'order-id',
              operation: 'create',
              payloadJson: '{}',
              createdAt: inTime,
            ),
          );
      await patch(
        SyncOperationsCompanion(
          status: const Value(SyncOperationStatuses.retrying),
          nextAttemptAt: Value(outTime.add(const Duration(minutes: 1))),
        ),
      );
      final before = await queue();
      expect(await due(), isEmpty);
      expect(await queue(), before);
      expect(
        (await due(
          now: outTime.add(const Duration(minutes: 1)),
          limit: 1,
        )).single.operationId,
        inKey,
      );
    },
  );
  test('invalid batch limit or business is rejected', () async {
    await expectLater(due(limit: 0), throwsArgumentError);
    await expectLater(due(limit: 101), throwsArgumentError);
    await expectLater(due(scope: 'bad'), throwsArgumentError);
  });
  test(
    'delayed checkout blocks next period check-in for same membership until acknowledged',
    () async {
      await ack(await prepare(), unlinked: true);
      await checkout();
      final outEvent = (await due()).single;
      expect(outEvent.operationId, outKey);

      // Simulate temporary failure on period 1 checkout.
      await fail(outEvent, const AttendancePushFailure(503));
      expect(await due(), isEmpty);

      // Enqueue period 2 check-in for the same membership.
      final rec2 = id(99);
      final in2Key = 'attendance:check_in:$rec2';
      final in2Time = outTime.add(const Duration(minutes: 5));
      await local.persistValidatedCheckIn(
        lease: fence.capture(),
        id: rec2,
        membershipId: member,
        locationId: location,
        timezone: 'Asia/Aden',
        workDate: '2026-12-04',
        reportedAt: in2Time,
      );

      // Period 2 check-in must wait while period 1 checkout is retrying.
      expect(await due(), isEmpty);

      // Once period 1 checkout is due and acknowledged, period 2 check-in becomes due.
      final retryAt = outTime.add(const Duration(seconds: 10));
      final retriedOut = (await due(now: retryAt)).single;
      expect(retriedOut.operationId, outKey);
      final preparedOut = await outbox.prepare(
        lease: fence.capture(),
        businessId: business,
        operationId: outKey,
      );
      await outbox.acknowledge(
        lease: fence.capture(),
        ticket: preparedOut,
        receipt: api.AttendanceEventReceipt(
          (b) => b
            ..idempotencyKey = outKey
            ..clientAttendanceId = client
            ..operation = api.AttendanceEventReceiptOperationEnum.checkOut
            ..serverAttendanceId = server
            ..serverEventId = id(8)
            ..sequence = 2
            ..payloadSha256 =
                'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'
            ..acceptedVersion = 2
            ..acceptedAt = '2026-12-04T13:01:00Z'
            ..replayed = false,
        ),
      );

      final nextDue = await due(now: retryAt);
      expect(nextDue.single.operationId, in2Key);
    },
  );
  test(
    'attendance_period_open schedules retry instead of permanent failure',
    () async {
      final event = (await due()).single;
      final decision = await fail(
        event,
        const AttendancePushFailure(409, code: 'attendance_period_open'),
      );
      final saved = (await queue()).single;
      expect(decision.disposition, AttendanceRetryDisposition.retryLater);
      expect(saved.status, SyncOperationStatuses.retrying);
      expect(saved.lastError, 'attendance_period_open');
      expect(
        saved.nextAttemptAt?.toUtc(),
        outTime.add(const Duration(seconds: 10)),
      );
    },
  );
}
