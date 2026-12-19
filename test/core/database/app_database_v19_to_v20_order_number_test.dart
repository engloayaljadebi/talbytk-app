import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:talbytk/core/database/app_database.dart';

const _fixture = 'test/core/database/fixtures/schema_v19.json';

const _number = 'TK-000000000125';

const _tables = ['order_records', 'order_item_records', 'sync_operations'];

List<Map<String, Object?>> _rows(sqlite.Database db, String table) {
  return db
      .select('SELECT * FROM "$table" ORDER BY id')
      .map((row) => Map<String, Object?>.from(row))
      .toList();
}

void _createV19(sqlite.Database db) {
  final schema =
      jsonDecode(File(_fixture).readAsStringSync()) as Map<String, dynamic>;

  expect(schema['schemaVersion'], 19);

  final objects = schema['objects'] as List<dynamic>;

  expect(objects, hasLength(41));

  db.execute('PRAGMA foreign_keys = ON');

  for (final type in ['table', 'index', 'view', 'trigger']) {
    for (final entry in objects) {
      final object = entry as Map<String, dynamic>;

      if (object['type'] == type) {
        db.execute(object['sql'] as String);
      }
    }
  }

  db.execute('PRAGMA user_version = 19');

  final columns = db.select('PRAGMA table_info(order_records)');

  expect(columns.any((row) => row['name'] == 'order_number'), isFalse);

  db.execute('''
    INSERT INTO order_records
      (id, owner_user_id, status, notes, created_at, updated_at)
    VALUES
      ('server-order-a', 'owner-a', 'pending',
       'Server order notes', 1000, 1001),
      ('local-order-b', 'owner-b', 'pending',
       'Offline order notes', 2000, 2001)
  ''');

  db.execute('''
    INSERT INTO order_item_records
      (id, order_id, product_id, supplier_id, supplier_name,
       product_name, unit_price, quantity, unit, note)
    VALUES
      ('item-a', 'server-order-a', 'product-a', 'supplier-a',
       'Supplier A', 'Product A', 1500, 3, 'kg', 'Keep item A'),
      ('item-b', 'local-order-b', 'product-b', 'supplier-b',
       'Supplier B', 'Product B', 2500, 2, 'box', 'Keep item B')
  ''');

  db.execute(
    '''
    INSERT INTO sync_operations
      (id, owner_user_id, entity_type, entity_id, operation,
       payload_json, status, attempts, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  ''',
    [
      'sync-b',
      'owner-b',
      'order',
      'local-order-b',
      'create',
      jsonEncode({
        'idempotencyKey': '550e8400-e29b-41d4-a716-446655440099',
        'notes': 'Offline order notes',
        'supplierIds': ['supplier-b'],
        'items': [
          {'productId': 'product-b', 'quantity': 2},
        ],
      }),
      'pending',
      2,
      2000,
    ],
  );

  expect(db.select('PRAGMA foreign_key_check'), isEmpty);
}

Future<void> _upgrade(File file) async {
  final database = AppDatabase.forTesting(NativeDatabase(file));

  try {
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();

    expect(database.schemaVersion, 26);
    expect(version.read<int>('user_version'), 26);
  } finally {
    await database.close();
  }
}

void _checkStructure(sqlite.Database db) {
  final columns = db.select('PRAGMA table_info(order_records)');

  final numberColumns = columns
      .where((row) => row['name'] == 'order_number')
      .toList();

  expect(numberColumns, hasLength(1));

  final column = numberColumns.single;

  expect(column['type'], 'TEXT');
  expect(column['notnull'], 0);
  expect(column['dflt_value'], isNull);

  expect(db.select('PRAGMA user_version').single['user_version'], 26);

  expect(db.select('PRAGMA foreign_key_check'), isEmpty);

  expect(db.select('PRAGMA integrity_check').single.values.single, 'ok');
}

void main() {
  group('Drift V19 to V20 order reference migration', () {
    late Directory directory;
    late File file;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('talbytk_v19_v20_');

      file = File('${directory.path}/migration.sqlite');
    });

    tearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    test('V20 to V21 preserves existing orders and buyer identity', () async {
      final original = sqlite.sqlite3.open(file.path);

      final before = <String, List<Map<String, Object?>>>{};

      try {
        _createV19(original);

        original.execute(
          'ALTER TABLE order_records ADD COLUMN order_number TEXT NULL',
        );

        original.execute('PRAGMA user_version = 20');

        original.execute(
          'UPDATE order_records SET order_number = ? '
          'WHERE id = (SELECT id FROM order_records ORDER BY id LIMIT 1)',
          [_number],
        );

        for (final table in _tables) {
          before[table] = _rows(original, table);
        }

        expect(before['order_records'], hasLength(2));
        expect(before['order_item_records'], hasLength(2));
        expect(before['sync_operations'], hasLength(1));
        expect(
          original.select('PRAGMA user_version').single['user_version'],
          20,
        );
      } finally {
        original.close();
      }

      await _upgrade(file);

      final migrated = sqlite.sqlite3.open(file.path);

      try {
        _checkStructure(migrated);

        final columns = migrated.select('PRAGMA table_info(order_records)');

        for (final name in ['buyer_business_id', 'buyer_business_name']) {
          final matching = columns.where((row) => row['name'] == name);

          expect(matching, hasLength(1));
          expect(matching.single['type'], 'TEXT');
          expect(matching.single['notnull'], 0);
        }

        for (final table in _tables) {
          final expected = before[table]!
              .map(
                (row) => <String, Object?>{
                  ...row,
                  if (table == 'order_records') 'buyer_business_id': null,
                  if (table == 'order_records') 'buyer_business_name': null,
                },
              )
              .toList();

          expect(_rows(migrated, table), expected, reason: table);
        }

        migrated.execute(
          'UPDATE order_records '
          'SET buyer_business_id = ?, buyer_business_name = ? '
          'WHERE order_number = ?',
          [
            '88888888-8888-4888-8888-888888888888',
            'مؤسسة الأمل للتجارة',
            _number,
          ],
        );

        expect(migrated.select('PRAGMA foreign_key_check'), isEmpty);
      } finally {
        migrated.close();
      }

      await _upgrade(file);

      final reopened = sqlite.sqlite3.open(file.path);

      try {
        final row = reopened.select(
          'SELECT buyer_business_id, buyer_business_name '
          'FROM order_records WHERE order_number = ?',
          [_number],
        ).single;

        expect(
          row['buyer_business_id'],
          '88888888-8888-4888-8888-888888888888',
        );

        expect(row['buyer_business_name'], 'مؤسسة الأمل للتجارة');

        expect(_rows(reopened, 'sync_operations'), before['sync_operations']);

        expect(
          reopened.select('PRAGMA integrity_check').single.values.first,
          'ok',
        );
      } finally {
        reopened.close();
      }
    });

    test('preserves every existing order, item and outbox field', () async {
      final before = <String, List<Map<String, Object?>>>{};

      final original = sqlite.sqlite3.open(file.path);

      try {
        _createV19(original);

        for (final table in _tables) {
          before[table] = _rows(original, table);
        }

        expect(before['order_records'], hasLength(2));
        expect(before['order_item_records'], hasLength(2));
        expect(before['sync_operations'], hasLength(1));
      } finally {
        original.close();
      }

      await _upgrade(file);

      final migrated = sqlite.sqlite3.open(file.path);

      try {
        _checkStructure(migrated);

        for (final table in _tables) {
          final expected = before[table]!
              .map(
                (row) => <String, Object?>{
                  ...row,
                  if (table == 'order_records') 'order_number': null,
                  if (table == 'order_records') 'buyer_business_id': null,
                  if (table == 'order_records') 'buyer_business_name': null,
                },
              )
              .toList();

          expect(_rows(migrated, table), expected, reason: table);
        }
      } finally {
        migrated.close();
      }
    });

    test('persists the official number after closing and reopening', () async {
      final original = sqlite.sqlite3.open(file.path);

      try {
        _createV19(original);
      } finally {
        original.close();
      }

      await _upgrade(file);

      final writer = sqlite.sqlite3.open(file.path);

      try {
        writer.execute(
          'UPDATE order_records SET order_number = ? WHERE id = ?',
          [_number, 'server-order-a'],
        );
      } finally {
        writer.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));

      try {
        final orders = await reopened.select(reopened.orderRecords).get();

        expect(orders, hasLength(2));

        final server = orders.singleWhere((row) => row.id == 'server-order-a');

        final pending = orders.singleWhere((row) => row.id == 'local-order-b');

        expect(server.orderNumber, _number);
        expect(server.ownerUserId, 'owner-a');
        expect(pending.orderNumber, isNull);
        expect(pending.ownerUserId, 'owner-b');

        final operations = await reopened.select(reopened.syncOperations).get();

        expect(operations, hasLength(1));
        expect(operations.single.entityId, pending.id);
        expect(operations.single.attempts, 2);
      } finally {
        await reopened.close();
      }
    });

    test(
      'handles an existing compatible column without duplicating it',
      () async {
        final original = sqlite.sqlite3.open(file.path);

        try {
          _createV19(original);

          original.execute(
            'ALTER TABLE order_records ADD COLUMN order_number TEXT NULL',
          );

          original.execute(
            'UPDATE order_records SET order_number = ? WHERE id = ?',
            [_number, 'server-order-a'],
          );
        } finally {
          original.close();
        }

        await _upgrade(file);

        final migrated = sqlite.sqlite3.open(file.path);

        try {
          _checkStructure(migrated);

          final result = migrated.select(
            'SELECT order_number FROM order_records WHERE id = ?',
            ['server-order-a'],
          );

          expect(result.single['order_number'], _number);

          expect(_rows(migrated, 'order_records'), hasLength(2));
          expect(_rows(migrated, 'sync_operations'), hasLength(1));
        } finally {
          migrated.close();
        }
      },
    );
  });
}
