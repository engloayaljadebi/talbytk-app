import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';

AccountSessionFence accountFence(String id) {
  final session = AuthSessionEntity(
    user: AuthUserEntity(
      id: id,
      username: id,
      displayName: id,
      status: 'active',
      lastLoginAt: null,
      contacts: const <AuthContactEntity>[],
    ),
  );

  return AccountSessionFence(() => session);
}

OrderSupplierModel supplier(String id, String name) {
  return OrderSupplierModel(id: id, name: name);
}

OrderModel sampleOrder(String id, List<OrderSupplierModel> recipients) {
  return OrderModel(
    id: id,
    status: 'pending',
    createdAt: DateTime.utc(2026, 12, 15),
    recipients: recipients,
    items: const [
      OrderItemModel(
        productId: 'product-1',
        productName: 'Test product',
        supplierId: 'source-supplier',
        supplierName: 'Source supplier',
        quantity: 2,
        unitPrice: 100,
      ),
    ],
  );
}

void main() {
  group('Phase 3E recipient isolation', () {
    late AppDatabase database;
    late OrdersLocalDataSource accountA;
    late OrdersLocalDataSource accountB;

    final futureCompany = supplier('supplier-1', 'شركة المستقبل');

    final lightCompany = supplier('supplier-2', 'شركة النور');

    final creativeCompany = supplier('supplier-3', 'شركة الإبداع');

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());

      accountA = OrdersLocalDataSource(
        database,
        sessionFence: accountFence('account-A'),
      );

      accountB = OrdersLocalDataSource(
        database,
        sessionFence: accountFence('account-B'),
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('01 restores multiple Arabic recipients', () async {
      await accountA.saveOrder(
        sampleOrder('order-A', [futureCompany, lightCompany]),
      );

      final order = (await accountA.getOrders()).single;

      expect(order.recipients, hasLength(2));

      expect(
        order.recipients.map((r) => r.name),
        unorderedEquals(['شركة المستقبل', 'شركة النور']),
      );
    });

    test('02 paginated orders preserve recipients', () async {
      await accountA.saveOrder(
        sampleOrder('order-A', [futureCompany, lightCompany]),
      );

      final page = await accountA.getOrdersPage(page: 1, perPage: 10);

      expect(page.items, hasLength(1));

      expect(
        page.items.single.recipients.map((r) => r.id),
        unorderedEquals(['supplier-1', 'supplier-2']),
      );
    });

    test('03 another account cannot read recipients', () async {
      await accountA.saveOrder(sampleOrder('order-A', [futureCompany]));

      expect(await accountB.getOrders(), isEmpty);

      final page = await accountB.getOrdersPage(page: 1);

      expect(page.items, isEmpty);

      expect(await accountB.getPendingCreateOrders(), isEmpty);
    });

    test('04 two accounts keep independent recipients', () async {
      await accountA.saveOrder(sampleOrder('order-A', [futureCompany]));

      await accountB.saveOrder(sampleOrder('order-B', [creativeCompany]));

      final a = (await accountA.getOrders()).single;
      final b = (await accountB.getOrders()).single;

      expect(a.id, 'order-A');
      expect(b.id, 'order-B');

      expect(a.recipients.single.name, 'شركة المستقبل');
      expect(b.recipients.single.name, 'شركة الإبداع');

      expect(a.recipients.any((r) => r.id == 'supplier-3'), isFalse);

      expect(b.recipients.any((r) => r.id == 'supplier-1'), isFalse);
    });

    test('05 replacing recipients removes stale suppliers', () async {
      await accountA.saveOrder(
        sampleOrder('order-A', [futureCompany, lightCompany]),
      );

      await accountA.saveOrder(sampleOrder('order-A', [creativeCompany]));

      final order = (await accountA.getOrders()).single;

      expect(order.recipients, hasLength(1));
      expect(order.recipients.single.id, 'supplier-3');

      final stored = await database
          .select(database.orderRecipientRecords)
          .get();

      expect(stored, hasLength(1));
      expect(stored.single.supplierId, 'supplier-3');
    });

    test('06 repeated save does not duplicate recipients', () async {
      final order = sampleOrder('order-A', [futureCompany, lightCompany]);

      await accountA.saveOrder(order);
      await accountA.saveOrder(order);
      await accountA.saveOrder(order);

      final stored = await database
          .select(database.orderRecipientRecords)
          .get();

      expect(stored, hasLength(2));
    });

    test('07 same supplier may receive different orders', () async {
      await accountA.saveOrder(sampleOrder('order-A1', [futureCompany]));

      await accountA.saveOrder(sampleOrder('order-A2', [futureCompany]));

      final orders = await accountA.getOrders();

      expect(orders, hasLength(2));

      for (final order in orders) {
        expect(order.recipients.single.id, 'supplier-1');
      }

      final stored = await database
          .select(database.orderRecipientRecords)
          .get();

      expect(stored, hasLength(2));
    });

    test('08 removed server orders leave no orphan recipients', () async {
      await accountA.saveOrder(
        sampleOrder('order-A', [futureCompany, lightCompany]),
      );

      await accountA.replaceServerSnapshotPreservingPendingCreates(
        <OrderModel>[],
      );

      expect(await accountA.getOrders(), isEmpty);

      final remaining = await database
          .select(database.orderRecipientRecords)
          .get();

      expect(
        remaining,
        isEmpty,
        reason: 'Removed orders must not leave orphan recipients.',
      );
    });

    test(
      '09 account cleanup never removes another account recipients',
      () async {
        await accountA.saveOrder(sampleOrder('order-A', [futureCompany]));

        await accountB.saveOrder(sampleOrder('order-B', [creativeCompany]));

        await accountA.replaceServerSnapshotPreservingPendingCreates(
          <OrderModel>[],
        );

        expect(await accountA.getOrders(), isEmpty);

        final b = (await accountB.getOrders()).single;

        expect(b.id, 'order-B');
        expect(b.recipients.single.id, 'supplier-3');

        final stored = await database
            .select(database.orderRecipientRecords)
            .get();

        expect(stored, hasLength(1));
        expect(stored.single.orderId, 'order-B');
        expect(stored.single.supplierId, 'supplier-3');
      },
    );

    test('10 restoring account A retains its permitted recipients', () async {
      await accountA.saveOrder(sampleOrder('order-A', [futureCompany]));

      await accountB.saveOrder(sampleOrder('order-B', [creativeCompany]));

      final restoredA = OrdersLocalDataSource(
        database,
        sessionFence: accountFence('account-A'),
      );

      final restored = (await restoredA.getOrders()).single;

      expect(restored.id, 'order-A');
      expect(restored.recipients.single.name, 'شركة المستقبل');
    });

    test('11 successful legacy reconciliation removes temporary recipient rows and preserves official server recipients', () async {
      final pending = await accountA.createOrder(
        CreateOrderModel(
          buyerBusinessId: 'buyer-A',
          supplierIds: const ['sup-temp'],
          items: [
            OrderItemModel(
              productId: 'p1',
              productName: 'Item',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          ],
        ),
      );
      await database.into(database.orderRecipientRecords).insertOnConflictUpdate(
            OrderRecipientRecordsCompanion.insert(
              orderId: pending.id,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          );

      await accountA.completeCreateSync(
        localOrderId: pending.id,
        operationId: 'order:create:${pending.id}',
        remoteOrder: sampleOrder('srv-A-11', [futureCompany]),
      );

      final rows = await (database.select(database.orderRecipientRecords)
            ..where((t) => t.orderId.equals(pending.id)))
          .get();
      expect(rows, isEmpty);
      final restored = await accountA.getOrders();
      expect(restored.single.recipients.single.name, 'شركة المستقبل');
    });

    test('12 discarding a legacy pending order removes its recipient rows, items and outbox operation', () async {
      final pending = await accountA.createOrder(
        CreateOrderModel(
          buyerBusinessId: 'buyer-A',
          supplierIds: const ['sup-temp'],
          items: [
            OrderItemModel(
              productId: 'p1',
              productName: 'Item',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          ],
        ),
      );
      await database.into(database.orderRecipientRecords).insertOnConflictUpdate(
            OrderRecipientRecordsCompanion.insert(
              orderId: pending.id,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          );

      await accountA.discardPendingCreate(
        localOrderId: pending.id,
        operationId: 'order:create:${pending.id}',
      );

      expect(await accountA.getOrders(), isEmpty);
      expect(await accountA.getPendingCreateOrders(), isEmpty);
      final rows = await (database.select(database.orderRecipientRecords)
            ..where((t) => t.orderId.equals(pending.id)))
          .get();
      expect(rows, isEmpty);
    });

    test('13 account B cannot discard account A pending order', () async {
      final pending = await accountA.createOrder(
        CreateOrderModel(
          buyerBusinessId: 'buyer-A',
          supplierIds: const ['sup-temp'],
          items: [
            OrderItemModel(
              productId: 'p1',
              productName: 'Item',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          ],
        ),
      );

      await expectLater(
        accountB.discardPendingCreate(
          localOrderId: pending.id,
          operationId: 'order:create:${pending.id}',
        ),
        throwsA(isA<StateError>()),
      );

      expect(await accountA.getOrders(), hasLength(1));
      expect(await accountA.getPendingCreateOrders(), hasLength(1));
    });

    test('14 account B cannot complete account A pending synchronization', () async {
      final pending = await accountA.createOrder(
        CreateOrderModel(
          buyerBusinessId: 'buyer-A',
          supplierIds: const ['sup-temp'],
          items: [
            OrderItemModel(
              productId: 'p1',
              productName: 'Item',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          ],
        ),
      );

      await expectLater(
        accountB.completeCreateSync(
          localOrderId: pending.id,
          operationId: 'order:create:${pending.id}',
          remoteOrder: sampleOrder('srv-B-14', [creativeCompany]),
        ),
        throwsA(isA<StateError>()),
      );

      expect(await accountA.getOrders(), hasLength(1));
      expect(await accountB.getOrders(), isEmpty);
    });

    test('15 refreshing server snapshot preserves protected legacy pending orders and their recipients', () async {
      final pending = await accountA.createOrder(
        CreateOrderModel(
          buyerBusinessId: 'buyer-A',
          supplierIds: const ['sup-temp'],
          items: [
            OrderItemModel(
              productId: 'p1',
              productName: 'Item',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          ],
        ),
      );
      await database.into(database.orderRecipientRecords).insertOnConflictUpdate(
            OrderRecipientRecordsCompanion.insert(
              orderId: pending.id,
              supplierId: 'sup-temp',
              supplierName: 'مورد مؤقت',
            ),
          );

      await accountA.saveOrder(sampleOrder('srv-A-15', [futureCompany]));

      final ordersA = await accountA.getOrders();
      expect(ordersA.map((o) => o.id), containsAll([pending.id, 'srv-A-15']));
      final pendingAfter = ordersA.firstWhere((o) => o.id == pending.id);
      expect(pendingAfter.recipients.single.name, 'مورد مؤقت');
    });
  });
}
