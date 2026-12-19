import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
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
      server = id(5);
  const from = '2026-12-01', to = '2026-12-04';
  final now = DateTime.utc(2026, 12, 4, 10);
  late AppDatabase db;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendanceHistoryLocalDataSource local;

  api.AttendanceHistoryRecord record({
    String? recordId,
    String? membership,
    String day = to,
    int checkInHour = 5,
    int version = 1,
    bool approved = false,
    bool legacy = false,
  }) => api.AttendanceHistoryRecord(
    (v) => v
      ..serverAttendanceId = recordId ?? server
      ..businessMembershipId = membership ?? member
      ..businessLocationId = location
      ..workDate = day
      ..timezoneAtEvent = legacy ? null : 'Asia/Aden'
      ..checkInReportedAt =
          '${day}T${checkInHour.toString().padLeft(2, '0')}:00:00Z'
      ..checkInReceivedAt =
          '${day}T${checkInHour.toString().padLeft(2, '0')}:01:00Z'
      ..checkInSource = api.AttendanceHistoryRecordCheckInSourceEnum.kiosk
      ..checkInTimeTrusted = false
      ..checkInApprovalStatus = approved
          ? api.AttendanceHistoryRecordCheckInApprovalStatusEnum.approved
          : api.AttendanceHistoryRecordCheckInApprovalStatusEnum.pending
      ..checkInAt = approved
          ? '${day}T${checkInHour.toString().padLeft(2, '0')}:00:00Z'
          : null
      ..checkInApprovedByUserId = approved ? id(8) : null
      ..checkInApprovedAt = approved
          ? '${day}T${(checkInHour + 1).toString().padLeft(2, '0')}:00:00Z'
          : null
      ..checkOutTimeTrusted = false
      ..checkOutApprovalStatus =
          api.AttendanceHistoryRecordCheckOutApprovalStatusEnum.pending
      ..recordedByUserId = owner
      ..requiresReview = !approved
      ..version = version
      ..createdAt = '${day}T${checkInHour.toString().padLeft(2, '0')}:01:00Z'
      ..updatedAt = approved
          ? '${day}T${(checkInHour + 1).toString().padLeft(2, '0')}:00:00Z'
          : '${day}T${checkInHour.toString().padLeft(2, '0')}:01:00Z'
      ..receipts.clear(),
  );
  api.AttendanceHistory response(List<api.AttendanceHistoryRecord> rows) =>
      api.AttendanceHistory(
        (v) => v
          ..schemaVersion = api.AttendanceHistorySchemaVersionEnum.number1
          ..complete = true
          ..businessId = business
          ..ownerUserId = owner
          ..generatedAt = '2026-12-04T09:00:00Z'
          ..recordCount = rows.length
          ..records.replace(rows)
          ..fromWorkDate = from
          ..toWorkDate = to,
      );
  Future<AttendanceHistoryImportResult> apply(
    api.AttendanceHistory data, {
    AccountSessionLease? lease,
  }) => local.importHistory(
    lease: lease ?? fence.capture(),
    businessId: business,
    fromWorkDate: from,
    toWorkDate: to,
    history: data,
  );
  Future<List<AttendanceRecord>> rows() =>
      db.select(db.attendanceRecords).get();
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    local = AttendanceHistoryLocalDataSource(db, clock: () => now);
  });
  tearDown(() async => db.close());

  test(
    'imports server history including former member absent from cache',
    () async {
      final result = await apply(response([record()]));
      final row = (await rows()).single;
      expect(result.inserted, 1);
      expect(result.hasDeferred, false);
      expect(row.id, server);
      expect(row.serverAttendanceId, server);
      expect(row.ownerUserId, owner);
      expect(row.checkInAt, isNull);
      expect(row.checkInReportedAt?.toUtc(), DateTime.utc(2026, 12, 4, 5));
      expect(await db.select(db.syncOperations).get(), isEmpty);
    },
  );
  test(
    'restore persists an unpaired checkout under the active owner',
    () async {
      final event = api.AttendanceRestoreEvent(
        (v) => v
          ..sequence = 7
          ..serverEventId = id(20)
          ..idempotencyKey = 'attendance:check_out:${id(21)}'
          ..clientAttendanceId = id(21)
          ..businessMembershipId = member
          ..businessLocationId = location
          ..timezoneAtEvent = 'Asia/Aden'
          ..workDate = to
          ..operation = api.AttendanceRestoreEventOperationEnum.checkOut
          ..reportedAt = '2026-12-04T13:00:00Z'
          ..source_ = api.AttendanceRestoreEventSource_Enum.kiosk
          ..payloadSha256 =
              'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
          ..acceptedVersion = 1
          ..acceptedAt = '2026-12-04T13:01:00Z'
          ..serverAttendanceIdAtAccept = null
          ..attendanceRecordId = null,
      );
      final page = api.AttendanceRestorePage(
        (v) => v
          ..schemaVersion = api.AttendanceRestorePageSchemaVersionEnum.number1
          ..complete = true
          ..businessId = business
          ..ownerUserId = owner
          ..generatedAt = '2026-12-04T09:00:00Z'
          ..fromWorkDate = from
          ..toWorkDate = to
          ..pageSize = 100
          ..hasMore = false
          ..nextCursor = null
          ..events.replace([event])
          ..records.clear(),
      );

      final result = await local.importRestorePage(
        lease: fence.capture(),
        businessId: business,
        page: page,
        requestedFromWorkDate: from,
        requestedToWorkDate: to,
      );
      final saved = await db.select(db.attendanceRestoreEvents).getSingle();

      expect(result.unlinkedEvents, 1);
      expect(result.hasDeferred, isTrue);
      expect(saved.ownerUserId, owner);
      expect(saved.businessId, business);
      expect(saved.serverEventId, id(20));
      expect(saved.attendanceRecordId, isNull);
    },
  );
  test('higher version applies approval to linked server record', () async {
    await apply(response([record()]));
    final result = await apply(response([record(version: 2, approved: true)]));
    final row = (await rows()).single;
    expect(result.updated, 1);
    expect(row.version, 2);
    expect(row.checkInApprovalStatus, 'approved');
    expect(row.requiresReview, false);
    expect(row.checkInAt?.toUtc(), DateTime.utc(2026, 12, 4, 5));
  });
  test('older and same versions do not replace a newer record', () async {
    await apply(response([record(version: 2, approved: true)]));
    final before = await rows();
    expect((await apply(response([record()]))).unchanged, 1);
    expect((await apply(response([record(version: 2)]))).unchanged, 1);
    expect(await rows(), before);
  });
  test(
    'locally approved record and outbox are preserved while queued',
    () async {
      await AttendanceLocalDataSource(db).persistValidatedCheckIn(
        lease: fence.capture(),
        id: id(10),
        membershipId: member,
        locationId: location,
        timezone: 'Asia/Aden',
        workDate: to,
        reportedAt: now,
      );
      final before = await rows();
      final queue = await db.select(db.syncOperations).get();
      final result = await apply(response([record()]));
      expect(result.inserted, 1);
      expect(result.pending, 0);
      expect(result.hasDeferred, false);
      expect(await rows(), hasLength(before.length + 1));
      expect(await db.select(db.syncOperations).get(), queue);
    },
  );
  test(
    'server pending history does not demote a locally approved punch',
    () async {
      final localId = id(10);
      final reported = DateTime.utc(2026, 12, 4, 5);
      await AttendanceLocalDataSource(db).persistValidatedCheckIn(
        lease: fence.capture(),
        id: localId,
        membershipId: member,
        locationId: location,
        timezone: 'Asia/Aden',
        workDate: to,
        reportedAt: reported,
      );
      await (db.update(
        db.attendanceRecords,
      )..where((row) => row.id.equals(localId))).write(
        AttendanceRecordsCompanion(
          serverAttendanceId: Value(server),
          checkInReceivedAt: Value(DateTime.utc(2026, 12, 4, 5, 1)),
        ),
      );
      await db.delete(db.syncOperations).go();

      final result = await apply(response([record(version: 2)]));
      final saved = (await rows()).single;

      expect(result.updated, 1);
      expect(saved.serverAttendanceId, server);
      expect(saved.checkInAt?.toUtc(), reported);
      expect(saved.checkInTimeTrusted, isTrue);
      expect(saved.checkInApprovalStatus, 'approved');
      expect(saved.checkInApprovedByUserId, owner);
      expect(saved.requiresReview, isFalse);
      expect(saved.version, 2);
    },
  );
  test(
    'same-date record from another account is preserved and not matched',
    () async {
      session = makeSession(id(90));
      await AttendanceLocalDataSource(db).persistValidatedCheckIn(
        lease: fence.capture(),
        id: id(10),
        membershipId: member,
        locationId: location,
        timezone: 'Asia/Aden',
        workDate: to,
        reportedAt: now,
      );
      final before = await rows();
      session = makeSession(owner);
      final result = await apply(response([record()]));
      expect(result.inserted, 1);
      expect(result.collisions, 0);
      final after = await rows();
      expect(after, hasLength(before.length + 1));
      expect(after.firstWhere((row) => row.id == id(10)), before.single);
    },
  );
  test(
    'legacy null timezone is deferred without fabricating a timezone',
    () async {
      final result = await apply(response([record(legacy: true)]));
      expect(result.unsupportedLegacy, 1);
      expect(result.hasDeferred, true);
      expect(await rows(), isEmpty);
    },
  );
  test('empty history does not delete local records', () async {
    await apply(response([record()]));
    final before = await rows();
    expect((await apply(response([]))).inserted, 0);
    expect(await rows(), before);
  });
  test('invalid response scope or completeness is rejected', () async {
    final good = response([record()]);
    await expectLater(
      apply(good.rebuild((v) => v.ownerUserId = id(90))),
      throwsStateError,
    );
    await expectLater(
      apply(good.rebuild((v) => v.businessId = id(90))),
      throwsStateError,
    );
    await expectLater(
      apply(good.rebuild((v) => v.complete = false)),
      throwsStateError,
    );
    await expectLater(
      apply(good.rebuild((v) => v.recordCount = 2)),
      throwsStateError,
    );
    expect(await rows(), isEmpty);
  });
  test('wrong range or out of range record is rejected', () async {
    await expectLater(
      apply(response([record()]).rebuild((v) => v.fromWorkDate = '2026-11-30')),
      throwsStateError,
    );
    await expectLater(
      apply(response([record(day: '2026-12-05')])),
      throwsStateError,
    );
    expect(await rows(), isEmpty);
  });
  test(
    'duplicate ids are rejected while distinct periods may share a date',
    () async {
      await expectLater(
        apply(response([record(), record()])),
        throwsStateError,
      );
      expect(await rows(), isEmpty);

      final result = await apply(
        response([record(), record(recordId: id(20), checkInHour: 12)]),
      );
      expect(result.inserted, 2);
      final saved = await rows();
      expect(saved, hasLength(2));
      expect(saved.map((row) => row.workDate).toSet(), {to});
    },
  );
  test('stale lease cannot import history', () async {
    final lease = fence.capture();
    session = makeSession(id(90));
    await expectLater(
      apply(response([record()]), lease: lease),
      throwsStateError,
    );
    expect(await rows(), isEmpty);
  });
  test('invalid later row rolls back earlier insert', () async {
    final invalid = record(
      recordId: id(20),
      membership: id(21),
    ).rebuild((v) => v.checkInReportedAt = null);
    await expectLater(apply(response([record(), invalid])), throwsA(anything));
    expect(await rows(), isEmpty);
  });
  test('immutable original evidence cannot be changed', () async {
    await apply(response([record()]));
    final before = await rows();
    final invalid = record(
      version: 2,
    ).rebuild((v) => v.checkInReportedAt = '2026-12-04T05:02:00Z');
    await expectLater(apply(response([invalid])), throwsA(anything));
    expect(await rows(), before);
  });
}
