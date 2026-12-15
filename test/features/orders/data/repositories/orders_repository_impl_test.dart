import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/datasources/orders_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import '../../../../support/legacy_order_test_fence.dart';

void main() {
  group('OrdersRepositoryImpl', () {
    test('creates remotely and persists the server order locally', () async {
      final AppDatabase database = AppDatabase.forTesting(
        NativeDatabase.memory(),
      );

      addTearDown(database.close);

      final localDataSource = OrdersLocalDataSource(
        database,
        sessionFence: createLegacyOrderTestFence(),
      );

      final serverCreatedAt = DateTime.utc(2026, 8, 24, 12);

      final remoteDataSource = _FakeRemoteOrdersDataSource(
        createdOrder: OrderModel(
          id: 'server-order-1',
          orderNumber: 'TK-000000000125',
          status: 'pending',
          createdAt: serverCreatedAt,
          notes: 'Remote order',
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
        ),
      );

      final repository = OrdersRepositoryImpl(
        localDataSource,
        sessionFence: createLegacyOrderTestFence(),
        remoteDataSource: remoteDataSource,
      );

      final request = CreateOrderRequest(
        supplierIds: const ['supplier-1'],
        notes: 'Remote order',
        items: const [
          OrderItemEntity(
            productId: 'product-1',
            productName: 'Product 1',
            unitPrice: 100,
            quantity: 2,
            supplierId: 'supplier-1',
            supplierName: 'Supplier 1',
          ),
          OrderItemEntity(
            productId: 'product-2',
            productName: 'Product 2',
            unitPrice: 200,
            quantity: 1,
            supplierId: 'supplier-2',
            supplierName: 'Supplier 2',
          ),
        ],
      );

      final OrderEntity created = await repository.createOrder(request);

      expect(remoteDataSource.createRequest, isNotNull);

      expect(created.id, 'server-order-1');
      expect(created.orderNumber, 'TK-000000000125');
      expect(created.status, OrderStatus.pending);
      expect(created.items, hasLength(2));

      final List<OrderEntity> localOrders = await repository.getOrders();

      expect(localOrders, hasLength(1));
      expect(localOrders.single.id, 'server-order-1');
      expect(localOrders.single.orderNumber, 'TK-000000000125');
      expect(localOrders.single.createdAt, serverCreatedAt);

      expect(
        localOrders.single.items.map((item) => item.supplierId).toSet(),
        <String>{'supplier-1', 'supplier-2'},
      );

      final syncOperations = await database
          .select(database.syncOperations)
          .get();

      // ط·آ·ط¢آ·ط·آ¢ط¢آ§ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬أ¢â‚¬ع†ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬ط¢آ ط·آ·ط¢آ·ط·آ¢ط¢آ¬ط·آ·ط¢آ·ط·آ¢ط¢آ§ط·آ·ط¢آ·ط·آ¢ط¢آ­ ط·آ·ط¢آ·ط·آ¢ط¢آ§ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬أ¢â‚¬ع†ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬ط¢آ¦ط·آ·ط¢آ·ط·آ¢ط¢آ¨ط·آ·ط¢آ·ط·آ¢ط¢آ§ط·آ·ط¢آ·ط·آ¢ط¢آ´ط·آ·ط¢آ·ط·آ¢ط¢آ± ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬ط¢آ¦ط·آ·ط¢آ·ط·آ¢ط¢آ¹ ط·آ·ط¢آ·ط·آ¢ط¢آ§ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬أ¢â‚¬ع†ط·آ·ط¢آ·ط·آ¢ط¢آ³ط·آ·ط¢آ¸ط·آ¸ط¢آ¹ط·آ·ط¢آ·ط·آ¢ط¢آ±ط·آ·ط¢آ¸ط·آ¸ط¢آ¾ط·آ·ط¢آ·ط·آ¢ط¢آ± ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬أ¢â‚¬ع†ط·آ·ط¢آ·ط·آ¢ط¢آ§ ط·آ·ط¢آ¸ط·آ¸ط¢آ¹ط·آ·ط¢آ·ط·آ¢ط¢آ¬ط·آ·ط¢آ·ط·آ¢ط¢آ¨ ط·آ·ط¢آ·ط·آ¢ط¢آ£ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬ط¢آ  ط·آ·ط¢آ¸ط·آ¸ط¢آ¹ط·آ·ط¢آ·ط·آ¹ط¢آ¾ط·آ·ط¢آ·ط·آ¢ط¢آ±ط·آ·ط¢آ¸ط·آ¦أ¢â‚¬â„¢ ط·آ·ط¢آ·ط·آ¢ط¢آ¹ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬ط¢آ¦ط·آ·ط¢آ¸ط£آ¢أ¢â€ڑآ¬أ¢â‚¬ع†ط·آ·ط¢آ¸ط·آ¸ط¢آ¹ط·آ·ط¢آ·ط·آ¢ط¢آ© Outbox.
      expect(syncOperations, isEmpty);
    });

    test(
      'legacy reconciliation returns the stored official reference',
      () async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());

        addTearDown(database.close);

        final local = OrdersLocalDataSource(
          database,
          sessionFence: createLegacyOrderTestFence(),
        );

        const number = 'TK-000000000125';

        const items = [
          OrderItemModel(
            productId: 'product-1',
            productName: 'Product 1',
            unitPrice: 100,
            quantity: 2,
            supplierId: 'supplier-1',
            supplierName: 'Supplier 1',
          ),
        ];

        final serverOrder = OrderModel(
          id: 'server-reconciliation-1',
          orderNumber: number,
          status: 'pending',
          createdAt: DateTime.utc(2026, 12, 15),
          items: items,
        );

        await local.saveOrder(serverOrder);

        final pending = await local.createOrder(
          CreateOrderModel(supplierIds: const ['supplier-1'], items: items),
        );

        expect(pending.orderNumber, isNull);

        final operation = await database
            .select(database.syncOperations)
            .getSingle();

        final legacyResponse = OrderModel(
          id: serverOrder.id,
          status: 'pending',
          createdAt: serverOrder.createdAt,
          items: items,
          notes: 'Legacy response',
        );

        final reconciled = await local.completeCreateSync(
          localOrderId: pending.id,
          operationId: operation.id,
          remoteOrder: legacyResponse,
        );

        expect(reconciled.id, serverOrder.id);
        expect(reconciled.orderNumber, number);
        expect(reconciled.notes, 'Legacy response');

        final stored = await local.getOrders();

        expect(stored, hasLength(1));
        expect(stored.single.id, serverOrder.id);
        expect(stored.single.orderNumber, number);

        final remaining = await database.select(database.syncOperations).get();

        expect(remaining, isEmpty);
      },
    );

    test(
      'conflicting reference rolls back reconciliation and keeps outbox',
      () async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());

        addTearDown(database.close);

        final local = OrdersLocalDataSource(
          database,
          sessionFence: createLegacyOrderTestFence(),
        );

        const items = [
          OrderItemModel(
            productId: 'product-1',
            productName: 'Product 1',
            unitPrice: 100,
            quantity: 2,
            supplierId: 'supplier-1',
            supplierName: 'Supplier 1',
          ),
        ];

        final serverOrder = OrderModel(
          id: 'server-conflict-1',
          orderNumber: 'TK-000000000125',
          status: 'pending',
          createdAt: DateTime.utc(2026, 12, 15),
          items: items,
        );

        await local.saveOrder(serverOrder);

        final pending = await local.createOrder(
          CreateOrderModel(supplierIds: const ['supplier-1'], items: items),
        );

        final operation = await database
            .select(database.syncOperations)
            .getSingle();

        await expectLater(
          local.completeCreateSync(
            localOrderId: pending.id,
            operationId: operation.id,
            remoteOrder: serverOrder.copyWith(orderNumber: 'TK-000000000126'),
          ),
          throwsStateError,
        );

        final stored = await local.getOrders();

        expect(stored, hasLength(2));

        final original = stored.singleWhere(
          (order) => order.id == serverOrder.id,
        );

        final restoredDraft = stored.singleWhere(
          (order) => order.id == pending.id,
        );

        expect(original.orderNumber, 'TK-000000000125');
        expect(restoredDraft.orderNumber, isNull);
        expect(restoredDraft.items, hasLength(1));

        final remaining = await database
            .select(database.syncOperations)
            .getSingle();

        expect(remaining.id, operation.id);
        expect(remaining.entityId, pending.id);
        expect(remaining.payloadJson, operation.payloadJson);
      },
    );

    CreateOrderRequest buildOnlineRequest() {
      return CreateOrderRequest(
        buyerBusinessId: '88888888-8888-4888-8888-888888888888',
        idempotencyKey: '550e8400-e29b-41d4-a716-446655440000',
        supplierIds: const ['supplier-1'],
        notes: 'Online order regression',
        items: const [
          OrderItemEntity(
            productId: 'product-1',
            productName: 'Product 1',
            unitPrice: 100,
            quantity: 2,
            supplierId: 'supplier-1',
            supplierName: 'Supplier 1',
          ),
        ],
      );
    }

    Future<void> verifyRejectedSubmission(Object error) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(database.close);

      final fence = createLegacyOrderTestFence();

      final local = OrdersLocalDataSource(database, sessionFence: fence);

      final remote = _FakeRemoteOrdersDataSource(createError: error);

      final repository = OrdersRepositoryImpl(
        local,
        sessionFence: fence,
        remoteDataSource: remote,
      );

      final request = buildOnlineRequest();

      await expectLater(repository.createOrder(request), throwsA(same(error)));

      expect(remote.createRequest, isNotNull);

      expect(remote.createRequest!.buyerBusinessId, request.buyerBusinessId);

      expect(remote.createRequest!.idempotencyKey, request.idempotencyKey);

      expect(remote.createRequest!.supplierIds, request.supplierIds);

      expect(await local.getOrders(), isEmpty);

      expect(await database.select(database.orderRecords).get(), isEmpty);

      expect(await database.select(database.orderItemRecords).get(), isEmpty);

      expect(
        await database.select(database.orderRecipientRecords).get(),
        isEmpty,
      );

      expect(await database.select(database.syncOperations).get(), isEmpty);
    }

    test(
      'offline submission does not create a local order or Outbox',
      () async {
        final error = DioException(
          requestOptions: RequestOptions(path: '/orders'),
          type: DioExceptionType.connectionError,
          message: 'Network unavailable',
        );

        await verifyRejectedSubmission(error);
      },
    );

    for (final statusCode in <int>[503, 429, 401, 409, 422]) {
      test(
        'HTTP $statusCode preserves failure without automatic queueing',
        () async {
          final options = RequestOptions(path: '/orders');

          final response = Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            headers: Headers.fromMap(
              statusCode == 429 || statusCode == 503
                  ? <String, List<String>>{
                      'retry-after': ['120'],
                    }
                  : <String, List<String>>{},
            ),
          );

          final error = DioException(
            requestOptions: options,
            response: response,
            type: DioExceptionType.badResponse,
          );

          await verifyRejectedSubmission(error);

          expect(error.response?.statusCode, statusCode);

          if (statusCode == 429 || statusCode == 503) {
            expect(error.response?.headers.value('retry-after'), '120');
          }
        },
      );
    }

    test(
      'programming failures propagate without creating an offline order',
      () async {
        final error = StateError('Remote create failed');

        await verifyRejectedSubmission(error);
      },
    );

    test(
      'missing remote source cannot create a successful commercial order',
      () async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());

        addTearDown(database.close);

        final fence = createLegacyOrderTestFence();

        final local = OrdersLocalDataSource(database, sessionFence: fence);

        final repository = OrdersRepositoryImpl(local, sessionFence: fence);

        await expectLater(
          repository.createOrder(buildOnlineRequest()),
          throwsStateError,
        );

        expect(await local.getOrders(), isEmpty);

        expect(await database.select(database.orderRecords).get(), isEmpty);

        expect(await database.select(database.orderItemRecords).get(), isEmpty);

        expect(
          await database.select(database.orderRecipientRecords).get(),
          isEmpty,
        );

        expect(await database.select(database.syncOperations).get(), isEmpty);
      },
    );
  });
}

class _FakeRemoteOrdersDataSource implements OrdersDataSource {
  _FakeRemoteOrdersDataSource({this.createdOrder, this.createError});

  final OrderModel? createdOrder;
  final Object? createError;

  CreateOrderModel? createRequest;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    createRequest = request;

    final Object? error = createError;

    if (error != null) {
      throw error;
    }

    final OrderModel? order = createdOrder;

    if (order == null) {
      throw StateError('Fake remote order was not configured.');
    }

    return order;
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final OrderModel? order = createdOrder;

    return order == null ? const <OrderModel>[] : <OrderModel>[order];
  }
}
