import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:talbytk/core/database/app_database.dart';

Future<File> createFixture() async {
  final dir = await Directory.systemTemp.createTemp(
    'talbytk-v18-repair-',
  );

  addTearDown(() => dir.delete(recursive: true));

  return File(
    'test/core/database/fixtures/schema_v17.sqlite',
  ).copy('${dir.path}${Platform.pathSeparator}test.sqlite');
}

Future<void> openAndClose(File file) async {
  final db = AppDatabase.forTesting(NativeDatabase(file));

  try {
    await db.customSelect('SELECT 1;').get();
  } finally {
    await db.close();
  }
}

void main() {
  test('existing v18 repairs stale and missing constraints', () async {
    final file = await createFixture();
    await openAndClose(file);

    final raw = sqlite.sqlite3.open(file.path);

    try {
      raw.execute('''
        INSERT INTO attendance_records (
          id, owner_user_id, business_membership_id,
          business_location_id, timezone_at_event,
          work_date, check_in_reported_at, check_in_source,
          created_at, updated_at
        ) VALUES (
          'attendance-old', 'manager-1', 'employee-1',
          'location-1', 'Asia/Aden', '2026-12-04',
          1000, 'kiosk', 1000, 1000
        );
      ''');

      raw.execute(
        'DROP TRIGGER employee_work_schedule_validate_insert;',
      );

      raw.execute('''
        CREATE TRIGGER employee_work_schedule_validate_insert
        BEFORE INSERT ON employee_work_schedule_records
        WHEN 0
        BEGIN
          SELECT RAISE(ABORT, 'Obsolete validation');
        END;
      ''');

      raw.execute(
        'DROP TRIGGER attendance_records_immutable_update;',
      );

      raw.execute(
        'DROP INDEX sync_operations_attendance_owner_status_created_index;',
      );
    } finally {
      raw.close();
    }

    await openAndClose(file);

    final repaired = sqlite.sqlite3.open(file.path);

    late int schemaCookie;

    try {
      final trigger = repaired.select(
        "SELECT sql FROM sqlite_master WHERE "
        "name = 'employee_work_schedule_validate_insert';",
      ).single['sql'] as String;

      expect(trigger, contains('NEW.ends_at > NEW.starts_at'));

      expect(
        repaired.select(
          "SELECT name FROM sqlite_master WHERE "
          "name = 'sync_operations_attendance_owner_status_created_index';",
        ),
        hasLength(1),
      );

      expect(
        () => repaired.execute(
          "UPDATE attendance_records "
          "SET check_in_reported_at = 2000 "
          "WHERE id = 'attendance-old';",
        ),
        throwsA(
          isA<sqlite.SqliteException>().having(
            (e) => e.toString(),
            'message',
            contains('Original attendance evidence is immutable'),
          ),
        ),
      );

      expect(
        repaired.select(
          'SELECT check_in_reported_at FROM attendance_records;',
        ).single['check_in_reported_at'],
        1000,
      );

      expect(
        repaired.select('PRAGMA integrity_check;')
            .single.values.single,
        'ok',
      );

      expect(
        repaired.select('PRAGMA user_version;')
            .single.values.single,
        20,
      );

      schemaCookie = repaired.select(
        'PRAGMA schema_version;',
      ).single.values.single as int;
    } finally {
      repaired.close();
    }

    // Another open must not repeatedly rebuild valid objects.
    await openAndClose(file);

    final reopened = sqlite.sqlite3.open(file.path);

    try {
      expect(
        reopened.select('PRAGMA schema_version;')
            .single.values.single,
        schemaCookie,
      );
    } finally {
      reopened.close();
    }
  });

  test('incompatible partial v18 schema aborts v17 migration atomically',
      () async {
    final file = await createFixture();
    final raw = sqlite.sqlite3.open(file.path);

    try {
      raw.execute('''
        CREATE TABLE attendance_records (
          id TEXT NOT NULL PRIMARY KEY
        );
      ''');

      raw.execute(
        "INSERT INTO attendance_records VALUES ('preserve-me');",
      );
    } finally {
      raw.close();
    }

    await expectLater(
      openAndClose(file),
      throwsA(
        isA<StateError>().having(
          (e) => e.toString(),
          'message',
          contains('Incompatible v18 table layout'),
        ),
      ),
    );

    final unchanged = sqlite.sqlite3.open(file.path);

    try {
      expect(
        unchanged.select('PRAGMA user_version;')
            .single.values.single,
        17,
      );

      expect(
        unchanged.select('SELECT id FROM attendance_records;')
            .single['id'],
        'preserve-me',
      );

      expect(
        unchanged.select(
          "SELECT name FROM sqlite_master WHERE "
          "name = 'employee_work_schedule_records';",
        ),
        isEmpty,
      );
    } finally {
      unchanged.close();
    }
  });

  test('invalid old attendance data rolls back constraint repair',
      () async {
    final file = await createFixture();
    await openAndClose(file);

    final raw = sqlite.sqlite3.open(file.path);

    try {
      raw.execute(
        'DROP TRIGGER attendance_records_validate_insert;',
      );

      raw.execute('''
        INSERT INTO attendance_records (
          id, owner_user_id, business_membership_id,
          business_location_id, timezone_at_event,
          work_date, check_in_reported_at, check_in_source,
          check_in_approval_status, created_at, updated_at
        ) VALUES (
          'invalid-old', 'manager-1', 'employee-1',
          'location-1', 'Asia/Aden', '2026-12-04',
          1000, 'kiosk', 'approved', 1000, 1000
        );
      ''');
    } finally {
      raw.close();
    }

    await expectLater(
      openAndClose(file),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (e) => e.toString(),
          'message',
          contains('Invalid attendance record'),
        ),
      ),
    );

    final unchanged = sqlite.sqlite3.open(file.path);

    try {
      expect(
        unchanged.select(
          'SELECT id FROM attendance_records;',
        ).single['id'],
        'invalid-old',
      );

      // The attempted trigger installation was rolled back.
      expect(
        unchanged.select(
          "SELECT name FROM sqlite_master WHERE "
          "name = 'attendance_records_validate_insert';",
        ),
        isEmpty,
      );
    } finally {
      unchanged.close();
    }
  });
}
