import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/datasources/orders_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/data/sync/orders_sync_coordinator.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import '../../../../support/legacy_order_test_fence.dart';

void main() {
  test(
    'persists local order and Outbox before first remote attempt then reconciles success',
    () async {
      final AppDatabase database = AppDatabase.forTesting(
        NativeDatabase.memory(),
      );

      addTearDown(database.close);

      final fence = createLegacyOrderTestFence();
      final OrdersLocalDataSource localDataSource = OrdersLocalDataSource(
        database,
        sessionFence: fence,
      );

      late final _InspectingRemoteOrdersDataSource remoteDataSource;

      remoteDataSource = _InspectingRemoteOrdersDataSource(
        createdOrder: OrderModel(
          id: 'server-order-1',
          status: 'pending',
          createdAt: DateTime.utc(2026, 8, 28),
          notes: 'Local-first order',
          items: const [
            OrderItemModel(
              productId: 'product-1',
              productName: 'Server product',
              unitPrice: 125.50,
              quantity: 2,
              supplierId: 'supplier-1',
              supplierName: 'Server supplier',
            ),
          ],
        ),
        beforeCreate: (CreateOrderModel request) async {
          // The local order and idempotent Outbox must commit before HTTP.
          final List<OrderModel> localOrders = await localDataSource
              .getOrders();

          final operations = await database
              .select(database.syncOperations)
              .get();

          expect(localOrders, hasLength(1));
          expect(operations, hasLength(1));
          expect(request.idempotencyKey, isNotEmpty);
        },
      );

      final OrdersRepositoryImpl repository = OrdersRepositoryImpl(
        localDataSource,
        sessionFence: fence,
        remoteDataSource: remoteDataSource,
      );

      final queued = await repository.createOrder(
        CreateOrderRequest(
          supplierIds: const ['supplier-1'],
          notes: 'Local-first order',
          items: const [
            OrderItemEntity(
              productId: 'product-1',
              productName: 'Observed product',
              unitPrice: 100,
              quantity: 2,
              supplierId: 'supplier-1',
              supplierName: 'Observed supplier',
            ),
          ],
        ),
      );
      final coordinator = OrdersSyncCoordinator(
        sessionFence: fence,
        database: database,
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
      );
      final synchronized = await coordinator.syncPendingOrders();

      expect(queued.id, startsWith('local-order-'));
      expect(synchronized[queued.id]?.id, 'server-order-1');

      final List<OrderModel> persistedOrders = await localDataSource
          .getOrders();

      final remainingOperations = await database
          .select(database.syncOperations)
          .get();

      final persistedItemRows = await database
          .select(database.orderItemRecords)
          .get();
      expect(persistedOrders, hasLength(1));
      expect(persistedOrders.single.id, 'server-order-1');
      expect(persistedOrders.single.items.single.productName, 'Server product');
      expect(persistedOrders.single.items.single.unitPrice, 125.50);
      expect(persistedItemRows, hasLength(1));
      expect(persistedItemRows.single.orderId, 'server-order-1');
      expect(remainingOperations, isEmpty);
    },
  );
}

final class _InspectingRemoteOrdersDataSource implements OrdersDataSource {
  _InspectingRemoteOrdersDataSource({
    required this.createdOrder,
    required this.beforeCreate,
  });

  final OrderModel createdOrder;
  final Future<void> Function(CreateOrderModel request) beforeCreate;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    await beforeCreate(request);

    return createdOrder;
  }

  @override
  Future<List<OrderModel>> getOrders() {
    throw UnsupportedError('Not used by this test.');
  }
}
