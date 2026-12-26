import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';

import 'attendance_local_datasource_test.dart' show makeSession;

void main() {
  late AppDatabase db;
  late AttendanceContextLocalDataSource local;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;

  final now = DateTime.utc(2026, 12, 4, 8);
  final epoch = now.millisecondsSinceEpoch ~/ 1000;

  Future<void> addMembership({
    required String membership,
    required String user,
    String owner = 'account-A',
    String business = 'business-1',
    String status = 'active',
    String roles = '["employee"]',
    bool expired = false,
  }) async {
    await db.customStatement(
      '''
      INSERT INTO business_membership_cache_records (
        owner_user_id, business_membership_id, user_id,
        business_id, status, role_codes_json, joined_at,
        cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        owner,
        membership,
        user,
        business,
        status,
        roles,
        epoch - 86400,
        expired ? epoch : epoch + 86400,
        epoch - 60,
      ],
    );
  }

  Future<void> seed({
    bool expiredActor = false,
    bool expiredEmployee = false,
    bool expiredLocation = false,
    String employeeBusiness = 'business-1',
    String employeeStatus = 'active',
    String actorRoles = '["manager"]',
  }) async {
    await addMembership(
      membership: 'actor-1',
      user: 'account-A',
      roles: actorRoles,
      expired: expiredActor,
    );

    await addMembership(
      membership: 'employee-1',
      user: 'worker-1',
      business: employeeBusiness,
      status: employeeStatus,
      expired: expiredEmployee,
    );

    await db.customStatement(
      '''
      INSERT INTO business_location_cache_records (
        owner_user_id, business_id, location_id, timezone,
        name, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        'account-A',
        'business-1',
        'location-1',
        'Asia/Aden',
        'Test shop',
        expiredLocation ? epoch : epoch + 86400,
        epoch - 60,
      ],
    );

    await db.customStatement('''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id,
        business_location_id, day_of_week,
        starts_at, ends_at, effective_from,
        created_at, updated_at
      ) VALUES (
        'schedule-1', 'account-A', 'employee-1',
        'location-1', 5, '08:00:00', '16:00:00',
        '2026-12-01', $epoch, $epoch
      );
    ''');

    await db.customStatement('''
      INSERT INTO employee_leave_records (
        id, owner_user_id, business_membership_id,
        type, starts_on, ends_on, created_at, updated_at
      ) VALUES
      (
        'leave-current', 'account-A', 'employee-1',
        'annual', '2026-12-03', '2026-12-04',
        $epoch, $epoch
      ),
      (
        'leave-old', 'account-A', 'employee-1',
        'sick', '2026-11-01', '2026-11-02',
        $epoch, $epoch
      ),
      (
        'leave-deleted', 'account-A', 'employee-1',
        'annual', '2026-12-04', '2026-12-04',
        $epoch, $epoch
      );
    ''');

    await db.customStatement(
      "UPDATE employee_leave_records "
      "SET deleted_at = $epoch "
      "WHERE id = 'leave-deleted';",
    );
  }

  Future<AttendanceLocalContext> load({
    AccountSessionLease? lease,
    String workDate = '2026-12-04',
  }) {
    return local.loadForWorkDate(
      lease: lease ?? fence.capture(),
      businessId: 'business-1',
      employeeMembershipId: 'employee-1',
      workDate: workDate,
      now: now,
    );
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceContextLocalDataSource(db);
    session = makeSession('account-A');
    fence = AccountSessionFence(() => session);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'loads active memberships location schedule and current leave',
    () async {
      await seed();

      final result = await load();

      expect(result.actor.userId, 'account-A');
      expect(result.employee.userId, 'worker-1');
      expect(result.actorRoles, ['manager']);
      expect(result.employeeRoles, ['employee']);
      expect(result.location.timezone, 'Asia/Aden');

      expect(result.schedules.single.id, 'schedule-1');
      expect(result.leaves.single.id, 'leave-current');
    },
  );

  test('does not return unrelated weekday or expired leave', () async {
    await seed();

    final result = await load(workDate: '2026-12-05');

    expect(result.schedules, isEmpty);
    expect(result.leaves, isEmpty);
  });

  test('rejects expired actor cache', () async {
    await seed(expiredActor: true);

    await expectLater(
      load(),
      throwsA(
        isA<StateError>().having(
          (e) => e.toString(),
          'message',
          contains('Actor cache expired'),
        ),
      ),
    );
  });

  test('rejects expired employee cache', () async {
    await seed(expiredEmployee: true);

    await expectLater(
      load(),
      throwsA(
        isA<StateError>().having(
          (e) => e.toString(),
          'message',
          contains('Employee cache expired'),
        ),
      ),
    );
  });

  test('rejects expired location cache', () async {
    await seed(expiredLocation: true);

    await expectLater(
      load(),
      throwsA(
        isA<StateError>().having(
          (e) => e.toString(),
          'message',
          contains('Location cache expired'),
        ),
      ),
    );
  });

  test('rejects employee belonging to another business', () async {
    await seed(employeeBusiness: 'business-2');

    await expectLater(load(), throwsStateError);
  });

  test('rejects suspended employee', () async {
    await seed(employeeStatus: 'suspended');

    await expectLater(load(), throwsStateError);
  });

  test('rejects invalid cached roles', () async {
    await seed(actorRoles: '["manager", 123]');

    await expectLater(load(), throwsStateError);
  });

  test('rejects stale lease and isolates replacement account', () async {
    await seed();

    final oldLease = fence.capture();

    session = makeSession('account-B');

    await expectLater(load(lease: oldLease), throwsStateError);

    await expectLater(load(), throwsStateError);
  });

  test('rejects an invalid calendar date', () async {
    await seed();

    await expectLater(load(workDate: '2026-02-30'), throwsArgumentError);
  });

  test('hasAnyEffectiveSchedule is false when no schedule exists', () async {
    await seed();
    await db.delete(db.employeeWorkScheduleRecords).go();

    final context = await load();

    expect(context.schedules, isEmpty);
    expect(context.hasAnyEffectiveSchedule, isFalse);
  });

  test(
    'hasAnyEffectiveSchedule is true on unscheduled weekday when another weekday is scheduled',
    () async {
      await seed();

      // Seeded schedule is Friday (weekday 5); load Saturday (2026-12-05).
      final context = await load(workDate: '2026-12-05');

      expect(context.schedules, isEmpty);
      expect(context.hasAnyEffectiveSchedule, isTrue);
    },
  );

  test('hasAnyEffectiveSchedule is false when schedule has expired', () async {
    await seed();
    await db.customStatement(
      "UPDATE employee_work_schedule_records SET effective_to = '2026-12-31';",
    );

    // Seeded schedule ends on 2026-12-31; check 2027-01-01 (Friday).
    final context = await load(workDate: '2027-01-01');

    expect(context.schedules, isEmpty);
    expect(context.hasAnyEffectiveSchedule, isFalse);
  });
}
