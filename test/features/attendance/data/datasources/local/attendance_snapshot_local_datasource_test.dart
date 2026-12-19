import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import 'attendance_local_datasource_test.dart' show makeSession;

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
String stamp(DateTime t) => '${t.toUtc().toIso8601String().substring(0, 19)}Z';

void main() {
  final owner = id(1);
  final business = id(2);
  final actor = id(3);
  final worker = id(4);
  final employee = id(5);
  final location = id(6);
  final generated = DateTime.utc(2026, 12, 4, 7);
  late DateTime now;
  late AppDatabase db;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendanceSnapshotLocalDataSource local;

  api.AttendanceSnapshot fixture({
    DateTime? at,
    String? account,
    String? actorId,
    String? businessId,
    bool includeWorker = true,
    bool includeSchedule = true,
    bool includeLeave = true,
  }) {
    final g = at ?? generated;
    final a = account ?? owner;
    final b = businessId ?? business;
    final m = actorId ?? actor;
    api.AttendanceSnapshotMembership member(
      String memberId,
      String user,
      String role,
    ) => api.AttendanceSnapshotMembership(
      (v) => v
        ..businessMembershipId = memberId
        ..userId = user
        ..businessId = b
        ..status = api.AttendanceSnapshotMembershipStatusEnum.active
        ..joinedAt = '2026-12-01T00:00:00Z'
        ..attendancePinVersion = 1
        ..pinEnrolled = true
        ..roleCodes.replace([role]),
    );
    final s = api.AttendanceSnapshotSchedule(
      (v) => v
        ..id = id(7)
        ..businessMembershipId = worker
        ..businessLocationId = location
        ..dayOfWeek = 5
        ..isRestDay = false
        ..startsAt = '08:00:00'
        ..endsAt = '16:00:00'
        ..endDayOffset = api.AttendanceSnapshotScheduleEndDayOffsetEnum.number0
        ..effectiveFrom = '2026-12-01'
        ..version = 1
        ..createdAt = '2026-12-01T00:00:00Z'
        ..updatedAt = '2026-12-01T00:00:00Z',
    );
    final l = api.AttendanceSnapshotLeave(
      (v) => v
        ..id = id(8)
        ..businessMembershipId = worker
        ..type = api.AttendanceSnapshotLeaveTypeEnum.annual
        ..startsOn = '2026-12-05'
        ..endsOn = '2026-12-06'
        ..version = 2
        ..createdAt = '2026-12-01T00:00:00Z'
        ..updatedAt = '2026-12-02T00:00:00Z'
        ..deletedAt = '2026-12-02T00:00:00Z',
    );
    return api.AttendanceSnapshot(
      (v) => v
        ..schemaVersion = api.AttendanceSnapshotSchemaVersionEnum.number1
        ..complete = true
        ..businessId = b
        ..ownerUserId = a
        ..actorMembershipId = m
        ..generatedAt = stamp(g)
        ..expiresAt = stamp(g.add(const Duration(hours: 24)))
        ..location.id = location
        ..location.businessId = b
        ..location.name = 'Test shop'
        ..location.timezone = 'Asia/Aden'
        ..memberships.replace([
          member(m, a, 'manager'),
          if (includeWorker) member(worker, employee, 'employee'),
        ])
        ..schedules.replace([if (includeWorker && includeSchedule) s])
        ..leaves.replace([if (includeWorker && includeLeave) l]),
    );
  }

  Future<void> apply(
    api.AttendanceSnapshot snapshot, {
    AccountSessionLease? lease,
    String? target,
  }) => local.replaceSnapshot(
    lease: lease ?? fence.capture(),
    businessId: target ?? business,
    snapshot: snapshot,
  );

  setUp(() {
    now = generated.add(const Duration(minutes: 10));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    local = AttendanceSnapshotLocalDataSource(db, clock: () => now);
  });
  tearDown(() async => db.close());

  test(
    'persists complete snapshot with server freshness and tombstone',
    () async {
      await apply(fixture());
      final ctx = await AttendanceContextLocalDataSource(db).loadForWorkDate(
        lease: fence.capture(),
        businessId: business,
        employeeMembershipId: worker,
        workDate: '2026-12-04',
        now: now,
      );
      expect(ctx.employee.userId, employee);
      expect(ctx.schedules.single.id, id(7));
      expect(ctx.location.lastSyncedAt.toUtc(), generated);
      expect(
        ctx.location.cacheExpiresAt.toUtc(),
        generated.add(const Duration(hours: 24)),
      );
      expect(
        (await db.select(db.employeeLeaveRecords).get()).single.deletedAt,
        isNotNull,
      );
    },
  );

  test(
    'replaces obsolete context without touching pending attendance or outbox',
    () async {
      await apply(fixture());
      await AttendanceLocalDataSource(db).persistValidatedCheckIn(
        lease: fence.capture(),
        id: id(9),
        membershipId: worker,
        locationId: location,
        timezone: 'Asia/Aden',
        workDate: '2026-12-04',
        reportedAt: now,
      );
      final records = await db.select(db.attendanceRecords).get();
      final outbox = await db.select(db.syncOperations).get();
      await apply(
        fixture(
          at: generated.add(const Duration(seconds: 1)),
          includeWorker: false,
        ),
      );
      expect(
        (await db.select(db.businessMembershipCacheRecords).get())
            .single
            .businessMembershipId,
        actor,
      );
      expect(await db.select(db.employeeWorkScheduleRecords).get(), isEmpty);
      expect(await db.select(db.employeeLeaveRecords).get(), isEmpty);
      expect(await db.select(db.attendanceRecords).get(), records);
      expect(await db.select(db.syncOperations).get(), outbox);
    },
  );

  test('older and same-second snapshots cannot replace newer data', () async {
    await apply(fixture());
    await expectLater(
      apply(fixture(at: generated.subtract(const Duration(seconds: 1)))),
      throwsStateError,
    );
    await expectLater(apply(fixture()), throwsStateError);
    expect((await db.select(db.employeeWorkScheduleRecords).get()).length, 1);
  });

  test('expired snapshot fails closed', () async {
    now = generated.add(const Duration(hours: 24));
    await expectLater(apply(fixture()), throwsStateError);
    expect(await db.select(db.businessMembershipCacheRecords).get(), isEmpty);
  });

  test('future generation and invalid expiry fail closed', () async {
    await expectLater(
      apply(fixture(at: now.add(const Duration(seconds: 1)))),
      throwsStateError,
    );
    await expectLater(
      apply(
        fixture().rebuild(
          (v) => v.expiresAt = stamp(generated.add(const Duration(hours: 48))),
        ),
      ),
      throwsStateError,
    );
  });

  test('wrong account and incomplete snapshot rejected', () async {
    await expectLater(apply(fixture(account: id(99))), throwsStateError);
    await expectLater(
      apply(fixture().rebuild((v) => v.complete = false)),
      throwsStateError,
    );
    expect(await db.select(db.businessLocationCacheRecords).get(), isEmpty);
  });

  test('wrong business and foreign location rejected', () async {
    await expectLater(apply(fixture(businessId: id(99))), throwsStateError);
    await expectLater(
      apply(fixture().rebuild((v) => v.location.businessId = id(99))),
      throwsStateError,
    );
  });

  test('actor must be a manager or owner', () async {
    final s = fixture();
    final members = s.memberships.toList();
    members[0] = members[0].rebuild((v) => v.roleCodes.replace(['employee']));
    await expectLater(
      apply(s.rebuild((v) => v.memberships.replace(members))),
      throwsStateError,
    );
  });

  test('unknown schedule member rejected', () async {
    final s = fixture();
    await expectLater(
      apply(
        s.rebuild(
          (v) => v.schedules.replace([
            s.schedules.single.rebuild((w) => w.businessMembershipId = id(99)),
          ]),
        ),
      ),
      throwsStateError,
    );
  });

  test('duplicate schedule id rejected', () async {
    final s = fixture();
    await expectLater(
      apply(s.rebuild((v) => v.schedules.add(s.schedules.single))),
      throwsStateError,
    );
  });

  test('stale lease fails before storage', () async {
    final lease = fence.capture();
    session = makeSession(id(99));
    await expectLater(apply(fixture(), lease: lease), throwsStateError);
    expect(await db.select(db.businessMembershipCacheRecords).get(), isEmpty);
  });

  test(
    'global schedule collision rolls back without stealing another account rows',
    () async {
      await apply(fixture());
      final beforeMembers = await db
          .select(db.businessMembershipCacheRecords)
          .get();
      final beforeSchedules = await db
          .select(db.employeeWorkScheduleRecords)
          .get();
      session = makeSession(id(99));
      await expectLater(
        apply(fixture(account: id(99), actorId: id(98))),
        throwsA(anything),
      );
      expect(
        await db.select(db.businessMembershipCacheRecords).get(),
        beforeMembers,
      );
      expect(
        await db.select(db.employeeWorkScheduleRecords).get(),
        beforeSchedules,
      );
      expect(
        (await db.select(db.businessLocationCacheRecords).get())
            .single
            .ownerUserId,
        owner,
      );
    },
  );

  test('other business within same account is preserved', () async {
    await apply(fixture());
    final other = fixture(
      businessId: id(20),
      actorId: id(21),
      includeWorker: false,
    );
    // Same user can manage another business, but location IDs must be distinct.
    final scoped = other.rebuild((v) => v.location.id = id(22));
    await apply(scoped, target: id(20));
    await apply(
      fixture(
        at: generated.add(const Duration(seconds: 2)),
        includeWorker: false,
      ),
    );
    final all = await db.select(db.businessLocationCacheRecords).get();
    expect(all.map((r) => r.businessId), unorderedEquals([business, id(20)]));
  });
}
