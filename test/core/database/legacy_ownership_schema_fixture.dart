import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Restores the v12 ownership-column boundary in a temporary test fixture.
///
/// The fixture is initially constructed with the current schema.
/// Before pretending it was installed under an earlier user_version,
/// remove the v13 additions so the real migration must add them.
///
/// Never use this helper against an application or production database.
void removeV13OwnershipColumnsFromLegacyFixture(sqlite.Database database) {
  removeV18AttendanceSchemaFromLegacyFixture(database);
  for (final table in const ['order_records', 'sync_operations']) {
    final columns = database.select("PRAGMA table_info('$table');");

    final hasOwnerColumn = columns.any((row) => row['name'] == 'owner_user_id');

    if (!hasOwnerColumn) {
      throw StateError('Fixture expected owner_user_id in $table.');
    }

    database.execute('ALTER TABLE "$table" DROP COLUMN "owner_user_id";');
  }
}


/// Removes v18-only objects from temporary historical test fixtures.
///
/// Never call this against a real application database.
void removeV18AttendanceSchemaFromLegacyFixture(
  sqlite.Database database,
) {
  const tables = [
    'attendance_records',
    'employee_work_schedule_records',
    'employee_leave_records',
    'business_membership_cache_records',
    'business_location_cache_records',
  ];

  // Refuse to remove any populated attendance table.
  for (final table in tables) {
    final exists = database.select(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = ?;",
      [table],
    );

    if (exists.isNotEmpty) {
      final count = database
          .select('SELECT COUNT(*) AS total FROM "$table";')
          .single['total'] as int;

      if (count != 0) {
        throw StateError(
          'Historical fixture contains attendance data in $table.',
        );
      }
    }
  }

  final syncTable = database.select(
    "SELECT name FROM sqlite_master "
    "WHERE type = 'table' AND name = 'sync_operations';",
  );

  if (syncTable.isNotEmpty) {
    final attendanceOperations = database.select(
      "SELECT COUNT(*) AS total FROM sync_operations "
      "WHERE entity_type = 'attendance';",
    ).single['total'] as int;

    if (attendanceOperations != 0) {
      throw StateError(
        'Historical fixture contains attendance Outbox operations.',
      );
    }
  }

  // Drop dependencies before removing the historical owner column.
  database.execute(
    'DROP TRIGGER IF EXISTS '
    'sync_operations_attendance_owner_insert;',
  );

  database.execute(
    'DROP TRIGGER IF EXISTS '
    'sync_operations_attendance_owner_update;',
  );

  database.execute(
    'DROP INDEX IF EXISTS '
    'sync_operations_attendance_owner_status_created_index;',
  );

  // These tables exist only in v18. Their own indexes and triggers
  // are removed automatically by SQLite when the tables are dropped.
  for (final table in tables) {
    database.execute('DROP TABLE IF EXISTS "$table";');
  }

  final remaining = database.select(
    "SELECT name FROM sqlite_master WHERE name IN ("
    "'attendance_records',"
    "'employee_work_schedule_records',"
    "'employee_leave_records',"
    "'business_membership_cache_records',"
    "'business_location_cache_records',"
    "'sync_operations_attendance_owner_insert',"
    "'sync_operations_attendance_owner_update',"
    "'sync_operations_attendance_owner_status_created_index'"
    ");",
  );

  if (remaining.isNotEmpty) {
    throw StateError('Unexpected v18 objects in historical fixture.');
  }
}
