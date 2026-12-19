import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_receipt_reconciler.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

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
  late AttendanceReceiptReconciler reconciler;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    reconciler = AttendanceReceiptReconciler(db);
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
  api.AttendanceHistoryReceipt proof({bool checkout = false}) =>
      api.AttendanceHistoryReceipt(
        (b) => b
          ..idempotencyKey = checkout ? outKey : inKey
          ..clientAttendanceId = client
          ..operation = checkout
              ? api.AttendanceHistoryReceiptOperationEnum.checkOut
              : api.AttendanceHistoryReceiptOperationEnum.checkIn
          ..acceptedVersion = checkout ? 2 : 1
          ..serverEventId = checkout ? id(8) : id(7)
          ..sequence = checkout ? 2 : 1
          ..payloadSha256 =
              'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
          ..acceptedAt = checkout
              ? '2026-12-04T13:01:00Z'
              : '2026-12-04T05:01:00Z',
      );
  api.AttendanceHistoryRecord record({
    String? recordId,
    bool checkout = false,
    bool noReceipt = false,
  }) => api.AttendanceHistoryRecord(
    (v) => v
      ..serverAttendanceId = recordId ?? server
      ..businessMembershipId = member
      ..businessLocationId = location
      ..workDate = '2026-12-04'
      ..timezoneAtEvent = 'Asia/Aden'
      ..checkInAt = '2026-12-04T05:00:00Z'
      ..checkInReportedAt = '2026-12-04T05:00:00Z'
      ..checkInReceivedAt = '2026-12-04T05:01:00Z'
      ..checkInSource = api.AttendanceHistoryRecordCheckInSourceEnum.kiosk
      ..checkInTimeTrusted = true
      ..checkInApprovalStatus =
          api.AttendanceHistoryRecordCheckInApprovalStatusEnum.approved
      ..checkInApprovedByUserId = owner
      ..checkInApprovedAt = '2026-12-04T05:00:00Z'
      ..checkOutReportedAt = checkout ? '2026-12-04T13:00:00Z' : null
      ..checkOutReceivedAt = checkout ? '2026-12-04T13:01:00Z' : null
      ..checkOutAt = checkout ? '2026-12-04T13:00:00Z' : null
      ..checkOutSource = checkout
          ? api.AttendanceHistoryRecordCheckOutSourceEnum.kiosk
          : null
      ..checkOutTimeTrusted = checkout
      ..checkOutApprovalStatus =
          api.AttendanceHistoryRecordCheckOutApprovalStatusEnum.approved
      ..checkOutApprovedByUserId = checkout ? owner : null
      ..checkOutApprovedAt = checkout ? '2026-12-04T13:00:00Z' : null
      ..recordedByUserId = owner
      ..requiresReview = false
      ..version = checkout ? 2 : 1
      ..createdAt = '2026-12-04T05:01:00Z'
      ..updatedAt = checkout ? '2026-12-04T13:01:00Z' : '2026-12-04T05:01:00Z'
      ..receipts.replace(
        noReceipt
            ? <api.AttendanceHistoryReceipt>[]
            : [proof(), if (checkout) proof(checkout: true)],
      ),
  );
  api.AttendanceHistory history(
    api.AttendanceHistoryRecord r, {
    List<api.AttendanceHistoryRecord> additional = const [],
  }) {
    final records = [r, ...additional];
    return api.AttendanceHistory(
      (v) => v
        ..schemaVersion = api.AttendanceHistorySchemaVersionEnum.number1
        ..complete = true
        ..businessId = business
        ..ownerUserId = owner
        ..generatedAt = '2026-12-04T14:00:00Z'
        ..recordCount = records.length
        ..records.replace(records)
        ..fromWorkDate = '2026-12-04'
        ..toWorkDate = '2026-12-04',
    );
  }

  Future<bool> apply(
    api.AttendanceHistory data, {
    String? key,
    AccountSessionLease? lease,
  }) => reconciler.reconcile(
    lease: lease ?? fence.capture(),
    businessId: business,
    operationId: key ?? inKey,
    history: data,
    now: DateTime.utc(2026, 12, 4, 15),
  );
  Future<AttendanceRecord> row() => db.select(db.attendanceRecords).getSingle();
  Future<List<SyncOperation>> queue() => db.select(db.syncOperations).get();
  Future<void> hold([String reason = 'unverified_success_receipt']) async {
    await (db.update(
      db.syncOperations,
    )..where((t) => t.id.equals(inKey))).write(
      SyncOperationsCompanion(
        status: const Value(SyncOperationStatuses.permanentFailure),
        lastError: Value(reason),
      ),
    );
  }

  Future<void> checkout() async {
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: client,
      reportedAt: outTime,
    );
  }

  test('lost check-in response settles only the matching operation', () async {
    expect(await apply(history(record())), true);
    expect(await queue(), isEmpty);
    final saved = await row();
    expect(saved.serverAttendanceId, server);
    expect(saved.checkInAt?.toUtc(), inTime);
    expect(saved.checkInReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 5, 1));
  });
  test('held event can be settled by matching history proof', () async {
    await hold();
    expect(await apply(history(record())), true);
    expect(await queue(), isEmpty);
  });
  test(
    'absence of receipt cannot settle a matching employee and date',
    () async {
      final before = await queue();
      final saved = await row();
      expect(await apply(history(record(noReceipt: true))), false);
      expect(await queue(), before);
      expect(await row(), saved);
    },
  );
  test('checkout can be settled only after check-in', () async {
    await checkout();
    final data = history(record(checkout: true));
    await expectLater(apply(data, key: outKey), throwsStateError);
    expect((await queue()).length, 2);
    expect(await apply(data), true);
    expect(await apply(data, key: outKey), true);
    expect(await queue(), isEmpty);
    expect((await row()).version, 1);
  });
  test('duplicate reconciliation is a no-op', () async {
    final data = history(record());
    expect(await apply(data), true);
    final saved = await row();
    expect(await apply(data), false);
    expect(await row(), saved);
  });
  test('scope and completeness must match', () async {
    final data = history(record());
    await expectLater(
      apply(data.rebuild((b) => b.ownerUserId = id(90))),
      throwsStateError,
    );
    await expectLater(
      apply(data.rebuild((b) => b.businessId = id(90))),
      throwsStateError,
    );
    await expectLater(
      apply(data.rebuild((b) => b.complete = false)),
      throwsStateError,
    );
    expect((await queue()).length, 1);
  });
  test('changed original reported time cannot settle', () async {
    final before = await queue();
    await expectLater(
      apply(
        history(
          record().rebuild((b) => b.checkInReportedAt = '2026-12-04T05:00:01Z'),
        ),
      ),
      throwsStateError,
    );
    expect(await queue(), before);
  });
  test('receipt time must equal server received evidence', () async {
    await expectLater(
      apply(
        history(
          record().rebuild((b) => b.checkInReceivedAt = '2026-12-04T05:02:00Z'),
        ),
      ),
      throwsStateError,
    );
    expect((await queue()).length, 1);
  });
  test('wrong client or version cannot settle', () async {
    final r = record();
    await expectLater(
      apply(
        history(
          r.rebuild(
            (b) => b.receipts.replace([
              proof().rebuild((p) => p.clientAttendanceId = id(90)),
            ]),
          ),
        ),
      ),
      throwsStateError,
    );
    await expectLater(
      apply(
        history(
          r.rebuild(
            (b) => b.receipts.replace([
              proof().rebuild((p) => p.acceptedVersion = 2),
            ]),
          ),
        ),
      ),
      throwsStateError,
    );
    expect((await queue()).length, 1);
  });
  test('duplicate receipt key fails closed', () async {
    await expectLater(
      apply(
        history(
          record().rebuild((b) => b.receipts.replace([proof(), proof()])),
        ),
      ),
      throwsStateError,
    );
    expect((await queue()).length, 1);
  });
  test(
    'reconciles one period while history includes another on the same day',
    () async {
      final settled = await apply(
        history(
          record(),
          additional: [record(recordId: id(90), noReceipt: true)],
        ),
      );
      expect(settled, isTrue);
      expect(await queue(), isEmpty);
      expect((await row()).serverAttendanceId, server);
    },
  );
  test('stale lease cannot settle', () async {
    final lease = fence.capture();
    session = makeSession(id(90));
    await expectLater(apply(history(record()), lease: lease), throwsStateError);
    expect((await queue()).length, 1);
  });
  test('idempotency conflict stays held for manual investigation', () async {
    await hold('idempotency_conflict');
    final before = await queue();
    await expectLater(apply(history(record())), throwsStateError);
    expect(await queue(), before);
  });
  test(
    'failed acknowledgment restores held status and original record',
    () async {
      await hold();
      final before = await queue();
      final saved = await row();
      await db.customStatement(
        "CREATE TRIGGER deny_attendance_ack BEFORE DELETE ON sync_operations WHEN OLD.entity_type = 'attendance' BEGIN SELECT RAISE(ABORT, 'test rollback'); END;",
      );
      await expectLater(apply(history(record())), throwsA(anything));
      expect(await queue(), before);
      expect(await row(), saved);
    },
  );
}
