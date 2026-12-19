import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:talbytk/core/database/app_database.dart';

void main() {
  test(
    'v22 attendance data upgrades through local approvals and restore events',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'talbytk-v22-v24-attendance-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File(
        '${directory.path}${Platform.pathSeparator}attendance.sqlite',
      );
      final database = AppDatabase.forTesting(NativeDatabase(file));
      final checkIn = DateTime.utc(2026, 12, 4, 5);
      final checkOut = DateTime.utc(2026, 12, 4, 13);

      await database
          .into(database.attendanceRecords)
          .insert(
            AttendanceRecordsCompanion.insert(
              id: 'attendance-1',
              ownerUserId: 'owner-1',
              businessMembershipId: 'employee-1',
              businessLocationId: 'location-1',
              timezoneAtEvent: 'Asia/Aden',
              workDate: '2026-12-04',
              checkInReportedAt: Value(checkIn),
              checkInAt: Value(checkIn),
              checkInSource: 'kiosk',
              checkInTimeTrusted: const Value(true),
              checkInApprovalStatus: const Value(
                AttendanceApprovalStatuses.approved,
              ),
              checkInApprovedByUserId: const Value('owner-1'),
              checkInApprovedAt: Value(checkIn),
              checkOutReportedAt: Value(checkOut),
              checkOutAt: Value(checkOut),
              checkOutSource: const Value('kiosk'),
              checkOutTimeTrusted: const Value(true),
              checkOutApprovalStatus: const Value(
                AttendanceApprovalStatuses.approved,
              ),
              checkOutApprovedByUserId: const Value('owner-1'),
              checkOutApprovedAt: Value(checkOut),
              recordedByUserId: const Value('owner-1'),
              requiresReview: const Value(false),
              createdAt: checkIn,
              updatedAt: checkOut,
            ),
          );
      await database.close();

      final raw = sqlite.sqlite3.open(file.path);
      try {
        final triggerNames = raw
            .select(
              "SELECT name FROM sqlite_master "
              "WHERE type = 'trigger' AND tbl_name = 'attendance_records'",
            )
            .map((row) => row['name'] as String)
            .toList();
        for (final name in triggerNames) {
          raw.execute('DROP TRIGGER "$name"');
        }
        raw.execute('''
        UPDATE attendance_records SET
          check_in_at = NULL,
          check_in_time_trusted = 0,
          check_in_approval_status = 'pending',
          check_in_approved_by_user_id = NULL,
          check_in_approved_at = NULL,
          check_out_at = NULL,
          check_out_time_trusted = 0,
          check_out_approval_status = 'pending',
          check_out_approved_by_user_id = NULL,
          check_out_approved_at = NULL,
          requires_review = 1
        WHERE id = 'attendance-1';
      ''');
        raw.execute('PRAGMA user_version = 22;');
      } finally {
        raw.close();
      }

      final upgraded = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(upgraded.close);
      final row = await upgraded.select(upgraded.attendanceRecords).getSingle();

      expect(upgraded.schemaVersion, 25);
      expect(
        await upgraded.select(upgraded.attendanceRestoreEvents).get(),
        isEmpty,
      );
      expect(
        await upgraded.select(upgraded.attendanceRestoreProgressRecords).get(),
        isEmpty,
      );
      expect(row.checkInReportedAt?.toUtc(), checkIn);
      expect(row.checkInAt?.toUtc(), checkIn);
      expect(row.checkInReceivedAt, isNull);
      expect(row.checkInTimeTrusted, isTrue);
      expect(row.checkInApprovalStatus, 'approved');
      expect(row.checkInApprovedByUserId, 'owner-1');
      expect(row.checkOutReportedAt?.toUtc(), checkOut);
      expect(row.checkOutAt?.toUtc(), checkOut);
      expect(row.checkOutReceivedAt, isNull);
      expect(row.checkOutTimeTrusted, isTrue);
      expect(row.checkOutApprovalStatus, 'approved');
      expect(row.checkOutApprovedByUserId, 'owner-1');
      expect(row.requiresReview, isFalse);
    },
  );
}
