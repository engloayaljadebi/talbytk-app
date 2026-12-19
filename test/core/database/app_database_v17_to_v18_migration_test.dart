import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:talbytk/core/database/app_database.dart';

// Historical fixture generated from Git commit:
// 43dab2e75f18b85765e773e9c316fbb0aaa23672

const attendanceTables = [
  'employee_work_schedule_records',
  'attendance_records',
  'employee_leave_records',
  'business_membership_cache_records',
  'business_location_cache_records',
];

Map<String, Object?> schemaObjects(sqlite.Database db) {
  return {
    for (final row in db.select(
      "SELECT type, name, sql FROM sqlite_master "
      "WHERE name NOT LIKE 'sqlite_%' AND sql IS NOT NULL;",
    ))
      '${row['type']}:${row['name']}': row['sql'],
  };
}

String expectedV21OrderSchema(String originalSql) {
  final expected = sqlite.sqlite3.openInMemory();

  try {
    expected.execute(originalSql);
    expected.execute(
      'ALTER TABLE "order_records" ADD COLUMN "order_number" TEXT NULL',
    );

    expected.execute(
      'ALTER TABLE "order_records" ADD COLUMN "buyer_business_id" TEXT NULL',
    );

    expected.execute(
      'ALTER TABLE "order_records" ADD COLUMN "buyer_business_name" TEXT NULL',
    );

    return expected
            .select(
              "SELECT sql FROM sqlite_master "
              "WHERE type = 'table' AND name = 'order_records'",
            )
            .single['sql']
        as String;
  } finally {
    expected.close();
  }
}

void main() {
  test('real v17 database upgrades to v18 without legacy data loss', () async {
    final fixture = File('test/core/database/fixtures/schema_v17.sqlite');

    expect(fixture.existsSync(), isTrue);

    final directory = await Directory.systemTemp.createTemp(
      'talbytk-real-v17-v18-',
    );

    addTearDown(() => directory.delete(recursive: true));

    final file = await fixture.copy(
      '${directory.path}${Platform.pathSeparator}upgrade.sqlite',
    );

    late Map<String, Object?> oldSchema;
    late Map<String, List<Map<String, Object?>>> oldData;

    final raw = sqlite.sqlite3.open(file.path);

    try {
      expect(raw.select('PRAGMA user_version;').single.values.single, 17);

      raw.execute('PRAGMA foreign_keys = ON;');

      oldSchema = schemaObjects(raw);

      for (final table in attendanceTables) {
        expect(oldSchema.containsKey('table:$table'), isFalse);
      }

      // Seed representative historical business data.

      raw.execute('''
        INSERT INTO product_records (
          id, owner_user_id, supplier_id, supplier_name,
          name, price, created_at, updated_at
        ) VALUES (
          'old-product', 'account-A', 'supplier-1', 'Supplier',
          'Preserved product', 1500, 1790000000, 1790000000
        );
      ''');

      raw.execute('''
        INSERT INTO order_records (
          id, owner_user_id, notes, created_at, updated_at
        ) VALUES (
          'old-order', 'account-A', 'Preserved order',
          1790000000, 1790000000
        );
      ''');

      raw.execute('''
        INSERT INTO order_item_records (
          id, order_id, product_id, supplier_id,
          product_name, unit_price, quantity
        ) VALUES (
          'old-item', 'old-order', 'old-product', 'supplier-1',
          'Preserved product', 1500, 2
        );
      ''');

      raw.execute('''
        INSERT INTO sync_operations (
          id, owner_user_id, entity_type, entity_id,
          operation, payload_json, status,
          attempts, last_error, created_at
        ) VALUES
          (
            'old-sync', 'account-A', 'order', 'old-order',
            'create', '{"preserved":true}', 'retrying',
            2, 'Temporary network error', 1790000000
          ),
          (
            'unowned-sync', NULL, 'legacy', 'legacy-entity',
            'update', '{}', 'pending',
            0, NULL, 1790000000
          );
      ''');

      final tables = raw
          .select(
            "SELECT name FROM sqlite_master "
            "WHERE type = 'table' AND name NOT LIKE 'sqlite_%';",
          )
          .map((row) => row['name'] as String);

      raw.execute('''
        INSERT INTO supplier_discovery_cache
          (user_id, supplier_id, name)
        VALUES
          ('account-A', 'supplier-1', 'Supplier A'),
          ('account-B', 'supplier-1', 'Supplier B');
      ''');

      // Snapshot every pre-existing table, not only attendance-related data.

      oldData = {
        for (final table in tables)
          table: raw
              .select('SELECT * FROM "$table";')
              .map((row) => Map<String, Object?>.from(row))
              .toList(),
      };

      expect(oldData['product_records'], hasLength(1));
      expect(oldData['order_records'], hasLength(1));
      expect(oldData['order_item_records'], hasLength(1));
      expect(oldData['sync_operations'], hasLength(2));
      expect(oldData['supplier_discovery_cache'], hasLength(2));

      expect(raw.select('PRAGMA foreign_key_check;'), isEmpty);
    } finally {
      raw.close();
    }

    // Open the persisted historical file using today's AppDatabase.

    final upgraded = AppDatabase.forTesting(NativeDatabase(file));

    try {
      await upgraded.customSelect('SELECT 1;').get();
      expect(upgraded.schemaVersion, 25);

      final version = await upgraded
          .customSelect('PRAGMA user_version;')
          .getSingle();

      expect(version.read<int>('user_version'), 25);
    } finally {
      await upgraded.close();
    }

    // Inspect the resulting database independently of Drift.

    final migrated = sqlite.sqlite3.open(file.path);

    try {
      final newSchema = schemaObjects(migrated);

      for (final entry in oldSchema.entries) {
        expect(
          newSchema[entry.key],
          entry.key == 'table:order_records'
              ? expectedV21OrderSchema(entry.value as String)
              : entry.value,
          reason: 'Legacy schema changed: ${entry.key}',
        );
      }

      for (final entry in oldData.entries) {
        final actual = migrated
            .select('SELECT * FROM "${entry.key}";')
            .map((row) => Map<String, Object?>.from(row))
            .toList();

        expect(
          actual,
          unorderedEquals(
            entry.key == 'order_records'
                ? entry.value.map(
                    (row) => <String, Object?>{
                      ...row,
                      'order_number': null,
                      'buyer_business_id': null,
                      'buyer_business_name': null,
                    },
                  )
                : entry.value,
          ),
          reason: 'Legacy data changed: ${entry.key}',
        );
      }

      final addedTables = newSchema.keys
          .where(
            (key) => key.startsWith('table:') && !oldSchema.containsKey(key),
          )
          .map((key) => key.substring(6))
          .toSet();

      expect(addedTables, {
        ...attendanceTables,
        'order_recipient_records',
        'attendance_restore_events',
        'attendance_restore_progress_records',
      });

      for (final table in attendanceTables) {
        expect(
          migrated
              .select('SELECT COUNT(*) AS total FROM "$table";')
              .single['total'],
          0,
        );
      }

      expect(
        newSchema.keys,
        containsAll([
          'index:attendance_membership_workdate_unique',
          'index:attendance_owner_server_id_unique',
          'index:sync_operations_attendance_owner_status_created_index',
          'trigger:employee_work_schedule_validate_insert',
          'trigger:employee_work_schedule_validate_update',
          'trigger:attendance_records_validate_insert',
          'trigger:attendance_records_validate_update',
          'trigger:attendance_records_immutable_update',
          'trigger:attendance_records_official_correction_update',
          'trigger:sync_operations_attendance_owner_insert',
          'trigger:sync_operations_attendance_owner_update',
        ]),
      );

      // Verify that the new Outbox rule works after the real migration.
      expect(
        () => migrated.execute('''
          INSERT INTO sync_operations (
            id, owner_user_id, entity_type, entity_id,
            operation, payload_json, created_at
          ) VALUES (
            'invalid-attendance', NULL, 'attendance', 'employee-1',
            'check_in', '{}', 1790000000
          );
        '''),
        throwsA(
          isA<sqlite.SqliteException>().having(
            (error) => error.toString(),
            'message',
            contains('Attendance SyncOperation requires ownerUserId'),
          ),
        ),
      );

      expect(migrated.select('PRAGMA user_version;').single.values.single, 25);

      expect(
        migrated.select('PRAGMA integrity_check;').single.values.single,
        'ok',
      );

      expect(migrated.select('PRAGMA foreign_key_check;'), isEmpty);

      stdout.writeln('V17_TO_V18_MIGRATION: PASSED');
      stdout.writeln('LEGACY_SCHEMA_PRESERVED: True');
      stdout.writeln('LEGACY_DATA_PRESERVED: True');
      stdout.writeln('NEW_TABLES_CREATED: 6');
      stdout.writeln('INTEGRITY_CHECK: ok');
      stdout.writeln('FOREIGN_KEY_CHECK: clean');
    } finally {
      migrated.close();
    }
  });
}
