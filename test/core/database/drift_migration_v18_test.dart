import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertAttendance({
    required String id,
    required String ownerId,
    required String membershipId,
    required String workDate,
    required int reportedAt,
    String source = 'kiosk',
    int trusted = 0,
    int? receivedAt,
    int? officialAt,
    String approvalStatus = 'pending',
  }) async {
    await db.customStatement('''
      INSERT INTO attendance_records (
        id, owner_user_id, business_membership_id, business_location_id,
        timezone_at_event, work_date, check_in_reported_at,
        check_in_received_at, check_in_at, check_in_source,
        check_in_time_trusted, check_in_approval_status,
        created_at, updated_at
      ) VALUES (
        '$id', '$ownerId', '$membershipId', 'location-1',
        'Asia/Aden', '$workDate', $reportedAt,
        ${receivedAt ?? 'NULL'}, ${officialAt ?? 'NULL'}, '$source',
        $trusted, '$approvalStatus', $reportedAt, $reportedAt
      );
    ''');
  }

  test('fresh_install_creates_all_v18_attendance_tables', () async {
    final rows = await db.customSelect('''
      SELECT name FROM sqlite_master WHERE type = 'table';
    ''').get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(
      names,
      containsAll([
        'employee_work_schedule_records',
        'attendance_records',
        'employee_leave_records',
        'business_membership_cache_records',
        'business_location_cache_records',
        'sync_operations',
        'supplier_discovery_cache',
      ]),
    );
  });

  test('offline_check_in_is_saved_without_server_timestamps', () async {
    await insertAttendance(
      id: 'attendance-offline-1',
      ownerId: 'manager-1',
      membershipId: 'membership-1',
      workDate: '2026-12-04',
      reportedAt: 1000,
    );

    final row = await db.customSelect('''
      SELECT check_in_at, check_in_received_at, check_in_time_trusted
      FROM attendance_records WHERE id = 'attendance-offline-1';
    ''').getSingle();

    expect(row.data['check_in_at'], isNull);
    expect(row.data['check_in_received_at'], isNull);
    expect(row.read<int>('check_in_time_trusted'), 0);
  });

  test('online_trusted_check_in_can_still_be_pending_approval', () async {
    await insertAttendance(
      id: 'attendance-online-1',
      ownerId: 'manager-1',
      membershipId: 'membership-2',
      workDate: '2026-12-04',
      reportedAt: 1000,
      receivedAt: 1100,
      officialAt: 1100,
      trusted: 1,
      approvalStatus: 'pending',
    );

    final row = await db.customSelect('''
      SELECT check_in_time_trusted, check_in_approval_status
      FROM attendance_records WHERE id = 'attendance-online-1';
    ''').getSingle();

    expect(row.read<int>('check_in_time_trusted'), 1);
    expect(row.read<String>('check_in_approval_status'), 'pending');
  });

  test('multiple_periods_for_membership_work_date_are_allowed', () async {
    await insertAttendance(
      id: 'attendance-unique-1',
      ownerId: 'manager-1',
      membershipId: 'membership-unique',
      workDate: '2026-12-04',
      reportedAt: 1000,
    );

    await insertAttendance(
      id: 'attendance-unique-2',
      ownerId: 'manager-1',
      membershipId: 'membership-unique',
      workDate: '2026-12-04',
      reportedAt: 1200,
    );
    final count = await db.customSelect('''
      SELECT COUNT(*) AS total FROM attendance_records
      WHERE business_membership_id = 'membership-unique'
        AND work_date = '2026-12-04';
    ''').getSingle();
    expect(count.read<int>('total'), 2);
  });

  test('check_out_requires_a_check_in_for_the_same_record', () async {
    await expectLater(
      db.customStatement('''
        INSERT INTO attendance_records (
          id, owner_user_id, business_membership_id, business_location_id,
          timezone_at_event, work_date, check_in_source,
          check_out_reported_at, check_out_source, created_at, updated_at
        ) VALUES (
          'attendance-no-checkin', 'manager-1', 'membership-3', 'location-1',
          'Asia/Aden', '2026-12-04', 'kiosk', 2000, 'kiosk', 1000, 1000
        );
      '''),
      throwsA(anything),
    );
  });

  Future<void> insertNightShiftTestSchedule(
    String id,
    String start,
    String end,
    int offset,
  ) async {
    await db.customStatement(
      '''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id,
        business_location_id, day_of_week, is_rest_day,
        starts_at, ends_at, end_day_offset,
        effective_from, created_at, updated_at
      ) VALUES (
        ?, 'manager-1', ?, 'location-1',
        1, 0, ?, ?, ?, '2026-01-01', 1000, 1000
      );
    ''',
      [id, id, start, end, offset],
    );
  }

  test('night_shift_insert_matches_laravel', () async {
    await insertNightShiftTestSchedule(
      'night-valid',
      '22:00:00',
      '06:00:00',
      1,
    );

    await insertNightShiftTestSchedule('day-valid', '09:00:00', '17:00:00', 0);

    await insertNightShiftTestSchedule(
      'full-day-valid',
      '22:00:00',
      '22:00:00',
      1,
    );

    await expectLater(
      insertNightShiftTestSchedule('night-invalid', '09:00:00', '17:00:00', 1),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (error) => error.toString(),
          'message',
          contains('Invalid employee work schedule'),
        ),
      ),
    );

    await expectLater(
      insertNightShiftTestSchedule('day-invalid', '22:00:00', '06:00:00', 0),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (error) => error.toString(),
          'message',
          contains('Invalid employee work schedule'),
        ),
      ),
    );
  });

  test('night_shift_update_matches_laravel', () async {
    await insertNightShiftTestSchedule(
      'night-update',
      '09:00:00',
      '17:00:00',
      0,
    );

    await expectLater(
      db.customStatement('''
        UPDATE employee_work_schedule_records
        SET end_day_offset = 1
        WHERE id = 'night-update';
      '''),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (error) => error.toString(),
          'message',
          contains('Invalid employee work schedule'),
        ),
      ),
    );

    await db.customStatement('''
      UPDATE employee_work_schedule_records
      SET starts_at = '22:00:00',
          ends_at = '06:00:00',
          end_day_offset = 1
      WHERE id = 'night-update';
    ''');

    final row = await db.customSelect('''
      SELECT starts_at, ends_at, end_day_offset
      FROM employee_work_schedule_records
      WHERE id = 'night-update';
    ''').getSingle();

    expect(row.read<String>('starts_at'), '22:00:00');
    expect(row.read<String>('ends_at'), '06:00:00');
    expect(row.read<int>('end_day_offset'), 1);
  });

  Future<void> insertReviewTestRecord(
    String id,
    String event,
    String status,
    String? reviewer,
    int? reviewedAt,
    String? reason, {
    bool hasCheckout = true,
  }) async {
    await db.customStatement(
      '''
      INSERT INTO attendance_records (
        id, owner_user_id, business_membership_id,
        business_location_id, timezone_at_event,
        work_date, check_in_reported_at, check_in_source,
        check_out_reported_at, check_out_source,
        ${event}_approval_status,
        ${event}_approved_by_user_id,
        ${event}_approved_at,
        ${event}_approval_reason,
        created_at, updated_at
      ) VALUES (
        ?, 'manager-1', ?, 'location-1',
        'Asia/Aden', '2026-12-04',
        1000, 'kiosk', ?, ?,
        ?, ?, ?, ?, 1000, 1000
      );
    ''',
      [
        id,
        id,
        hasCheckout ? 2000 : null,
        hasCheckout ? 'kiosk' : null,
        status,
        reviewer,
        reviewedAt,
        reason,
      ],
    );
  }

  Future<void> updateReviewTestRecord(
    String id,
    String event,
    String status,
    String? reviewer,
    int? reviewedAt,
    String? reason,
  ) async {
    await db.customStatement(
      '''
      UPDATE attendance_records
      SET ${event}_approval_status = ?,
          ${event}_approved_by_user_id = ?,
          ${event}_approved_at = ?,
          ${event}_approval_reason = ?
      WHERE id = ?;
    ''',
      [status, reviewer, reviewedAt, reason, id],
    );
  }

  final invalidReviewCases = <(String, String?, int?, String?)>[
    ('pending', 'manager-1', null, null),
    ('pending', null, 3000, null),
    ('pending', null, null, 'Unexpected reason'),
    ('approved', null, 3000, null),
    ('approved', ' ', 3000, null),
    ('approved', 'manager-1', null, null),
    ('rejected', null, 3000, 'Rejected'),
    ('rejected', 'manager-1', null, 'Rejected'),
    ('rejected', 'manager-1', 3000, null),
    ('rejected', 'manager-1', 3000, '   '),
  ];

  final approvalConstraintError = throwsA(
    isA<sqlite.SqliteException>().having(
      (error) => error.toString(),
      'message',
      contains('Invalid attendance record'),
    ),
  );

  for (final event in ['check_in', 'check_out']) {
    test('${event}_approval_insert_validation', () async {
      var index = 0;

      for (final (status, reviewer, reviewedAt, reason) in invalidReviewCases) {
        await expectLater(
          insertReviewTestRecord(
            'invalid-review-${index++}',
            event,
            status,
            reviewer,
            reviewedAt,
            reason,
          ),
          approvalConstraintError,
        );
      }

      await insertReviewTestRecord(
        'valid-pending',
        event,
        'pending',
        null,
        null,
        null,
      );

      await insertReviewTestRecord(
        'valid-approved',
        event,
        'approved',
        'manager-1',
        3000,
        null,
      );

      await insertReviewTestRecord(
        'valid-rejected',
        event,
        'rejected',
        'manager-1',
        3000,
        'Invalid attendance',
      );
    });

    test('${event}_approval_update_validation', () async {
      await insertReviewTestRecord(
        'review-update',
        event,
        'pending',
        null,
        null,
        null,
      );

      for (final (status, reviewer, reviewedAt, reason) in invalidReviewCases) {
        await expectLater(
          updateReviewTestRecord(
            'review-update',
            event,
            status,
            reviewer,
            reviewedAt,
            reason,
          ),
          approvalConstraintError,
        );
      }

      await updateReviewTestRecord(
        'review-update',
        event,
        'approved',
        'manager-1',
        3000,
        null,
      );

      final row = await db.customSelect('''
        SELECT ${event}_approval_status AS status
        FROM attendance_records
        WHERE id = 'review-update';
      ''').getSingle();

      expect(row.read<String>('status'), 'approved');

      await updateReviewTestRecord(
        'review-update',
        event,
        'rejected',
        'manager-1',
        4000,
        'Administrative review',
      );

      final rejected = await db.customSelect('''
        SELECT ${event}_approval_status AS status
        FROM attendance_records
        WHERE id = 'review-update';
      ''').getSingle();

      expect(rejected.read<String>('status'), 'rejected');
    });
  }

  test('checkout_review_requires_existing_checkout', () async {
    for (final status in ['approved', 'rejected']) {
      await expectLater(
        insertReviewTestRecord(
          'missing-checkout-$status',
          'check_out',
          status,
          'manager-1',
          3000,
          'Review reason',
          hasCheckout: false,
        ),
        approvalConstraintError,
      );
    }

    await insertReviewTestRecord(
      'pending-checkout',
      'check_out',
      'pending',
      null,
      null,
      null,
      hasCheckout: false,
    );

    for (final status in ['approved', 'rejected']) {
      await expectLater(
        updateReviewTestRecord(
          'pending-checkout',
          'check_out',
          status,
          'manager-1',
          3000,
          'Review reason',
        ),
        approvalConstraintError,
      );
    }
  });

  final immutableEvidenceError = throwsA(
    isA<sqlite.SqliteException>().having(
      (error) => error.toString(),
      'message',
      contains('Original attendance evidence is immutable'),
    ),
  );

  final officialCorrectionError = throwsA(
    isA<sqlite.SqliteException>().having(
      (error) => error.toString(),
      'message',
      contains('Official attendance change requires a fresh correction'),
    ),
  );

  Future<void> createEvidenceRecord() async {
    await insertAttendance(
      id: 'evidence-1',
      ownerId: 'manager-1',
      membershipId: 'membership-evidence',
      workDate: '2026-12-04',
      reportedAt: 1000,
    );
  }

  test('original_checkin_evidence_cannot_be_rewritten', () async {
    await createEvidenceRecord();

    for (final assignment in [
      'check_in_reported_at = 1500',
      "check_in_source = 'manager'",
      "work_date = '2026-12-05'",
      "timezone_at_event = 'UTC'",
    ]) {
      await expectLater(
        db.customStatement('''
          UPDATE attendance_records
          SET $assignment
          WHERE id = 'evidence-1';
        '''),
        immutableEvidenceError,
      );
    }

    await expectLater(
      db.customStatement('''
        UPDATE attendance_records
        SET check_in_reported_at = 1500,
            corrected_by_user_id = 'manager-1',
            correction_reason = 'Administrative correction',
            corrected_at = 4000
        WHERE id = 'evidence-1';
      '''),
      immutableEvidenceError,
    );

    final row = await db.customSelect('''
      SELECT check_in_reported_at
      FROM attendance_records WHERE id = 'evidence-1';
    ''').getSingle();

    expect(row.read<int>('check_in_reported_at'), 1000);
  });

  test(
    'first_checkout_is_allowed_but_original_checkout_is_immutable',
    () async {
      await createEvidenceRecord();

      await db.customStatement('''
      UPDATE attendance_records
      SET check_out_reported_at = 2000,
          check_out_source = 'kiosk'
      WHERE id = 'evidence-1';
    ''');

      for (final assignment in [
        'check_out_reported_at = 2500',
        "check_out_source = 'manager'",
      ]) {
        await expectLater(
          db.customStatement('''
          UPDATE attendance_records
          SET $assignment
          WHERE id = 'evidence-1';
        '''),
          immutableEvidenceError,
        );
      }

      final row = await db.customSelect('''
      SELECT check_out_reported_at, check_out_source
      FROM attendance_records WHERE id = 'evidence-1';
    ''').getSingle();

      expect(row.read<int>('check_out_reported_at'), 2000);
      expect(row.read<String>('check_out_source'), 'kiosk');
    },
  );

  test(
    'server_receipt_can_be_filled_once_without_changing_original_time',
    () async {
      await createEvidenceRecord();

      await db.customStatement('''
      UPDATE attendance_records
      SET check_in_received_at = 3000,
          check_in_at = 1000,
          check_out_reported_at = 2000,
          check_out_received_at = 3000,
          check_out_source = 'kiosk',
          check_out_at = 2000
      WHERE id = 'evidence-1';
    ''');

      for (final assignment in [
        'check_in_received_at = 3500',
        'check_out_received_at = 3500',
        'check_in_received_at = NULL',
        'check_out_received_at = NULL',
        'check_in_reported_at = NULL',
        'check_out_reported_at = NULL',
      ]) {
        await expectLater(
          db.customStatement('''
          UPDATE attendance_records
          SET $assignment
          WHERE id = 'evidence-1';
        '''),
          immutableEvidenceError,
        );
      }

      final row = await db.customSelect('''
      SELECT check_in_reported_at, check_in_received_at,
             check_in_time_trusted
      FROM attendance_records WHERE id = 'evidence-1';
    ''').getSingle();

      expect(row.read<int>('check_in_reported_at'), 1000);
      expect(row.read<int>('check_in_received_at'), 3000);
      expect(row.read<int>('check_in_time_trusted'), 0);
    },
  );

  test('official_time_correction_requires_fresh_metadata', () async {
    await createEvidenceRecord();

    await db.customStatement('''
      UPDATE attendance_records
      SET check_in_received_at = 3000,
          check_in_at = 1000,
          check_out_reported_at = 2000,
          check_out_received_at = 3000,
          check_out_source = 'kiosk',
          check_out_at = 2000
      WHERE id = 'evidence-1';
    ''');

    await expectLater(
      db.customStatement('''
        UPDATE attendance_records
        SET check_in_at = 1100
        WHERE id = 'evidence-1';
      '''),
      officialCorrectionError,
    );

    await db.customStatement('''
      UPDATE attendance_records
      SET check_in_at = 1100,
          corrected_by_user_id = 'manager-1',
          correction_reason = 'Verified correction',
          corrected_at = 4000
      WHERE id = 'evidence-1';
    ''');

    await expectLater(
      db.customStatement('''
        UPDATE attendance_records
        SET check_out_at = 2100
        WHERE id = 'evidence-1';
      '''),
      officialCorrectionError,
    );

    await db.customStatement('''
      UPDATE attendance_records
      SET check_out_at = 2100,
          corrected_by_user_id = 'manager-1',
          correction_reason = 'New verified correction',
          corrected_at = 5000
      WHERE id = 'evidence-1';
    ''');

    await expectLater(
      db.customStatement('''
        UPDATE attendance_records
        SET check_in_at = NULL,
            corrected_at = 6000
        WHERE id = 'evidence-1';
      '''),
      officialCorrectionError,
    );

    final row = await db.customSelect('''
      SELECT check_in_at, check_in_reported_at,
             check_out_at, check_out_reported_at
      FROM attendance_records WHERE id = 'evidence-1';
    ''').getSingle();

    expect(row.read<int>('check_in_at'), 1100);
    expect(row.read<int>('check_in_reported_at'), 1000);
    expect(row.read<int>('check_out_at'), 2100);
    expect(row.read<int>('check_out_reported_at'), 2000);
  });

  test('schedule_rejects_overlapping_open_ended_effective_ranges', () async {
    await db.customStatement('''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id, business_location_id,
        day_of_week, is_rest_day, starts_at, ends_at, end_day_offset,
        effective_from, effective_to, created_at, updated_at
      ) VALUES (
        'schedule-1', 'manager-1', 'membership-1', 'location-1',
        1, 0, '08:00:00', '16:00:00', 0,
        '2026-01-01', '2026-06-30', 1000, 1000
      );
    ''');

    await expectLater(
      db.customStatement('''
        INSERT INTO employee_work_schedule_records (
          id, owner_user_id, business_membership_id, business_location_id,
          day_of_week, is_rest_day, starts_at, ends_at, end_day_offset,
          effective_from, effective_to, created_at, updated_at
        ) VALUES (
          'schedule-2', 'manager-1', 'membership-1', 'location-1',
          1, 0, '09:00:00', '17:00:00', 0,
          '2026-06-01', NULL, 2000, 2000
        );
      '''),
      throwsA(anything),
    );
  });

  test('rest_day_must_not_have_work_times', () async {
    await expectLater(
      db.customStatement('''
        INSERT INTO employee_work_schedule_records (
          id, owner_user_id, business_membership_id, business_location_id,
          day_of_week, is_rest_day, starts_at, ends_at, end_day_offset,
          effective_from, effective_to, created_at, updated_at
        ) VALUES (
          'schedule-rest-invalid', 'manager-1', 'membership-1', 'location-1',
          7, 1, '09:00:00', NULL, 0,
          '2026-01-01', NULL, 1000, 1000
        );
      '''),
      throwsA(anything),
    );
  });

  test('leave_end_date_cannot_precede_start_date', () async {
    await expectLater(
      db.customStatement('''
        INSERT INTO employee_leave_records (
          id, owner_user_id, business_membership_id, type,
          starts_on, ends_on, created_at, updated_at
        ) VALUES (
          'leave-invalid', 'manager-1', 'membership-1', 'annual',
          '2026-12-05', '2026-12-04', 1000, 1000
        );
      '''),
      throwsA(anything),
    );
  });

  test(
    'attendance_outbox_operation_requires_owner_but_legacy_rows_can_remain_null',
    () async {
      await expectLater(
        db.customStatement('''
        INSERT INTO sync_operations (
          id, owner_user_id, entity_type, entity_id, operation,
          payload_json, status, attempts, created_at
        ) VALUES (
          'attendance-op-invalid', NULL, 'attendance', 'membership-1',
          'check_in', '{}', 'pending', 0, 1000
        );
      '''),
        throwsA(anything),
      );

      await db.customStatement('''
      INSERT INTO sync_operations (
        id, owner_user_id, entity_type, entity_id, operation,
        payload_json, status, attempts, created_at
      ) VALUES (
        'legacy-op-valid', NULL, 'legacy', 'entity-1',
        'update', '{}', 'pending', 0, 1000
      );
    ''');
    },
  );
}
