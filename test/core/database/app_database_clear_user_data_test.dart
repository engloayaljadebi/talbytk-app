import 'package:drift/drift.dart';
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

  Future<void> seedProduct({
    required String id,
    required String? ownerUserId,
    required String syncStatus,
  }) async {
    final now = DateTime.utc(2027, 1, 1);
    await db.into(db.productRecords).insert(
          ProductRecordsCompanion.insert(
            id: id,
            ownerUserId: Value(ownerUserId),
            supplierId: 'sup-1',
            supplierName: 'Supplier 1',
            name: 'Product $id',
            price: 10.0,
            syncStatus: Value(syncStatus),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> seedNotification({
    required String id,
    required String userId,
  }) async {
    final now = DateTime.utc(2027, 1, 1);
    await db.into(db.notificationRecords).insert(
          NotificationRecordsCompanion.insert(
            id: id,
            userId: userId,
            type: 'order',
            title: 'Title $id',
            body: 'Body $id',
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  test('clearUserData preserves pending sync and isolates other users', () async {
    await seedNotification(id: 'n-a', userId: 'user-a');
    await seedNotification(id: 'n-b', userId: 'user-b');
    await seedProduct(id: 'p-sync-a', ownerUserId: 'user-a', syncStatus: 'synced');
    await seedProduct(
      id: 'p-pend-a',
      ownerUserId: 'user-a',
      syncStatus: 'pendingCreate',
    );
    await seedProduct(id: 'p-sync-b', ownerUserId: 'user-b', syncStatus: 'synced');
    await seedProduct(id: 'p-null', ownerUserId: null, syncStatus: 'synced');

    await db.clearUserData('user-a', preservePendingSync: true);

    final notifications = await db.select(db.notificationRecords).get();
    expect(notifications.map((n) => n.id), ['n-b']);

    final products = await db.select(db.productRecords).get();
    expect(
      products.map((p) => p.id).toSet(),
      {'p-pend-a', 'p-sync-b', 'p-null'},
    );
  });

  test('clearUserData with preservePendingSync false clears all rows for target user only', () async {
    await seedProduct(
      id: 'p-pend-a',
      ownerUserId: 'user-a',
      syncStatus: 'pendingCreate',
    );
    await seedProduct(id: 'p-sync-b', ownerUserId: 'user-b', syncStatus: 'synced');
    await seedProduct(id: 'p-null', ownerUserId: null, syncStatus: 'synced');

    await db.clearUserData('user-a', preservePendingSync: false);

    final products = await db.select(db.productRecords).get();
    expect(products.map((p) => p.id).toSet(), {'p-sync-b', 'p-null'});
  });

  test('wipeAllUserData clears every table', () async {
    await seedNotification(id: 'n-a', userId: 'user-a');
    await seedProduct(id: 'p-sync-b', ownerUserId: 'user-b', syncStatus: 'synced');
    await seedProduct(id: 'p-null', ownerUserId: null, syncStatus: 'synced');

    await db.wipeAllUserData();

    expect(await db.select(db.notificationRecords).get(), isEmpty);
    expect(await db.select(db.productRecords).get(), isEmpty);
  });
}
