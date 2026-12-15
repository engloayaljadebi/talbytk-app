import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/datasources/orders_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';

void main() {
  late AppDatabase db;
  late OrdersLocalDataSource localDataSource;
  late AccountSessionFence sessionFence;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessionFence = AccountSessionFence(
      () => const AuthSessionEntity(
        user: AuthUserEntity(id: 'user-1', username: 'buyer1', displayName: 'Buyer', status: 'active', lastLoginAt: null, contacts: []),
      ),
    );
    localDataSource = OrdersLocalDataSource(
      db,
      sessionFence: sessionFence,
    );
  });

  tearDown(() async {
    await db.close();
  });

  CreateOrderRequest buildRequest({String idempotencyKey = ''}) {
    return CreateOrderRequest(
      buyerBusinessId: 'buyer-biz-1',
      supplierIds: const ['sup-1'],
      notes: 'Online only test',
      idempotencyKey: idempotencyKey,
      items: [
        OrderItemEntity(
          productId: 'prod-1',
          productName: 'Product 1',
          unitPrice: 100,
          quantity: 2,
          supplierId: 'sup-1',
          supplierName: 'Supplier 1',
        ),
      ],
    );
  }

  test('throws StateError when remoteDataSource is null without creating local order or outbox', () async {
    final repo = OrdersRepositoryImpl(
      localDataSource,
      remoteDataSource: null,
      sessionFence: sessionFence,
    );

    await expectLater(
      repo.createOrder(buildRequest()),
      throwsA(isA<StateError>()),
    );

    expect(await localDataSource.getOrders(), isEmpty);
    expect(await localDataSource.getPendingCreateOrders(), isEmpty);
  });

  test('rethrows network failure without creating local order or outbox', () async {
    final remote = _FakeRemoteDataSource(
      onCreate: (_) async {
        throw DioException(
          requestOptions: RequestOptions(path: '/api/v1/orders'),
          type: DioExceptionType.connectionError,
          message: 'No internet',
        );
      },
    );

    final repo = OrdersRepositoryImpl(
      localDataSource,
      remoteDataSource: remote,
      sessionFence: sessionFence,
    );

    await expectLater(
      repo.createOrder(buildRequest()),
      throwsA(isA<DioException>()),
    );

    expect(await localDataSource.getOrders(), isEmpty);
    expect(await localDataSource.getPendingCreateOrders(), isEmpty);
  });

  test('preserves idempotencyKey on manual retry and persists confirmed server order', () async {
    final seenKeys = <String>[];
    var attempt = 0;

    final remote = _FakeRemoteDataSource(
      onCreate: (model) async {
        seenKeys.add(model.idempotencyKey);
        attempt++;
        if (attempt == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: '/api/v1/orders'),
            type: DioExceptionType.receiveTimeout,
          );
        }
        return OrderModel(
          id: 'srv-order-1',
          orderNumber: 'TK-000000000999',
          buyerBusinessId: model.buyerBusinessId,
          buyerBusinessName: 'مؤسسة الأمل التجارية',
          recipients: const [OrderSupplierModel(id: 'sup-1', name: 'Supplier 1')],
          status: 'pending',
          aggregateStatus: 'pending_responses',
          items: model.items,
          createdAt: DateTime.utc(2026, 12, 15),
          notes: model.notes,
        );
      },
    );

    final repo = OrdersRepositoryImpl(
      localDataSource,
      remoteDataSource: remote,
      sessionFence: sessionFence,
    );

    await expectLater(
      repo.createOrder(buildRequest(idempotencyKey: 'fixed-key-123')),
      throwsA(isA<DioException>()),
    );

    final confirmed = await repo.createOrder(
      buildRequest(idempotencyKey: 'fixed-key-123'),
    );

    expect(seenKeys, const ['fixed-key-123', 'fixed-key-123']);
    expect(confirmed.id, 'srv-order-1');
    expect(confirmed.orderNumber, 'TK-000000000999');
    expect(confirmed.buyerBusinessName, 'مؤسسة الأمل التجارية');

    final localOrders = await localDataSource.getOrders();
    expect(localOrders, hasLength(1));
    expect(localOrders.first.orderNumber, 'TK-000000000999');
    expect(await localDataSource.getPendingCreateOrders(), isEmpty);
  });
}

class _FakeRemoteDataSource implements OrdersDataSource {
  _FakeRemoteDataSource({required this.onCreate});

  final Future<OrderModel> Function(CreateOrderModel) onCreate;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) => onCreate(request);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
