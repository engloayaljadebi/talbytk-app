import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

void main() {
  late AppDatabase db;
  late AttendanceRepository repository;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late DateTime now;
  late bool validPin;
  late bool switchDuringPin;
  late int pinCalls;
  late int attendanceSequence;

  final base = DateTime.utc(2026, 12, 4, 19);
  final epoch = base.millisecondsSinceEpoch ~/ 1000;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    session = makeSession('account-A');
    fence = AccountSessionFence(() => session);

    now = base;
    validPin = true;
    switchDuringPin = false;
    pinCalls = 0;
    attendanceSequence = 0;

    repository = AttendanceRepository(
      database: db,
      clock: () => now,
      newId: () => 'attendance-${++attendanceSequence}',
      verifyPin:
          ({
            required lease,
            required businessId,
            required membershipId,
            required pin,
          }) async {
            pinCalls++;

            if (switchDuringPin) {
              session = makeSession('account-B');
            }

            return validPin && pin == '1234';
          },
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seed({
    String actorRole = 'manager',
    String timezone = 'Asia/Aden',
    bool leave = false,
    bool expired = false,
    bool restDay = false,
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
        'account-A',
        'actor-1',
        'account-A',
        'business-1',
        'active',
        '["$actorRole"]',
        epoch - 86400,
        expired ? epoch : epoch + 86400,
        epoch - 60,
      ],
    );

    await db.customStatement('''
      INSERT INTO business_membership_cache_records (
        owner_user_id, business_membership_id, user_id,
        business_id, status, role_codes_json,
        joined_at, cache_expires_at, last_synced_at
      ) VALUES (
        'account-A', 'employee-1', 'worker-1',
        'business-1', 'active', '["staff"]',
        ${epoch - 86400}, ${epoch + 86400}, ${epoch - 60}
      );
    ''');

    await db.customStatement(
      '''
      INSERT INTO business_location_cache_records (
        owner_user_id, business_id, location_id,
        timezone, name, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        'account-A',
        'business-1',
        'location-1',
        timezone,
        'Test shop',
        epoch + 86400,
        epoch - 60,
      ],
    );

    await db.customStatement(
      '''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id,
        business_location_id, day_of_week, is_rest_day,
        starts_at, ends_at, end_day_offset,
        effective_from, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        'schedule-1',
        'account-A',
        'employee-1',
        'location-1',
        5,
        restDay ? 1 : 0,
        restDay ? null : '22:00:00',
        restDay ? null : '06:00:00',
        restDay ? 0 : 1,
        '2026-12-01',
        epoch,
        epoch,
      ],
    );

    if (leave) {
      await db.customStatement('''
        INSERT INTO employee_leave_records (
          id, owner_user_id, business_membership_id,
          type, starts_on, ends_on, created_at, updated_at
        ) VALUES (
          'leave-1', 'account-A', 'employee-1',
          'annual', '2026-12-04', '2026-12-04',
          $epoch, $epoch
        );
      ''');
    }
  }

  Future<AttendanceRecord> checkIn() {
    return repository.checkIn(
      lease: fence.capture(),
      businessId: 'business-1',
      membershipId: 'employee-1',
      pin: '1234',
    );
  }

  Future<void> expectEmpty() async {
    expect(await db.select(db.attendanceRecords).get(), isEmpty);

    expect(await db.select(db.syncOperations).get(), isEmpty);
  }

  test('manager check-in uses business timezone', () async {
    await seed();

    final saved = await checkIn();

    expect(saved.workDate, '2026-12-04');
    expect(saved.timezoneAtEvent, 'Asia/Aden');
    expect(saved.checkInReportedAt?.toUtc(), base);
    expect(saved.requiresReview, isFalse);
    expect(saved.checkInAt?.toUtc(), base);
    expect(saved.checkInApprovalStatus, 'approved');
    expect(saved.checkInTimeTrusted, isTrue);
    expect(pinCalls, 1);

    expect(await db.select(db.syncOperations).get(), hasLength(1));
  });

  test('owner can record attendance', () async {
    await seed(actorRole: 'owner');
    expect((await checkIn()).id, 'attendance-1');
  });

  test('overnight check-in resolves previous work date', () async {
    await seed();

    now = base.add(const Duration(hours: 5));

    final saved = await checkIn();

    expect(saved.workDate, '2026-12-04');
  });

  test('checkout after midnight preserves original work date', () async {
    await seed();

    final first = await checkIn();

    now = base.add(const Duration(hours: 8));

    final saved = await repository.checkOut(
      lease: fence.capture(),
      businessId: 'business-1',
      membershipId: 'employee-1',
      attendanceRecordId: first.id,
      pin: '1234',
    );

    expect(saved.id, first.id);
    expect(saved.workDate, '2026-12-04');
    expect(saved.checkOutReportedAt?.toUtc(), now);
    expect(saved.checkOutAt?.toUtc(), now);
    expect(saved.checkOutApprovalStatus, 'approved');
    expect(saved.checkOutTimeTrusted, isTrue);

    expect(await db.select(db.attendanceRecords).get(), hasLength(1));
    expect(await db.select(db.syncOperations).get(), hasLength(2));
  });

  test(
    'multiple closed periods can be recorded on the same work date',
    () async {
      await seed();

      final first = await checkIn();
      now = base.add(const Duration(hours: 1));
      final firstClosed = await repository.checkOut(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        attendanceRecordId: first.id,
        pin: '1234',
      );

      now = base.add(const Duration(hours: 1, minutes: 30));
      final second = await checkIn();
      expect(second.id, isNot(first.id));
      expect(second.workDate, first.workDate);
      expect(
        firstClosed.checkOutAt?.toUtc(),
        now.subtract(const Duration(minutes: 30)),
      );

      now = base.add(const Duration(hours: 2));
      final secondClosed = await repository.checkOut(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        attendanceRecordId: second.id,
        pin: '1234',
      );

      expect(secondClosed.id, second.id);
      expect(secondClosed.checkOutAt?.toUtc(), now);
      final records = await db.select(db.attendanceRecords).get();
      expect(records, hasLength(2));
      expect(records.map((record) => record.id).toSet(), {
        'attendance-1',
        'attendance-2',
      });
      final events = await db.select(db.syncOperations).get();
      expect(events, hasLength(4));
      final orderedEvents = [...events]
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      expect(orderedEvents.map((event) => event.operation), [
        'check_in',
        'check_out',
        'check_in',
        'check_out',
      ]);
      expect(orderedEvents.map((event) => event.entityId), [
        first.id,
        first.id,
        second.id,
        second.id,
      ]);
      expect(events.map((event) => event.id).toSet(), hasLength(4));
    },
  );

  test('staff cannot operate manager kiosk', () async {
    await seed(actorRole: 'staff');

    await expectLater(checkIn(), throwsStateError);

    expect(pinCalls, 0);
    await expectEmpty();
  });

  test('invalid PIN creates no attendance or outbox event', () async {
    await seed();
    validPin = false;

    await expectLater(checkIn(), throwsStateError);

    expect(pinCalls, 1);
    await expectEmpty();
  });

  test('expired authorization is rejected', () async {
    await seed(expired: true);

    await expectLater(checkIn(), throwsStateError);

    expect(pinCalls, 0);
    await expectEmpty();
  });

  test('full-day leave blocks normal check-in', () async {
    await seed(leave: true);

    await expectLater(checkIn(), throwsStateError);

    await expectEmpty();
  });

  test('rest day blocks normal check-in', () async {
    await seed(restDay: true);

    await expectLater(checkIn(), throwsStateError);

    await expectEmpty();
  });

  test('out-of-shift check-in is not guessed', () async {
    await seed();

    now = base.subtract(const Duration(hours: 1));

    await expectLater(checkIn(), throwsStateError);

    await expectEmpty();
  });

  test('unknown business timezone fails closed', () async {
    await seed(timezone: 'Invalid/Timezone');

    await expectLater(checkIn(), throwsException);

    await expectEmpty();
  });

  test('account switch during PIN verification rolls back', () async {
    await seed();
    switchDuringPin = true;

    await expectLater(checkIn(), throwsStateError);

    await expectEmpty();
  });

  test('no schedule blocks check-in when allowFlexible is false', () async {
    await seed();
    await db.delete(db.employeeWorkScheduleRecords).go();

    await expectLater(checkIn(), throwsStateError);

    await expectEmpty();
  });

  test(
    'flexible check-in succeeds without schedule and supports multiple periods per day',
    () async {
      await seed();
      await db.delete(db.employeeWorkScheduleRecords).go();
      now = DateTime.utc(2026, 12, 4, 8, 0);

      final first = await repository.checkIn(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        pin: '1234',
        allowFlexible: true,
      );
      expect(first.workDate, '2026-12-04');

      now = now.add(const Duration(hours: 2));
      await repository.checkOut(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        attendanceRecordId: first.id,
        pin: '1234',
      );

      now = now.add(const Duration(hours: 1));
      final second = await repository.checkIn(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        pin: '1234',
        allowFlexible: true,
      );
      expect(second.id, isNot(first.id));
      expect(second.workDate, '2026-12-04');
    },
  );

  test('full-day leave blocks flexible check-in', () async {
    await seed(leave: true);
    await db.delete(db.employeeWorkScheduleRecords).go();

    await expectLater(
      repository.checkIn(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        pin: '1234',
        allowFlexible: true,
      ),
      throwsStateError,
    );

    await expectEmpty();
  });

  test('rest day and out-of-shift still block even when allowFlexible is true', () async {
    await seed(restDay: true);

    await expectLater(
      repository.checkIn(
        lease: fence.capture(),
        businessId: 'business-1',
        membershipId: 'employee-1',
        pin: '1234',
        allowFlexible: true,
      ),
      throwsStateError,
    );

    await expectEmpty();
  });

  test('expired schedule allows flexible check-in', () async {
    await seed();
    await db.customStatement(
      "UPDATE employee_work_schedule_records SET effective_to = '2026-12-03';",
    );

    final record = await repository.checkIn(
      lease: fence.capture(),
      businessId: 'business-1',
      membershipId: 'employee-1',
      pin: '1234',
      allowFlexible: true,
    );
    expect(record.workDate, '2026-12-04');
  });

  test('flexible checkout after midnight preserves original workDate', () async {
    await seed();
    await db.delete(db.employeeWorkScheduleRecords).go();
    // 23:30 Asia/Aden (20:30 UTC) on 2026-12-04.
    now = DateTime.utc(2026, 12, 4, 20, 30);

    final record = await repository.checkIn(
      lease: fence.capture(),
      businessId: 'business-1',
      membershipId: 'employee-1',
      pin: '1234',
      allowFlexible: true,
    );
    expect(record.workDate, '2026-12-04');

    // 02:00 Asia/Aden next day (23:00 UTC).
    now = DateTime.utc(2026, 12, 4, 23, 0);
    final closed = await repository.checkOut(
      lease: fence.capture(),
      businessId: 'business-1',
      membershipId: 'employee-1',
      attendanceRecordId: record.id,
      pin: '1234',
    );
    expect(closed.workDate, '2026-12-04');
  });
}
