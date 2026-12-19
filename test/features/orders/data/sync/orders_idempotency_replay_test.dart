import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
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
    'lost response replays the same idempotency key without duplicating order',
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

      final _LostResponseThenReplayOrdersDataSource remoteDataSource =
          _LostResponseThenReplayOrdersDataSource();

      final OrdersRepositoryImpl repository = OrdersRepositoryImpl(
        localDataSource,
        sessionFence: fence,
        remoteDataSource: remoteDataSource,
      );

      final CreateOrderRequest request = CreateOrderRequest(
        supplierIds: const ['supplier-1'],
        buyerBusinessId: '88888888-8888-4888-8888-888888888888',
        notes: 'Lost response order',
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

      final queuedOrder = await repository.createOrder(
        CreateOrderRequest(
          buyerBusinessId: request.buyerBusinessId,
          supplierIds: request.supplierIds,
          notes: request.notes,
          idempotencyKey: 'manual-retry-key-1',
          items: request.items,
        ),
      );
      final coordinator = OrdersSyncCoordinator(
        sessionFence: fence,
        database: database,
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
      );

      await coordinator.syncPendingOrders();
      expect(remoteDataSource.createRequests, hasLength(1));
      expect(remoteDataSource.serverCreateCount, 1);
      final operation = await database
          .select(database.syncOperations)
          .getSingle();
      final payload = jsonDecode(operation.payloadJson) as Map<String, dynamic>;
      expect(payload['idempotencyKey'], 'manual-retry-key-1');

      await (database.update(
        database.syncOperations,
      )..where((table) => table.id.equals(operation.id))).write(
        SyncOperationsCompanion(
          nextAttemptAt: Value(
            DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
          ),
        ),
      );
      final result = await coordinator.syncPendingOrders();

      expect(result[queuedOrder.id]?.id, 'server-order-1');
      expect(remoteDataSource.serverCreateCount, 1);
      expect(remoteDataSource.createRequests, hasLength(2));
      expect(
        remoteDataSource.createRequests
            .map((request) => request.idempotencyKey)
            .toSet(),
        {'manual-retry-key-1'},
      );
      expect(await database.select(database.syncOperations).get(), isEmpty);
    },
  );
}

class _LostResponseThenReplayOrdersDataSource implements OrdersDataSource {
  final List<CreateOrderModel> createRequests = <CreateOrderModel>[];

  final Map<String, OrderModel> _serverOrdersByIdempotencyKey =
      <String, OrderModel>{};

  int serverCreateCount = 0;

  bool _dropFirstResponse = true;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    createRequests.add(request);

    final String idempotencyKey = request.idempotencyKey.trim();

    if (idempotencyKey.isEmpty) {
      throw StateError('Fake server requires an idempotency key.');
    }

    final OrderModel? existingOrder =
        _serverOrdersByIdempotencyKey[idempotencyKey];

    if (existingOrder != null) {
      return existingOrder;
    }

    serverCreateCount++;

    final OrderModel serverOrder = OrderModel(
      id: 'server-order-$serverCreateCount',
      orderNumber: 'TK-000000000125',
      status: 'pending',
      notes: request.notes,
      createdAt: DateTime.utc(2026, 8, 26, 6),
      items: request.items,
    );

    _serverOrdersByIdempotencyKey[idempotencyKey] = serverOrder;

    if (_dropFirstResponse) {
      _dropFirstResponse = false;

      throw DioException(
        requestOptions: RequestOptions(path: '/orders'),
        type: DioExceptionType.connectionError,
        message: 'response lost after server commit',
      );
    }

    return serverOrder;
  }

  @override
  Future<List<OrderModel>> getOrders() {
    throw UnsupportedError('Not used by this test.');
  }
}
