import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_outbox_local_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import 'attendance_local_datasource_test.dart' show makeSession;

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
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    outbox = AttendanceOutboxLocalDataSource(db);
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
  Future<AttendanceQueuedEvent> prepare({
    String? key,
    String? scope,
    AccountSessionLease? lease,
  }) => outbox.prepare(
    lease: lease ?? fence.capture(),
    businessId: scope ?? business,
    operationId: key ?? inKey,
  );
  api.AttendanceEventReceipt receipt({
    bool checkout = false,
    bool replayed = false,
    bool unlinked = false,
    String? serverId,
    int? version,
    String? time,
    String? key,
  }) => api.AttendanceEventReceipt(
    (b) => b
      ..idempotencyKey = key ?? (checkout ? outKey : inKey)
      ..clientAttendanceId = client
      ..operation = checkout
          ? api.AttendanceEventReceiptOperationEnum.checkOut
          : api.AttendanceEventReceiptOperationEnum.checkIn
      ..serverAttendanceId = unlinked ? null : serverId ?? server
      ..serverEventId = id(checkout ? 8 : 7)
      ..sequence = checkout ? 3 : 1
      ..payloadSha256 =
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
      ..acceptedVersion = version ?? (checkout ? 3 : 1)
      ..acceptedAt =
          time ?? (checkout ? '2026-12-04T13:01:00Z' : '2026-12-04T05:01:00Z')
      ..replayed = replayed,
  );
  Future<void> ack(
    AttendanceQueuedEvent ticket, {
    api.AttendanceEventReceipt? r,
    AccountSessionLease? lease,
  }) => outbox.acknowledge(
    lease: lease ?? fence.capture(),
    ticket: ticket,
    receipt: r ?? receipt(),
  );
  Future<AttendanceRecord> row() => db.select(db.attendanceRecords).getSingle();
  Future<List<SyncOperation>> queue() => db.select(db.syncOperations).get();
  Future<void> checkout() async {
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: client,
      reportedAt: outTime,
    );
  }

  test(
    'prepare returns original envelope and does not change database',
    () async {
      final before = await queue();
      final t = await prepare();
      expect(t.operationId, inKey);
      expect(t.expectedServerAttendanceId, isNull);
      expect(t.payload['reported_at'], inTime.toIso8601String());
      expect(() => t.payload['pin'] = '1234', throwsUnsupportedError);
      expect(await queue(), before);
    },
  );
  test(
    'acknowledgment records evidence and consumes only accepted event',
    () async {
      await checkout();
      await ack(await prepare());
      final saved = await row();
      expect(saved.serverAttendanceId, server);
      expect(saved.checkInReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 5, 1));
      expect(saved.checkInAt?.toUtc(), inTime);
      expect(saved.checkInTimeTrusted, true);
      expect(saved.checkInApprovalStatus, 'approved');
      expect(saved.requiresReview, false);
      expect(saved.checkOutReportedAt?.toUtc(), outTime);
      expect((await queue()).single.id, outKey);
    },
  );
  test('checkout blocked before accepted check-in', () async {
    await checkout();
    await expectLater(prepare(key: outKey), throwsStateError);
    expect((await queue()).length, 2);
  });
  test('checkout receipt leaves full record version for history', () async {
    await checkout();
    await ack(await prepare());
    final t = await prepare(key: outKey);
    expect(t.expectedServerAttendanceId, server);
    await ack(t, r: receipt(checkout: true));
    final saved = await row();
    expect(saved.version, 1);
    expect(saved.checkOutReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 13, 1));
    expect(saved.checkOutAt?.toUtc(), outTime);
    expect(saved.checkOutTimeTrusted, true);
    expect(saved.checkOutApprovalStatus, 'approved');
    expect(await queue(), isEmpty);
  });
  test(
    'unlinked checkout receipt is acknowledged without a record id',
    () async {
      await checkout();
      await ack(await prepare(), r: receipt(unlinked: true));

      final checkoutTicket = await prepare(key: outKey);
      expect(checkoutTicket.expectedServerAttendanceId, isNull);
      await ack(
        checkoutTicket,
        r: receipt(checkout: true, unlinked: true, version: 1),
      );

      final saved = await row();
      expect(saved.serverAttendanceId, isNull);
      expect(saved.checkInReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 5, 1));
      expect(
        saved.checkOutReceivedAt?.toUtc(),
        DateTime.utc(2026, 12, 4, 13, 1),
      );
      expect(await queue(), isEmpty);
      final events = await db.select(db.attendanceRestoreEvents).get();
      expect(events, hasLength(2));
      expect(events.every((event) => event.attendanceRecordId == null), isTrue);
    },
  );
  test('replayed receipt can settle pending event', () async {
    await ack(await prepare(), r: receipt(replayed: true));
    expect(await queue(), isEmpty);
  });
  test('wrong business and missing membership fail closed', () async {
    await expectLater(prepare(scope: id(9)), throwsStateError);
    await db.delete(db.businessMembershipCacheRecords).go();
    await expectLater(prepare(), throwsStateError);
    expect((await queue()).length, 1);
  });
  test('foreign or stale session cannot consume event', () async {
    final lease = fence.capture();
    final t = await prepare(lease: lease);
    session = makeSession(id(9));
    await expectLater(ack(t, lease: lease), throwsStateError);
    await expectLater(ack(t), throwsStateError);
    await expectLater(prepare(), throwsStateError);
    expect((await queue()).length, 1);
  });
  test('receipt mismatch preserves original queue and record', () async {
    final before = await row();
    final t = await prepare();
    await expectLater(ack(t, r: receipt(key: outKey)), throwsStateError);
    await expectLater(ack(t, r: receipt(version: 0)), throwsStateError);
    await expectLater(ack(t, r: receipt(time: 'invalid')), throwsStateError);
    expect(await row(), before);
    expect((await queue()).length, 1);
  });
  test('checkout cannot bind different server record', () async {
    await checkout();
    await ack(await prepare());
    final before = await row();
    await expectLater(
      ack(
        await prepare(key: outKey),
        r: receipt(checkout: true, serverId: id(9)),
      ),
      throwsStateError,
    );
    expect(await row(), before);
    expect((await queue()).single.id, outKey);
  });
  test(
    'linked checkout cannot be acknowledged without its server record',
    () async {
      await checkout();
      await ack(await prepare());
      final before = await row();

      await expectLater(
        ack(
          await prepare(key: outKey),
          r: receipt(checkout: true, unlinked: true, version: 1),
        ),
        throwsStateError,
      );

      expect(await row(), before);
      expect((await queue()).single.id, outKey);
    },
  );
  test('malformed changed payload cannot be acknowledged', () async {
    final t = await prepare();
    await (db.update(db.syncOperations)..where((r) => r.id.equals(inKey)))
        .write(const SyncOperationsCompanion(payloadJson: Value('{}')));
    await expectLater(ack(t), throwsStateError);
    expect((await row()).serverAttendanceId, isNull);
    expect((await queue()).length, 1);
  });
  test('permanent failure is not dispatched automatically', () async {
    await (db.update(
      db.syncOperations,
    )..where((r) => r.id.equals(inKey))).write(
      const SyncOperationsCompanion(
        status: Value(SyncOperationStatuses.permanentFailure),
      ),
    );
    await expectLater(prepare(), throwsStateError);
    expect((await queue()).length, 1);
  });
  test('failed outbox delete rolls back receipt evidence', () async {
    final before = await row();
    final t = await prepare();
    await db.customStatement(
      "CREATE TRIGGER deny_attendance_ack BEFORE DELETE ON sync_operations WHEN OLD.entity_type = 'attendance' BEGIN SELECT RAISE(ABORT, 'test rollback'); END;",
    );
    await expectLater(ack(t), throwsA(anything));
    expect(await row(), before);
    expect((await queue()).length, 1);
  });
  test('accepted event cannot be consumed twice', () async {
    final t = await prepare();
    await ack(t);
    final before = await row();
    await expectLater(ack(t), throwsStateError);
    expect(await row(), before);
    expect(await queue(), isEmpty);
  });
}
