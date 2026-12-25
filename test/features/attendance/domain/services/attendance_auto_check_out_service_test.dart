import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_auto_check_out_service.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ownerId = 'account-A';
  const businessId = 'business-1';
  const actorMembershipId = 'actor-1';
  const employeeMembershipId = 'employee-1';
  const locationId = 'location-1';
  const timezone = 'Asia/Aden'; // UTC+3 year-round

  late AppDatabase db;
  late AttendanceSyncPreferences preferences;
  late AttendanceAutoCheckOutService service;
  late AttendanceLocalDataSource local;
  late AttendanceRepository repository;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late DateTime now;
  late bool validPin;
  late int idSeq;

  // 2026-12-07 is a Monday (weekday == 1).
  // Asia/Aden is UTC+3: 09:00 local == 06:00 UTC, 17:00 local == 14:00 UTC.
  final shiftDayStartUtc = DateTime.utc(2026, 12, 7, 6, 0, 0);
  final shiftDayEndUtc = DateTime.utc(2026, 12, 7, 14, 0, 0);
  final baseEpoch = shiftDayStartUtc.millisecondsSinceEpoch ~/ 1000;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    preferences = AttendanceSyncPreferences.platform();
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);
    now = DateTime.utc(2026, 12, 7, 15, 30, 0);
    validPin = true;
    idSeq = 0;

    local = AttendanceLocalDataSource(db);
    service = AttendanceAutoCheckOutService(
      database: db,
      preferences: preferences,
      clock: () => now,
    );
    repository = AttendanceRepository(
      database: db,
      autoCheckOutService: service,
      clock: () => now,
      newId: () => 'attendance-${++idSeq}',
      verifyPin: ({
        required lease,
        required businessId,
        required membershipId,
        required pin,
      }) async => validPin && pin == '1234',
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedBase({
    bool includeShift = true,
    bool restDay = false,
    int dayOfWeek = 1,
    String startsAt = '09:00:00',
    String endsAt = '17:00:00',
    int endDayOffset = 0,
    String effectiveFrom = '2026-01-01',
    String? effectiveTo,
  }) async {
    await db.customStatement(
      '''
      INSERT INTO business_membership_cache_records (
        owner_user_id, business_membership_id, user_id,
        business_id, status, role_codes_json,
        joined_at, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        ownerId,
        actorMembershipId,
        ownerId,
        businessId,
        'active',
        '["manager"]',
        baseEpoch - 86400,
        baseEpoch + 86400 * 30,
        baseEpoch - 60,
      ],
    );

    await db.customStatement(
      '''
      INSERT INTO business_membership_cache_records (
        owner_user_id, business_membership_id, user_id,
        business_id, status, role_codes_json,
        joined_at, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        ownerId,
        employeeMembershipId,
        'worker-1',
        businessId,
        'active',
        '["staff"]',
        baseEpoch - 86400,
        baseEpoch + 86400 * 30,
        baseEpoch - 60,
      ],
    );

    await db.customStatement(
      '''
      INSERT INTO business_location_cache_records (
        owner_user_id, business_id, location_id,
        timezone, name, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        ownerId,
        businessId,
        locationId,
        timezone,
        'Main Branch',
        baseEpoch + 86400 * 30,
        baseEpoch - 60,
      ],
    );

    if (includeShift) {
      await db.customStatement(
        '''
        INSERT INTO employee_work_schedule_records (
          id, owner_user_id, business_membership_id,
          business_location_id, day_of_week,
          is_rest_day, starts_at, ends_at,
          end_day_offset, effective_from, effective_to,
          created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
        ''',
        [
          'schedule-$dayOfWeek-$startsAt-$endsAt-$effectiveFrom',
          ownerId,
          employeeMembershipId,
          locationId,
          dayOfWeek,
          restDay ? 1 : 0,
          restDay ? null : startsAt,
          restDay ? null : endsAt,
          restDay ? 0 : endDayOffset,
          effectiveFrom,
          effectiveTo,
          baseEpoch,
          baseEpoch,
        ],
      );
    }
  }

  Future<void> enableAutoCheckOut({
    DateTime? enabledAt,
    Duration grace = const Duration(hours: 1),
  }) async {
    await preferences.saveAutoCheckOutGracePeriod(
      ownerUserId: ownerId,
      businessId: businessId,
      gracePeriod: grace,
    );
    await preferences.setAutoCheckOutEnabled(
      ownerUserId: ownerId,
      businessId: businessId,
      enabled: true,
      now: enabledAt ?? DateTime.utc(2026, 12, 7, 5, 0, 0),
    );
  }

  Future<AttendanceRecord> createCheckIn({
    String id = 'rec-1',
    String workDate = '2026-12-07',
    DateTime? reportedAt,
  }) async {
    final lease = fence.capture();
    return local.persistValidatedCheckIn(
      lease: lease,
      id: id,
      membershipId: employeeMembershipId,
      locationId: locationId,
      timezone: timezone,
      workDate: workDate,
      reportedAt: reportedAt ?? shiftDayStartUtc,
    );
  }

  Future<AttendanceRecord> fetchRecord(String id) {
    return (db.select(db.attendanceRecords)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Future<List<SyncOperation>> fetchCheckOutOps(String id) {
    return (db.select(db.syncOperations)..where(
          (t) =>
              t.entityType.equals('attendance') &
              t.entityId.equals(id) &
              t.operation.equals('check_out'),
        ))
        .get();
  }

  test('does nothing when setting is off (default)', () async {
    await seedBase();
    await createCheckIn();
    now = shiftDayEndUtc.add(const Duration(hours: 3));

    final closed = await service.runForBusiness(
      lease: fence.capture(),
      businessId: businessId,
    );
    expect(closed, 0);
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);
  });

  test('does not close before grace period, closes after at shift end UTC', () async {
    await seedBase();
    await enableAutoCheckOut(grace: const Duration(hours: 1));
    await createCheckIn();

    // 1 second before grace period ends.
    now = shiftDayEndUtc.add(const Duration(minutes: 59, seconds: 59));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);

    // Exactly after grace period ends (plus extra time to prove reportedAt != now).
    now = shiftDayEndUtc.add(const Duration(hours: 2, minutes: 17));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      1,
    );

    final updated = await fetchRecord('rec-1');
    expect(updated.checkOutAt?.toUtc(), shiftDayEndUtc);
    expect(updated.checkOutReportedAt?.toUtc(), shiftDayEndUtc);
    expect(updated.checkOutSource, 'kiosk');
    expect((await fetchCheckOutOps('rec-1')).length, 1);
  });

  test('supports two different grace periods on the same record without altering enabledAt', () async {
    await seedBase();
    final enabledAt = DateTime.utc(2026, 12, 7, 5, 0, 0);
    await enableAutoCheckOut(
      enabledAt: enabledAt,
      grace: const Duration(hours: 2),
    );
    await createCheckIn();

    // At shift end + 30m: 2h grace has NOT elapsed.
    now = shiftDayEndUtc.add(const Duration(minutes: 30));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);

    // Change grace period to 15m; enabledAt must stay identical.
    final updatedSettings = await preferences.saveAutoCheckOutGracePeriod(
      ownerUserId: ownerId,
      businessId: businessId,
      gracePeriod: const Duration(minutes: 15),
    );
    expect(updatedSettings.enabledAt, enabledAt);

    // Now at the exact same clock (shift end + 30m), 15m grace HAS elapsed.
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      1,
    );
    final updated = await fetchRecord('rec-1');
    expect(updated.checkOutReportedAt?.toUtc(), shiftDayEndUtc);
  });

  test('handles overnight shifts (endDayOffset == 1)', () async {
    // 22:00 local (19:00 UTC Mon) -> 06:00 local Tue (03:00 UTC Tue)
    await seedBase(
      startsAt: '22:00:00',
      endsAt: '06:00:00',
      endDayOffset: 1,
    );
    await enableAutoCheckOut(
      enabledAt: DateTime.utc(2026, 12, 7, 18, 0, 0),
      grace: const Duration(hours: 1),
    );
    await createCheckIn(
      workDate: '2026-12-07',
      reportedAt: DateTime.utc(2026, 12, 7, 19, 15, 0),
    );

    final overnightEndUtc = DateTime.utc(2026, 12, 8, 3, 0, 0);
    now = overnightEndUtc.add(const Duration(minutes: 59));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );

    now = overnightEndUtc.add(const Duration(hours: 1));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      1,
    );
    expect(
      (await fetchRecord('rec-1')).checkOutReportedAt?.toUtc(),
      overnightEndUtc,
    );
  });

  test('skips when there is no schedule', () async {
    await seedBase(includeShift: false);
    await enableAutoCheckOut();
    await createCheckIn();
    now = shiftDayEndUtc.add(const Duration(hours: 3));

    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);
  });

  test('skips on rest day', () async {
    await seedBase(restDay: true);
    await enableAutoCheckOut();
    await createCheckIn();
    now = shiftDayEndUtc.add(const Duration(hours: 3));

    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);
  });

  test('skips check-in created before enabledAt', () async {
    await seedBase();
    await enableAutoCheckOut(enabledAt: DateTime.utc(2026, 12, 7, 7, 0, 0));
    await createCheckIn(reportedAt: shiftDayStartUtc); // 06:00 < 07:00
    now = shiftDayEndUtc.add(const Duration(hours: 3));

    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);
  });

  test('skips record from another device/actor', () async {
    await seedBase();
    await enableAutoCheckOut();
    final record = await createCheckIn();

    // Case 1: different recordedByUserId
    await (db.update(db.attendanceRecords)..where((t) => t.id.equals(record.id)))
        .write(
          const AttendanceRecordsCompanion(
            recordedByUserId: Value('other-manager'),
          ),
        );
    now = shiftDayEndUtc.add(const Duration(hours: 3));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);

    // Case 2: same owner, but NO outbox row and NO checkInReceivedAt
    await (db.update(db.attendanceRecords)..where((t) => t.id.equals(record.id)))
        .write(
          const AttendanceRecordsCompanion(
            recordedByUserId: Value(ownerId),
          ),
        );
    await (db.delete(db.syncOperations)
          ..where((t) => t.id.equals('attendance:check_in:rec-1')))
        .go();

    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('rec-1')).checkOutAt, isNull);
  });

  test('closes synced record whose check-in outbox row was deleted (Option A)', () async {
    await seedBase();
    await enableAutoCheckOut();
    final record = await createCheckIn();

    // Simulate acknowledgement: outbox row removed, checkInReceivedAt persisted.
    await (db.delete(db.syncOperations)
          ..where((t) => t.id.equals('attendance:check_in:${record.id}')))
        .go();
    await (db.update(db.attendanceRecords)..where((t) => t.id.equals(record.id)))
        .write(
          AttendanceRecordsCompanion(
            checkInReceivedAt: Value(DateTime.utc(2026, 12, 7, 6, 0, 5)),
          ),
        );

    now = shiftDayEndUtc.add(const Duration(hours: 1, minutes: 5));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      1,
    );
    expect(
      (await fetchRecord('rec-1')).checkOutReportedAt?.toUtc(),
      shiftDayEndUtc,
    );
  });

  test('running twice creates only one check-out', () async {
    await seedBase();
    await enableAutoCheckOut();
    await createCheckIn();
    now = shiftDayEndUtc.add(const Duration(hours: 2));

    final lease = fence.capture();
    expect(
      await service.runForBusiness(lease: lease, businessId: businessId),
      1,
    );
    expect(
      await service.runForBusiness(lease: lease, businessId: businessId),
      0,
    );
    expect((await fetchCheckOutOps('rec-1')).length, 1);
  });

  test('next-day check-in succeeds after auto close', () async {
    await seedBase(dayOfWeek: 1); // Monday
    await db.customStatement(
      '''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id,
        business_location_id, day_of_week,
        is_rest_day, starts_at, ends_at,
        end_day_offset, effective_from, effective_to,
        created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        'schedule-tue',
        ownerId,
        employeeMembershipId,
        locationId,
        2,
        0,
        '09:00:00',
        '17:00:00',
        0,
        '2026-01-01',
        null,
        baseEpoch,
        baseEpoch,
      ],
    );
    await enableAutoCheckOut();
    await createCheckIn(id: 'monday-rec', reportedAt: shiftDayStartUtc);

    // Tuesday 09:30 local == 06:30 UTC
    now = DateTime.utc(2026, 12, 8, 6, 30, 0);
    final tuesdayCheckIn = await repository.checkIn(
      lease: fence.capture(),
      businessId: businessId,
      membershipId: employeeMembershipId,
      pin: '1234',
    );

    expect(tuesdayCheckIn.workDate, '2026-12-08');
    expect(
      (await fetchRecord('monday-rec')).checkOutReportedAt?.toUtc(),
      shiftDayEndUtc,
    );
  });

  test('failed check-in (wrong PIN) keeps auto check-out persisted', () async {
    await seedBase(dayOfWeek: 1);
    await db.customStatement(
      '''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id,
        business_location_id, day_of_week,
        is_rest_day, starts_at, ends_at,
        end_day_offset, effective_from, effective_to,
        created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        'schedule-tue',
        ownerId,
        employeeMembershipId,
        locationId,
        2,
        0,
        '09:00:00',
        '17:00:00',
        0,
        '2026-01-01',
        null,
        baseEpoch,
        baseEpoch,
      ],
    );
    await enableAutoCheckOut();
    await createCheckIn(id: 'monday-rec', reportedAt: shiftDayStartUtc);

    validPin = false;
    now = DateTime.utc(2026, 12, 8, 6, 30, 0);
    await expectLater(
      repository.checkIn(
        lease: fence.capture(),
        businessId: businessId,
        membershipId: employeeMembershipId,
        pin: '9999',
      ),
      throwsStateError,
    );

    // Auto close must NOT have been rolled back by the failed check-in.
    final monday = await fetchRecord('monday-rec');
    expect(monday.checkOutReportedAt?.toUtc(), shiftDayEndUtc);
    expect((await fetchCheckOutOps('monday-rec')).length, 1);
  });

  test('manual check-out within grace period keeps the real time', () async {
    await seedBase();
    await enableAutoCheckOut(grace: const Duration(hours: 1));
    await createCheckIn(id: 'rec-1', reportedAt: shiftDayStartUtc);

    final manualOutTime = shiftDayEndUtc.add(const Duration(minutes: 20));
    now = manualOutTime;
    final checkedOut = await repository.checkOut(
      lease: fence.capture(),
      businessId: businessId,
      membershipId: employeeMembershipId,
      attendanceRecordId: 'rec-1',
      pin: '1234',
    );
    expect(checkedOut.checkOutReportedAt?.toUtc(), manualOutTime);

    // Running auto check-out later does not overwrite manual check-out.
    now = shiftDayEndUtc.add(const Duration(hours: 3));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect(
      (await fetchRecord('rec-1')).checkOutReportedAt?.toUtc(),
      manualOutTime,
    );
  });

  test('derives auto check-out badge to the exact second using effective schedule', () async {
    await seedBase(effectiveFrom: '2026-12-01', effectiveTo: '2026-12-10');
    await enableAutoCheckOut();
    await createCheckIn(id: 'auto-rec');

    now = shiftDayEndUtc.add(const Duration(hours: 2));
    await service.runForBusiness(
      lease: fence.capture(),
      businessId: businessId,
    );
    final closed = await fetchRecord('auto-rec');
    final schedules = await db.select(db.employeeWorkScheduleRecords).get();

    expect(
      AttendanceAutoCheckOutService.isAutoCheckOutRecord(
        record: closed,
        schedules: schedules,
      ),
      isTrue,
    );

    // 1 second off => not auto.
    final offByOne = closed.copyWith(
      checkOutAt: Value(shiftDayEndUtc.add(const Duration(seconds: 1))),
    );
    expect(
      AttendanceAutoCheckOutService.isAutoCheckOutRecord(
        record: offByOne,
        schedules: schedules,
      ),
      isFalse,
    );
  });

  test('skips excluded employees while still closing non-excluded ones', () async {
    await seedBase();
    await enableAutoCheckOut();
    await createCheckIn(id: 'excluded-rec');

    await preferences.saveAutoCheckOutExcludedMembershipIds(
      ownerUserId: ownerId,
      businessId: businessId,
      excludedMembershipIds: [employeeMembershipId],
    );

    now = shiftDayEndUtc.add(const Duration(hours: 2));
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      0,
    );
    expect((await fetchRecord('excluded-rec')).checkOutAt, isNull);

    // Removing the exclusion allows auto check-out on the next run.
    await preferences.saveAutoCheckOutExcludedMembershipIds(
      ownerUserId: ownerId,
      businessId: businessId,
      excludedMembershipIds: const [],
    );
    expect(
      await service.runForBusiness(
        lease: fence.capture(),
        businessId: businessId,
      ),
      1,
    );
    expect(
      (await fetchRecord('excluded-rec')).checkOutReportedAt?.toUtc(),
      shiftDayEndUtc,
    );
  });
}
