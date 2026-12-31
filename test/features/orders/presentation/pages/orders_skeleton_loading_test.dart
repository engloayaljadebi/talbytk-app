import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_shimmer.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/controllers/business_controller.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import 'package:talbytk/features/orders/domain/repositories/orders_paginated_reader.dart';
import 'package:talbytk/features/orders/domain/repositories/orders_repository.dart';
import 'package:talbytk/features/orders/domain/usecases/orders_usecase.dart';
import 'package:talbytk/features/orders/presentation/controllers/orders_controller.dart';
import 'package:talbytk/features/orders/presentation/pages/orders_page.dart';
import 'package:talbytk/features/orders/presentation/providers/order_delivery_status_provider.dart';
import 'package:talbytk/features/orders/presentation/providers/orders_provider.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_card_surface.dart';
import 'package:talbytk/features/received_orders/domain/entities/received_order_entity.dart';
import 'package:talbytk/features/received_orders/domain/repositories/received_orders_repository.dart';
import 'package:talbytk/features/received_orders/domain/usecases/received_orders_usecase.dart';
import 'package:talbytk/features/received_orders/presentation/controllers/received_orders_controller.dart';
import 'package:talbytk/features/received_orders/presentation/pages/received_orders_page.dart';
import 'package:talbytk/features/received_orders/presentation/providers/received_orders_provider.dart';

void main() {
  testWidgets(
    'sent orders show initial skeleton, then content with matching card geometry',
    (tester) async {
      _setViewport(tester);
      final repository = _FakeOrdersRepository();
      final response = Completer<OrdersPageSlice<OrderEntity>>();
      repository.enqueue((_) => response.future);
      final controller = OrdersController(
        OrdersUseCase(repository),
        autoLoad: false,
      );
      final loading = controller.loadOrders();

      await tester.pumpWidget(_sentPage(controller));
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsOneWidget);
      expect(
        find.byKey(const ValueKey('sent-order-cards-skeleton')),
        findsOneWidget,
      );
      final skeletonHeight = tester
          .getSize(find.byType(OrderCardSurface).first)
          .height;
      final skeletonTop = tester
          .getTopLeft(find.byType(OrderCardSurface).first)
          .dy;
      response.complete(_orderSlice([_sentOrder()]));
      await loading;
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsNothing);
      expect(find.text('TK-123456789012'), findsOneWidget);
      expect(find.text('9/10/2026 - 10:30'), findsOneWidget);
      final loadedHeight = tester
          .getSize(find.byType(OrderCardSurface).first)
          .height;
      final loadedTop = tester
          .getTopLeft(find.byType(OrderCardSurface).first)
          .dy;
      expect(skeletonHeight, closeTo(loadedHeight, 8));
      expect(skeletonTop, closeTo(loadedTop, 4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('sent empty and API failure states do not show skeletons', (
    tester,
  ) async {
    final emptyRepository = _FakeOrdersRepository()
      ..enqueue((_) async => _orderSlice(const []));
    final emptyController = OrdersController(
      OrdersUseCase(emptyRepository),
      autoLoad: false,
    );
    await emptyController.loadOrders();

    await tester.pumpWidget(_sentPage(emptyController));
    await tester.pump();
    expect(find.text('لا توجد طلبيات بعد'), findsOneWidget);
    expect(find.byType(SkeletonShimmer), findsNothing);

    final failingRepository = _FakeOrdersRepository()
      ..enqueue(
        (_) =>
            Future<OrdersPageSlice<OrderEntity>>.error(StateError('offline')),
      );
    final failingController = OrdersController(
      OrdersUseCase(failingRepository),
      autoLoad: false,
    );
    await failingController.loadOrders();

    await tester.pumpWidget(_sentPage(failingController));
    await tester.pump();
    expect(find.text('تعذر تحميل الطلبيات'), findsOneWidget);
    expect(find.text('لا توجد طلبيات بعد'), findsNothing);
    expect(find.byType(SkeletonShimmer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sent refresh keeps loaded orders and never replaces them', (
    tester,
  ) async {
    final repository = _FakeOrdersRepository()
      ..enqueue((_) async => _orderSlice([_sentOrder()]));
    final controller = OrdersController(
      OrdersUseCase(repository),
      autoLoad: false,
    );
    await controller.loadOrders();
    await tester.pumpWidget(_sentPage(controller));
    await tester.pump();

    final refresh = Completer<OrdersPageSlice<OrderEntity>>();
    repository.enqueue((_) => refresh.future);
    final refreshing = controller.loadOrders();
    await tester.pump();

    expect(find.text('TK-123456789012'), findsOneWidget);
    expect(find.byType(SkeletonShimmer), findsNothing);

    refresh.completeError(StateError('offline'));
    await refreshing;
    await tester.pump();

    expect(controller.state.errorMessage, isNotNull);
    expect(find.text('TK-123456789012'), findsOneWidget);
    expect(find.byType(SkeletonShimmer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'received orders show initial skeleton, then content with matching geometry',
    (tester) async {
      _setViewport(tester);
      final repository = _FakeReceivedOrdersRepository();
      final response = Completer<List<ReceivedOrderEntity>>();
      repository.enqueue(() => response.future);
      final controller = ReceivedOrdersController(
        'business-1',
        ReceivedOrdersUseCase(repository),
        autoLoad: false,
      );
      final loading = controller.loadReceivedOrders();

      await tester.pumpWidget(_receivedPage(controller));
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsOneWidget);
      expect(
        find.byKey(const ValueKey('received-order-cards-skeleton')),
        findsOneWidget,
      );
      final skeletonHeight = tester
          .getSize(find.byType(OrderCardSurface).first)
          .height;
      final skeletonTop = tester
          .getTopLeft(find.byType(OrderCardSurface).first)
          .dy;
      response.complete([_receivedOrder()]);
      await loading;
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsNothing);
      expect(find.text('مقدم الطلب: متجر تجريبي'), findsOneWidget);
      final loadedHeight = tester
          .getSize(find.byType(OrderCardSurface).first)
          .height;
      final loadedTop = tester
          .getTopLeft(find.byType(OrderCardSurface).first)
          .dy;
      expect(skeletonHeight, closeTo(loadedHeight, 8));
      expect(skeletonTop, closeTo(loadedTop, 4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('received empty and API failure states do not show skeletons', (
    tester,
  ) async {
    final emptyRepository = _FakeReceivedOrdersRepository()
      ..enqueue(() async => const []);
    final emptyController = ReceivedOrdersController(
      'business-1',
      ReceivedOrdersUseCase(emptyRepository),
      autoLoad: false,
    );
    await emptyController.loadReceivedOrders();

    await tester.pumpWidget(_receivedPage(emptyController));
    await tester.pump();
    expect(find.text('لا توجد طلبات الآن'), findsOneWidget);
    expect(find.byType(SkeletonShimmer), findsNothing);

    final failingRepository = _FakeReceivedOrdersRepository()
      ..enqueue(
        () => Future<List<ReceivedOrderEntity>>.error(StateError('offline')),
      );
    final failingController = ReceivedOrdersController(
      'business-1',
      ReceivedOrdersUseCase(failingRepository),
      autoLoad: false,
    );
    await failingController.loadReceivedOrders();

    await tester.pumpWidget(_receivedPage(failingController));
    await tester.pump();
    expect(find.text('تعذر تحميل الطلبات'), findsOneWidget);
    expect(find.text('لا توجد طلبات الآن'), findsNothing);
    expect(find.byType(SkeletonShimmer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('received refresh keeps orders and shows the existing error', (
    tester,
  ) async {
    final repository = _FakeReceivedOrdersRepository()
      ..enqueue(() async => [_receivedOrder()]);
    final controller = ReceivedOrdersController(
      'business-1',
      ReceivedOrdersUseCase(repository),
      autoLoad: false,
    );
    await controller.loadReceivedOrders();
    await tester.pumpWidget(_receivedPage(controller));
    await tester.pump();

    final refresh = Completer<List<ReceivedOrderEntity>>();
    repository.enqueue(() => refresh.future);
    final refreshing = controller.loadReceivedOrders();
    await tester.pump();

    expect(find.text('مقدم الطلب: متجر تجريبي'), findsOneWidget);
    expect(find.byType(SkeletonShimmer), findsNothing);

    refresh.completeError(StateError('offline'));
    await refreshing;
    await tester.pump();

    expect(controller.state.orders, hasLength(1));
    expect(find.text('مقدم الطلب: متجر تجريبي'), findsOneWidget);
    expect(
      find.text('تعذر تحميل الطلبات المستلمة. حاول مرة أخرى.'),
      findsOneWidget,
    );
    expect(find.byType(SkeletonShimmer), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _sentPage(OrdersController controller) {
  return ProviderScope(
    key: ObjectKey(controller),
    overrides: [
      ordersProvider.overrideWith((ref) => controller),
      orderDeliveryOperationsProvider.overrideWith(
        (ref) => Stream.value(const <String, String>{}),
      ),
      businessControllerProvider.overrideWith(
        (ref) =>
            BusinessController(BusinessUseCase(_EmptyBusinessRepository())),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: OrdersPage(),
      ),
    ),
  );
}

Widget _receivedPage(ReceivedOrdersController controller) {
  return ProviderScope(
    key: ObjectKey(controller),
    overrides: [
      receivedOrdersControllerProvider(
        'business-1',
      ).overrideWith((ref) => controller),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: ReceivedOrdersPage(businessId: 'business-1'),
      ),
    ),
  );
}

OrderEntity _sentOrder() {
  return OrderEntity(
    id: 'server-order-1',
    orderNumber: 'TK-123456789012',
    buyerBusinessName: 'متجر تجريبي',
    recipients: const [
      OrderSupplierEntity(id: 'supplier-1', name: 'مورد تجريبي'),
    ],
    status: OrderStatus.pending,
    aggregateStatus: OrderAggregateStatus.pendingResponses,
    items: const [
      OrderItemEntity(
        productId: 'product-1',
        productName: 'منتج تجريبي',
        unitPrice: 25,
        quantity: 2,
        supplierId: 'supplier-1',
        supplierName: 'مورد تجريبي',
      ),
    ],
    createdAt: DateTime(2026, 10, 9, 10, 30),
  );
}

ReceivedOrderEntity _receivedOrder() {
  return ReceivedOrderEntity(
    id: 'recipient-1',
    orderId: 'server-order-1',
    orderNumber: 'TK-123456789012',
    buyerBusinessName: 'متجر تجريبي',
    buyerBusinessGovernorate: 'صنعاء',
    supplierId: 'business-1',
    supplierName: 'مورد تجريبي',
    orderStatus: 'pending',
    createdAt: DateTime(2026, 10, 9, 10, 30),
    items: const [
      ReceivedOrderItemEntity(
        id: 'item-1',
        productId: 'product-1',
        productName: 'منتج تجريبي',
        unitPrice: '25.00',
        requestedQuantity: 3,
      ),
    ],
  );
}

OrdersPageSlice<OrderEntity> _orderSlice(
  List<OrderEntity> orders, {
  int page = 1,
  int lastPage = 1,
}) {
  return OrdersPageSlice<OrderEntity>(
    items: orders,
    page: page,
    lastPage: lastPage,
    total: orders.length,
  );
}

final class _FakeOrdersRepository
    implements OrdersRepository, OrdersPaginatedReader {
  final List<Future<OrdersPageSlice<OrderEntity>> Function(int)> _responses =
      [];

  void enqueue(Future<OrdersPageSlice<OrderEntity>> Function(int) response) {
    _responses.add(response);
  }

  @override
  Future<OrdersPageSlice<OrderEntity>> getOrdersPage({required int page}) {
    if (_responses.isEmpty) return Future.value(_orderSlice(const []));
    return _responses.removeAt(0)(page);
  }

  @override
  Future<List<OrderEntity>> getOrders() async => const [];

  @override
  Future<OrderEntity> createOrder(CreateOrderRequest request) =>
      throw UnimplementedError();
}

final class _FakeReceivedOrdersRepository implements ReceivedOrdersRepository {
  final List<Future<List<ReceivedOrderEntity>> Function()> _responses = [];

  void enqueue(Future<List<ReceivedOrderEntity>> Function() response) {
    _responses.add(response);
  }

  @override
  Future<List<ReceivedOrderEntity>> getReceivedOrders({
    required String businessId,
  }) {
    if (_responses.isEmpty) return Future.value(const []);
    return _responses.removeAt(0)();
  }

  @override
  Future<ReceivedOrderEntity> getReceivedOrderDetail({
    required String businessId,
    required String recipientId,
  }) => throw UnimplementedError();

  @override
  Future<ReceivedOrderEntity> updateFulfillment({
    required String businessId,
    required String recipientId,
    required int expectedVersion,
    required ReceivedOrderFulfillmentStatus status,
  }) => throw UnimplementedError();

  @override
  Future<ReceivedOrderResponseEntity> submitResponse({
    required String businessId,
    required String recipientId,
    required String idempotencyKey,
    required List<SubmitReceivedOrderItemResponse> items,
  }) => throw UnimplementedError();
}

final class _EmptyBusinessRepository implements BusinessRepository {
  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => const [];

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError('createBusiness not used here.');
  }
}
