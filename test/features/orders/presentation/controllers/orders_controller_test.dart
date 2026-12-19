import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import 'package:talbytk/features/orders/domain/repositories/orders_repository.dart';
import 'package:talbytk/features/orders/domain/usecases/orders_usecase.dart';
import 'package:talbytk/features/orders/presentation/controllers/orders_controller.dart';
import '../../../../support/legacy_order_test_fence.dart';

void main() {
  late AppDatabase database;
  late OrdersLocalDataSource dataSource;
  late OrdersController controller;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    dataSource = OrdersLocalDataSource(
      database,
      sessionFence: createLegacyOrderTestFence(),
    );

    controller = OrdersController(
      OrdersUseCase(
        OrdersRepositoryImpl(
          dataSource,
          remoteDataSource: dataSource,
          sessionFence: createLegacyOrderTestFence(),
        ),
      ),
      autoLoad: false,
    );
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test('creates an order and adds it to state', () async {
    final CreateOrderRequest request = CreateOrderRequest(
      supplierIds: const ['supplier-1'],
      items: const [
        OrderItemEntity(
          productId: 'product-1',
          productName: 'شاحن سريع',
          unitPrice: 4500,
          quantity: 2,
          supplierId: 'supplier-1',
          supplierName: 'Supplier 1',
        ),
      ],
    );

    final OrderEntity? created = await controller.createOrder(request);

    expect(created, isNotNull);
    expect(controller.state.isSubmitting, isFalse);

    expect(controller.state.orders.single.id, created!.id);

    expect(controller.state.lastCreatedOrder?.id, created.id);

    expect(created.items.single.supplierId, 'supplier-1');

    expect(created.items.single.supplierName, 'Supplier 1');
  });

  test('loads orders created through the same data source', () async {
    final CreateOrderRequest request = CreateOrderRequest(
      supplierIds: const ['supplier-1'],
      items: const [
        OrderItemEntity(
          productId: 'product-1',
          productName: 'شاحن سريع',
          unitPrice: 4500,
          quantity: 1,
          supplierId: 'supplier-1',
          supplierName: 'Supplier 1',
        ),
      ],
    );

    await controller.createOrder(request);
    await controller.loadOrders();

    expect(controller.state.orders, hasLength(1));

    expect(controller.state.errorMessage, isNull);

    expect(
      controller.state.orders.single.items.single.supplierId,
      'supplier-1',
    );

    expect(
      controller.state.orders.single.items.single.supplierName,
      'Supplier 1',
    );
  });

  test(
    'an older pending read cannot overwrite a completed submission',
    () async {
      final repository = _DelayedOrdersRepository();
      final staleReadController = OrdersController(
        OrdersUseCase(repository),
        autoLoad: false,
      );
      addTearDown(staleReadController.dispose);

      final loading = staleReadController.loadOrders();
      await Future<void>.delayed(Duration.zero);
      final created = await staleReadController.createOrder(
        CreateOrderRequest(
          supplierIds: const ['supplier-1'],
          items: const [
            OrderItemEntity(
              productId: 'product-1',
              productName: 'Product 1',
              unitPrice: 10,
              quantity: 1,
              supplierId: 'supplier-1',
              supplierName: 'Supplier 1',
            ),
          ],
        ),
      );

      repository.pendingRead.complete(const <OrderEntity>[]);
      await loading;

      expect(created, isNotNull);
      expect(staleReadController.state.orders.single.id, created!.id);
    },
  );
}

final class _DelayedOrdersRepository implements OrdersRepository {
  final pendingRead = Completer<List<OrderEntity>>();

  @override
  Future<List<OrderEntity>> getOrders() => pendingRead.future;

  @override
  Future<OrderEntity> createOrder(CreateOrderRequest request) async =>
      OrderEntity(
        id: 'local-order-submitted',
        status: OrderStatus.pending,
        items: request.items,
        createdAt: DateTime.utc(2026, 8, 28),
        notes: request.notes,
      );
}
