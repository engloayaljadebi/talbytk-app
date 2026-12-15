import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import '../../../../../support/legacy_order_test_fence.dart';

void main() {
  group('OrdersLocalDataSource', () {
    late OrdersLocalDataSource dataSource;
    late AppDatabase database;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());

      dataSource = OrdersLocalDataSource(
        database,
        sessionFence: createLegacyOrderTestFence(),
      );
    });

    tearDown(() async {
      await database.close();
    });

    const officialNumber = 'TK-000000000125';
    const differentNumber = 'TK-000000000126';

    OrderModel referenceOrder({
      String id = 'server-order-125',
      String? number,
      String notes = 'Original notes',
    }) {
      return OrderModel(
        id: id,
        orderNumber: number,
        status: 'pending',
        createdAt: DateTime.utc(2026, 12, 15),
        notes: notes,
        items: const [
          OrderItemModel(
            productId: 'product-reference',
            productName: 'Reference product',
            supplierId: 'supplier-reference',
            supplierName: 'Reference supplier',
            quantity: 2,
            unitPrice: 100,
          ),
        ],
      );
    }

    test('V21 stores buyer identity with official order number', () async {
      final order = referenceOrder(number: officialNumber).copyWith(
        buyerBusinessId: 'buyer-business-1',
        buyerBusinessName: 'Buyer Business',
      );

      final saved = await dataSource.saveOrder(order);

      expect(saved.buyerBusinessId, 'buyer-business-1');
      expect(saved.buyerBusinessName, 'Buyer Business');
      expect(saved.orderNumber, officialNumber);

      final rows = await database.select(database.orderRecords).get();

      expect(rows.single.buyerBusinessId, 'buyer-business-1');
      expect(rows.single.buyerBusinessName, 'Buyer Business');
      expect(rows.single.orderNumber, officialNumber);
    });

    test('V21 restores buyer identity from local orders', () async {
      await dataSource.saveOrder(
        referenceOrder(number: officialNumber).copyWith(
          buyerBusinessId: 'buyer-business-1',
          buyerBusinessName: 'Buyer Business',
        ),
      );

      final orders = await dataSource.getOrders();

      expect(orders.single.buyerBusinessId, 'buyer-business-1');
      expect(orders.single.buyerBusinessName, 'Buyer Business');
      expect(orders.single.orderNumber, officialNumber);
      expect(orders.single.items.single.quantity, 2);
    });

    test('V21 preserves buyer identity when refresh omits it', () async {
      await dataSource.saveOrder(
        referenceOrder(number: officialNumber).copyWith(
          buyerBusinessId: 'buyer-business-1',
          buyerBusinessName: 'Buyer Business',
        ),
      );

      await dataSource.saveOrder(
        referenceOrder(number: officialNumber, notes: 'Updated'),
      );

      final orders = await dataSource.getOrders();

      expect(orders.single.buyerBusinessId, 'buyer-business-1');
      expect(orders.single.buyerBusinessName, 'Buyer Business');
      expect(orders.single.notes, 'Updated');
    });

    test('V21 rejects a conflicting buyer business', () async {
      await dataSource.saveOrder(
        referenceOrder(number: officialNumber).copyWith(
          buyerBusinessId: 'buyer-business-1',
          buyerBusinessName: 'Original Business',
        ),
      );

      await expectLater(
        dataSource.saveOrder(
          referenceOrder(number: officialNumber).copyWith(
            buyerBusinessId: 'buyer-business-2',
            buyerBusinessName: 'Different Business',
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final orders = await dataSource.getOrders();

      expect(orders.single.buyerBusinessId, 'buyer-business-1');
      expect(orders.single.buyerBusinessName, 'Original Business');
      expect(orders.single.orderNumber, officialNumber);
    });

    test('V21 accepts legacy orders without buyer identity', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      final orders = await dataSource.getOrders();

      expect(orders.single.buyerBusinessId, isNull);
      expect(orders.single.buyerBusinessName, isNull);
      expect(orders.single.orderNumber, officialNumber);
    });

    test('V21 preserves Arabic commercial names', () async {
      await dataSource.saveOrder(
        referenceOrder(number: officialNumber).copyWith(
          buyerBusinessId: 'buyer-business-1',
          buyerBusinessName: 'مؤسسة الأمل للتجارة',
        ),
      );

      final orders = await dataSource.getOrders();

      expect(orders.single.buyerBusinessName, 'مؤسسة الأمل للتجارة');
      expect(orders.single.orderNumber, officialNumber);
    });

    test('stores and returns the official order number', () async {
      final saved = await dataSource.saveOrder(
        referenceOrder(number: officialNumber),
      );

      expect(saved.orderNumber, officialNumber);
      expect(saved.id, 'server-order-125');

      final rows = await database.select(database.orderRecords).get();

      expect(rows, hasLength(1));
      expect(rows.single.orderNumber, officialNumber);
    });

    test('reads the official number from local orders', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      final orders = await dataSource.getOrders();

      expect(orders.single.orderNumber, officialNumber);
      expect(orders.single.id, 'server-order-125');
      expect(orders.single.items.single.quantity, 2);
    });

    test('preserves the official number in pagination', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      final page = await dataSource.getOrdersPage(page: 1);

      expect(page.items.single.orderNumber, officialNumber);
      expect(page.items.single.id, 'server-order-125');
    });

    test('accepts legacy orders without an official number', () async {
      final saved = await dataSource.saveOrder(referenceOrder());

      expect(saved.orderNumber, isNull);

      final orders = await dataSource.getOrders();

      expect(orders.single.orderNumber, isNull);
    });

    test('allows the server to assign a missing reference', () async {
      await dataSource.saveOrder(referenceOrder());

      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      final orders = await dataSource.getOrders();

      expect(orders, hasLength(1));
      expect(orders.single.orderNumber, officialNumber);
    });

    test('a legacy response cannot erase a known reference', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      final saved = await dataSource.saveOrder(
        referenceOrder(notes: 'Updated notes'),
      );

      expect(saved.orderNumber, officialNumber);

      final orders = await dataSource.getOrders();

      expect(orders.single.orderNumber, officialNumber);
      expect(orders.single.notes, 'Updated notes');
    });

    test('rejects a conflicting reference without changing data', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      await expectLater(
        dataSource.saveOrder(
          referenceOrder(number: differentNumber, notes: 'Rejected notes'),
        ),
        throwsStateError,
      );

      final orders = await dataSource.getOrders();

      expect(orders, hasLength(1));
      expect(orders.single.orderNumber, officialNumber);
      expect(orders.single.notes, 'Original notes');
      expect(orders.single.items.single.quantity, 2);
    });

    test('snapshot refresh preserves a known reference', () async {
      await dataSource.saveOrder(referenceOrder(number: officialNumber));

      await dataSource.replaceServerSnapshotPreservingPendingCreates([
        referenceOrder(notes: 'Snapshot notes'),
      ]);

      final orders = await dataSource.getOrders();

      expect(orders, hasLength(1));
      expect(orders.single.orderNumber, officialNumber);
      expect(orders.single.notes, 'Snapshot notes');
    });

    test('offline creation never invents an official number', () async {
      final created = await dataSource.createOrder(
        CreateOrderModel(
          supplierIds: const ['supplier-reference'],
          items: referenceOrder().items,
        ),
      );

      expect(created.id, startsWith('local-order-'));
      expect(created.orderNumber, isNull);

      final pending = await dataSource.getPendingCreateOrders();

      expect(pending, hasLength(1));
      expect(pending.single.id, created.id);
      expect(pending.single.orderNumber, isNull);

      final rows = await database.select(database.orderRecords).get();

      expect(rows.single.orderNumber, isNull);
    });

    test(
      'persists a multi-supplier order across data source instances',
      () async {
        final CreateOrderModel request = CreateOrderModel(
          supplierIds: const ['supplier-1'],
          items: const [
            OrderItemModel(
              productId: 'product-1',
              productName: 'Product 1',
              unitPrice: 100,
              quantity: 2,
              supplierId: 'supplier-1',
              supplierName: 'Supplier 1',
            ),
            OrderItemModel(
              productId: 'product-2',
              productName: 'Product 2',
              unitPrice: 200,
              quantity: 1,
              supplierId: 'supplier-2',
              supplierName: 'Supplier 2',
            ),
          ],
          notes: 'Multi supplier order',
        );

        final OrderModel created = await dataSource.createOrder(request);

        final OrdersLocalDataSource reloadedDataSource = OrdersLocalDataSource(
          database,
          sessionFence: createLegacyOrderTestFence(),
        );

        final List<OrderModel> orders = await reloadedDataSource.getOrders();

        expect(orders, hasLength(1));

        final OrderModel persisted = orders.single;

        expect(persisted.id, created.id);
        expect(persisted.status, 'pending');
        expect(persisted.notes, 'Multi supplier order');
        expect(persisted.items, hasLength(2));

        expect(persisted.items.map((item) => item.supplierId).toSet(), {
          'supplier-1',
          'supplier-2',
        });

        expect(persisted.items[0].supplierName, 'Supplier 1');

        expect(persisted.items[1].supplierName, 'Supplier 2');
      },
    );

    test(
      'creates one order containing items from multiple suppliers',
      () async {
        final CreateOrderModel request = CreateOrderModel(
          supplierIds: const ['supplier-1'],
          items: const [
            OrderItemModel(
              productId: 'product-1',
              productName: 'Product 1',
              unitPrice: 100,
              quantity: 2,
              supplierId: 'supplier-1',
              supplierName: 'Supplier 1',
            ),
            OrderItemModel(
              productId: 'product-2',
              productName: 'Product 2',
              unitPrice: 200,
              quantity: 1,
              supplierId: 'supplier-2',
              supplierName: 'Supplier 2',
            ),
          ],
        );

        final OrderModel created = await dataSource.createOrder(request);

        expect(created.items, hasLength(2));

        expect(created.items[0].supplierId, 'supplier-1');

        expect(created.items[0].supplierName, 'Supplier 1');

        expect(created.items[1].supplierId, 'supplier-2');

        expect(created.items[1].supplierName, 'Supplier 2');

        expect(created.items.map((item) => item.supplierId).toSet(), {
          'supplier-1',
          'supplier-2',
        });
      },
    );

    test('creates an order and preserves supplier data per item', () async {
      final CreateOrderModel request = CreateOrderModel(
        supplierIds: const ['supplier-1'],
        items: const [
          OrderItemModel(
            supplierId: 'supplier-1',
            supplierName: 'مؤسسة الأمل',
            productId: 'product-1',
            productName: 'شاحن سريع',
            unitPrice: 4500,
            quantity: 2,
          ),
        ],
      );

      final OrderModel created = await dataSource.createOrder(request);

      final List<OrderModel> orders = await dataSource.getOrders();

      expect(created.id, isNotEmpty);
      expect(created.id, startsWith('local-order-'));

      expect(created.status, 'pending');
      expect(created.items, hasLength(1));

      expect(created.items.single.supplierId, 'supplier-1');

      expect(created.items.single.supplierName, 'مؤسسة الأمل');

      expect(orders, hasLength(1));
      expect(orders.single.id, created.id);

      expect(orders.single.items.single.quantity, 2);

      expect(orders.single.items.single.supplierId, 'supplier-1');

      expect(orders.single.items.single.supplierName, 'مؤسسة الأمل');
    });

    test('updates order status and keeps supplier data per item', () async {
      final CreateOrderModel request = CreateOrderModel(
        supplierIds: const ['supplier-1'],
        items: const [
          OrderItemModel(
            supplierId: 'supplier-1',
            supplierName: 'مؤسسة الأمل',
            productId: 'product-1',
            productName: 'شاحن سريع',
            unitPrice: 4500,
            quantity: 1,
          ),
        ],
      );

      final OrderModel created = await dataSource.createOrder(request);

      await dataSource.updateAggregateStatusSnapshot(
        orderId: created.id,
        aggregateStatus: 'in_fulfillment',
      );

      final List<OrderModel> orders = await dataSource.getOrders();

      expect(orders.single.items.single.supplierId, 'supplier-1');

      expect(orders.single.items.single.supplierName, 'مؤسسة الأمل');

      expect(orders.single.status, 'pending');
      expect(orders.single.aggregateStatus, 'in_fulfillment');

      expect(orders.single.items.single.supplierId, 'supplier-1');

      expect(orders.single.items.single.supplierName, 'مؤسسة الأمل');
    });

    test(
      'ignores aggregate snapshot for an order that does not exist',
      () async {
        await dataSource.updateAggregateStatusSnapshot(
          orderId: 'missing-order',
          aggregateStatus: 'completed',
        );

        final List<OrderModel> orders = await dataSource.getOrders();

        expect(orders, isEmpty);
      },
    );
  });
}
