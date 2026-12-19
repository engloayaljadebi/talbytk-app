import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/datasources/orders_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/data/sync/orders_sync_coordinator.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import 'package:talbytk/features/orders/domain/usecases/orders_usecase.dart';
import 'package:talbytk/features/orders/presentation/controllers/orders_controller.dart';
import '../../../../support/legacy_order_test_fence.dart';

void main() {
  late AppDatabase database;
  late OrdersLocalDataSource local;
  late _IdempotentRemote remote;
  late OrdersSyncCoordinator coordinator;
  late OrdersController controller;
  final fence = createLegacyOrderTestFence();

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    local = OrdersLocalDataSource(database, sessionFence: fence);
    remote = _IdempotentRemote();
    coordinator = _buildCoordinator(fence, database, local, remote);
    controller = OrdersController(
      OrdersUseCase(OrdersRepositoryImpl(local, sessionFence: fence)),
      syncCoordinator: coordinator,
      autoLoad: false,
    );
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test(
    'first submission persists locally before sending and reconciles IDs',
    () async {
      remote.beforeCreate = () async {
        expect(await local.getOrders(), hasLength(1));
        expect(
          await database.select(database.syncOperations).get(),
          hasLength(1),
        );
      };

      final created = await controller.createOrder(_request());

      expect(created?.id, 'server-order-1');
      expect(remote.createCalls, 1);
      expect(remote.requests.single.idempotencyKey, 'stable-attempt-key');
      expect(await database.select(database.syncOperations).get(), isEmpty);
      expect((await local.getOrders()).single.id, 'server-order-1');
    },
  );

  test(
    'offline order survives coordinator restart and retries with same key',
    () async {
      remote.mode = _RemoteMode.offline;
      final queued = await controller.createOrder(_request());

      expect(queued?.id, startsWith('local-order-'));
      final operation =
          (await database.select(database.syncOperations).get()).single;
      final payload = jsonDecode(operation.payloadJson) as Map<String, dynamic>;
      expect(payload['idempotencyKey'], 'stable-attempt-key');

      controller.dispose();
      coordinator = _buildCoordinator(fence, database, local, remote);
      controller = OrdersController(
        OrdersUseCase(OrdersRepositoryImpl(local, sessionFence: fence)),
        syncCoordinator: coordinator,
        autoLoad: false,
      );
      remote.mode = _RemoteMode.online;
      await _makeDue(database, operation.id);

      final result = await coordinator.syncPendingOrders();

      expect(result[operation.entityId]?.id, 'server-order-1');
      expect(remote.requests.map((request) => request.idempotencyKey).toSet(), {
        'stable-attempt-key',
      });
      expect(remote.serverCreateCount, 1);
      expect(await database.select(database.syncOperations).get(), isEmpty);
      expect((await local.getOrders()).single.id, 'server-order-1');
    },
  );

  test(
    'timeout after server commit retries idempotently without duplicate',
    () async {
      remote.mode = _RemoteMode.commitThenTimeout;
      final queued = await controller.createOrder(_request());
      expect(queued?.id, startsWith('local-order-'));
      expect(remote.serverCreateCount, 1);

      final operation =
          (await database.select(database.syncOperations).get()).single;
      remote.mode = _RemoteMode.online;
      await _makeDue(database, operation.id);

      final synced = await coordinator.syncPendingOrders();

      expect(synced[operation.entityId]?.id, 'server-order-1');
      expect(remote.serverCreateCount, 1);
      expect(remote.requests.map((request) => request.idempotencyKey).toSet(), {
        'stable-attempt-key',
      });
    },
  );

  test(
    'response parsing failure leaves the same durable operation retryable',
    () async {
      remote.mode = _RemoteMode.parseAfterCommit;
      final queued = await controller.createOrder(_request());
      expect(queued?.id, startsWith('local-order-'));
      expect(remote.serverCreateCount, 1);

      final operation =
          (await database.select(database.syncOperations).get()).single;
      remote.mode = _RemoteMode.online;
      await _makeDue(database, operation.id);
      final synced = await coordinator.syncPendingOrders();

      expect(synced[operation.entityId]?.id, 'server-order-1');
      expect(remote.serverCreateCount, 1);
    },
  );

  test(
    'authentication failure keeps the queued order and retries same key',
    () async {
      remote.mode = _RemoteMode.unauthorized;
      final queued = await controller.createOrder(_request());
      expect(queued?.id, startsWith('local-order-'));

      final operation =
          (await database.select(database.syncOperations).get()).single;
      expect(operation.status, SyncOperationStatuses.retrying);
      remote.mode = _RemoteMode.online;
      await _makeDue(database, operation.id);

      final synced = await coordinator.syncPendingOrders();

      expect(synced[operation.entityId]?.id, 'server-order-1');
      expect(remote.requests.map((request) => request.idempotencyKey).toSet(), {
        'stable-attempt-key',
      });
      expect(remote.serverCreateCount, 1);
    },
  );

  test('concurrent coordinators reconcile one server order', () async {
    final queued = await OrdersUseCase(
      OrdersRepositoryImpl(local, sessionFence: fence),
    ).createOrder(_request());
    final first = _buildCoordinator(fence, database, local, remote);
    final second = _buildCoordinator(fence, database, local, remote);

    await Future.wait([first.syncPendingOrders(), second.syncPendingOrders()]);

    expect(remote.serverCreateCount, 1);
    expect((await local.getOrders()).map((order) => order.id), [
      'server-order-1',
    ]);
    expect(await database.select(database.syncOperations).get(), isEmpty);
    expect(queued.id, startsWith('local-order-'));
  });

  test(
    'server snapshot cannot replace an order while it is still queued',
    () async {
      final queued = await OrdersUseCase(
        OrdersRepositoryImpl(local, sessionFence: fence),
      ).createOrder(_request());

      await local.replaceServerSnapshotPreservingPendingCreates(const []);

      expect((await local.getOrders()).single.id, queued.id);
      expect(
        await local.getCreateSyncStatus(queued.id),
        SyncOperationStatuses.pending,
      );
    },
  );

  test(
    'an older server snapshot cannot erase or overwrite a newer local sync',
    () async {
      final locallySynced = OrderModel(
        id: 'server-order-newer',
        status: 'confirmed',
        items: const [
          OrderItemModel(
            productId: 'product-1',
            productName: 'Latest product name',
            unitPrice: 42,
            quantity: 3,
            supplierId: 'supplier-1',
            supplierName: 'Supplier 1',
          ),
        ],
        createdAt: DateTime.utc(2026, 8, 28),
        notes: 'New local response',
      );
      await local.saveOrder(locallySynced);
      final snapshotStartedAt = DateTime.utc(2020);

      await local.replaceServerSnapshotPreservingPendingCreates(
        const [],
        snapshotStartedAt: snapshotStartedAt,
      );
      await local.replaceServerSnapshotPreservingPendingCreates([
        locallySynced.copyWith(
          status: 'pending',
          notes: 'Older server snapshot',
        ),
      ], snapshotStartedAt: snapshotStartedAt);

      final retained = (await local.getOrders()).single;
      expect(retained.id, locallySynced.id);
      expect(retained.status, 'confirmed');
      expect(retained.notes, 'New local response');
      expect(retained.items.single.productName, 'Latest product name');
    },
  );
}

OrdersSyncCoordinator _buildCoordinator(
  AccountSessionFence fence,
  AppDatabase database,
  OrdersLocalDataSource local,
  OrdersDataSource remote,
) => OrdersSyncCoordinator(
  sessionFence: fence,
  database: database,
  localDataSource: local,
  remoteDataSource: remote,
);

Future<void> _makeDue(AppDatabase database, String operationId) async {
  await (database.update(
    database.syncOperations,
  )..where((table) => table.id.equals(operationId))).write(
    SyncOperationsCompanion(
      nextAttemptAt: Value(
        DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
      ),
    ),
  );
}

CreateOrderRequest _request() => CreateOrderRequest(
  buyerBusinessId: 'buyer-business-1',
  supplierIds: const ['supplier-1'],
  notes: 'Keep this note',
  idempotencyKey: 'stable-attempt-key',
  items: const [
    OrderItemEntity(
      productId: 'product-1',
      productName: 'Product 1',
      unitPrice: 42,
      quantity: 3,
      supplierId: 'supplier-1',
      supplierName: 'Supplier 1',
    ),
  ],
);

enum _RemoteMode {
  online,
  offline,
  commitThenTimeout,
  parseAfterCommit,
  unauthorized,
}

final class _IdempotentRemote implements OrdersDataSource {
  final requests = <CreateOrderModel>[];
  final _ordersByKey = <String, OrderModel>{};
  Future<void> Function()? beforeCreate;
  _RemoteMode mode = _RemoteMode.online;
  int serverCreateCount = 0;

  int get createCalls => requests.length;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    requests.add(request);
    await beforeCreate?.call();

    final existing = _ordersByKey[request.idempotencyKey];
    if (existing != null) return existing;
    if (mode == _RemoteMode.offline) {
      throw DioException(
        requestOptions: RequestOptions(path: '/orders'),
        type: DioExceptionType.connectionError,
      );
    }
    if (mode == _RemoteMode.unauthorized) {
      throw DioException(
        requestOptions: RequestOptions(path: '/orders'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/orders'),
          statusCode: 401,
        ),
        type: DioExceptionType.badResponse,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 5));
    final concurrentExisting = _ordersByKey[request.idempotencyKey];
    if (concurrentExisting != null) return concurrentExisting;

    serverCreateCount++;
    final order = OrderModel(
      id: 'server-order-$serverCreateCount',
      orderNumber: 'TK-000000000001',
      status: 'pending',
      items: request.items,
      createdAt: DateTime.utc(2026, 8, 28),
      notes: request.notes,
    );
    _ordersByKey[request.idempotencyKey] = order;

    if (mode == _RemoteMode.commitThenTimeout) {
      mode = _RemoteMode.online;
      throw DioException(
        requestOptions: RequestOptions(path: '/orders'),
        type: DioExceptionType.receiveTimeout,
      );
    }
    if (mode == _RemoteMode.parseAfterCommit) {
      mode = _RemoteMode.online;
      throw const FormatException('Invalid order response payload.');
    }
    return order;
  }

  @override
  Future<List<OrderModel>> getOrders() async => const [];
}
