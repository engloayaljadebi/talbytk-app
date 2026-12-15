import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_card_surface.dart';
import 'package:talbytk/features/received_orders/domain/entities/received_order_entity.dart';
import 'package:talbytk/features/received_orders/domain/repositories/received_orders_repository.dart';
import 'package:talbytk/features/received_orders/domain/usecases/received_orders_usecase.dart';
import 'package:talbytk/features/received_orders/presentation/controllers/received_orders_controller.dart';
import 'package:talbytk/features/received_orders/presentation/pages/received_orders_page.dart';
import 'package:talbytk/features/received_orders/presentation/providers/received_orders_provider.dart';

final class _MockReceivedOrdersRepository implements ReceivedOrdersRepository {
  @override
  Future<ReceivedOrderEntity> getReceivedOrderDetail({
    required String businessId,
    required String recipientId,
  }) => throw UnimplementedError();
  List<ReceivedOrderEntity> orders = [];

  @override
  Future<List<ReceivedOrderEntity>> getReceivedOrders({
    required String businessId,
  }) async {
    return orders;
  }

  @override
  Future<ReceivedOrderEntity> updateFulfillment({
    required String businessId,
    required String recipientId,
    required int expectedVersion,
    required ReceivedOrderFulfillmentStatus status,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ReceivedOrderResponseEntity> submitResponse({
    required String businessId,
    required String recipientId,
    required String idempotencyKey,
    required List<SubmitReceivedOrderItemResponse> items,
  }) async {
    throw UnimplementedError();
  }
}

ReceivedOrderEntity _createSampleOrder({
  ReceivedOrderFulfillmentStatus? status =
      ReceivedOrderFulfillmentStatus.confirmed,
}) {
  return ReceivedOrderEntity(
    id: 'recipient-1',
    orderId: 'order-12345678',
    buyerBusinessName: 'متجر تجريبي',
    buyerBusinessGovernorate: 'صنعاء',
    buyerBusinessStreetAddress: 'عنوان خاص للاختبار',
    buyerBusinessContactPhone: '000000000',
    supplierId: 'business-1',
    supplierName: 'مورد تجريبي',
    orderStatus: 'pending',
    fulfillmentStatus: status,
    fulfillmentVersion: 1,
    notes: 'ملاحظات الطلب التجريبي',
    createdAt: DateTime(2026, 10, 9, 10, 30),
    items: const [
      ReceivedOrderItemEntity(
        id: 'item-1',
        productId: 'prod-1',
        productName: 'منتج تجريبي أول',
        unitPrice: '25.50',
        requestedQuantity: 3,
        selectedQuantity: 2,
      ),
    ],
  );
}

void main() {
  group('ReceivedOrdersPage Theme Integration', () {
    late _MockReceivedOrdersRepository repository;

    setUp(() {
      repository = _MockReceivedOrdersRepository();
    });

    testWidgets('renders in Light Mode with theme colors', (tester) async {
      repository.orders = [_createSampleOrder()];

      final controller = ReceivedOrdersController(
        'business-1',
        ReceivedOrdersUseCase(repository),
        autoLoad: false,
      );
      await controller.loadReceivedOrders();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            receivedOrdersControllerProvider(
              'business-1',
            ).overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ReceivedOrdersPage(businessId: 'business-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      final theme = AppTheme.light;
      expect(
        scaffold.backgroundColor,
        equals(theme.colorScheme.surfaceContainer),
      );

      final cardInk = tester.widget<Ink>(
        find
            .descendant(
              of: find.byType(OrderCardSurface),
              matching: find.byType(Ink),
            )
            .first,
      );
      final gradient =
          (cardInk.decoration as BoxDecoration).gradient! as LinearGradient;
      expect(gradient.colors.first, equals(theme.colorScheme.surface));
      expect(gradient.colors.last, isNot(equals(gradient.colors.first)));

      expect(find.text('مقدم الطلب: متجر تجريبي'), findsOneWidget);
      expect(find.text('المحافظة: صنعاء'), findsOneWidget);
      expect(find.text('مستلم الطلب: مورد تجريبي'), findsOneWidget);
      expect(find.textContaining('عنوان خاص للاختبار'), findsNothing);
      expect(find.textContaining('000000000'), findsNothing);
      expect(find.text('الطلبات'), findsOneWidget);
      expect(find.text('الطلبات المستلمة'), findsOneWidget);
      expect(find.byType(AppStatusBadge), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);
    });

    testWidgets('renders in Dark Mode with dark theme colors', (tester) async {
      repository.orders = [_createSampleOrder()];

      final darkTheme = ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          brightness: Brightness.dark,
        ),
      );

      final controller = ReceivedOrdersController(
        'business-1',
        ReceivedOrdersUseCase(repository),
        autoLoad: false,
      );
      await controller.loadReceivedOrders();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            receivedOrdersControllerProvider(
              'business-1',
            ).overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            theme: darkTheme,
            home: const ReceivedOrdersPage(businessId: 'business-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(
        scaffold.backgroundColor,
        equals(darkTheme.colorScheme.surfaceContainer),
      );

      final cardInk = tester.widget<Ink>(
        find
            .descendant(
              of: find.byType(OrderCardSurface),
              matching: find.byType(Ink),
            )
            .first,
      );
      final gradient =
          (cardInk.decoration as BoxDecoration).gradient! as LinearGradient;
      expect(
        gradient.colors.first,
        equals(darkTheme.colorScheme.surfaceContainerHigh),
      );
      expect(gradient.colors.last, isNot(equals(gradient.colors.first)));

      expect(find.text('الطلبات'), findsOneWidget);
      expect(find.text('الطلبات المستلمة'), findsOneWidget);
    });

    testWidgets('renders embedded mode matching parent background', (
      tester,
    ) async {
      repository.orders = [_createSampleOrder()];

      final controller = ReceivedOrdersController(
        'business-1',
        ReceivedOrdersUseCase(repository),
        autoLoad: false,
      );
      await controller.loadReceivedOrders();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            receivedOrdersControllerProvider(
              'business-1',
            ).overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: ReceivedOrdersPage(
                businessId: 'business-1',
                embedded: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final coloredBoxes = tester.widgetList<ColoredBox>(
        find.byType(ColoredBox),
      );
      final embeddedCanvas = coloredBoxes.firstWhere(
        (box) => box.color == AppTheme.light.colorScheme.surfaceContainer,
      );
      expect(
        embeddedCanvas.color,
        equals(AppTheme.light.colorScheme.surfaceContainer),
      );
    });

    for (final (width, brightness, unit) in [
      (390.0, Brightness.light, 'كرتون'),
      (800.0, Brightness.light, 'كرتون'),
      (390.0, Brightness.dark, 'كرتون'),
      (800.0, Brightness.dark, 'كرتون'),
      (390.0, Brightness.light, null),
      (390.0, Brightness.light, '   '),
    ]) {
      testWidgets(
        'received metadata and response editor at width $width ($brightness, unit: "$unit")',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 1000));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          repository.orders = [
            ReceivedOrderEntity(
              id: 'recipient-manual-1',
              orderId: 'order-manual-1',
              supplierId: 'business-1',
              supplierName: 'مورد تجريبي',
              orderStatus: 'pending',
              fulfillmentStatus: null,
              notes: 'ملاحظة الطلب المستقلة',
              items: [
                ReceivedOrderItemEntity(
                  id: 'manual-item-1',
                  productId: null,
                  productName: 'صنف تجريبي يدوي',
                  itemType: 'manual',
                  unit: unit,
                  note: 'الحجم الكبير',
                  unitPrice: '25.50',
                  requestedQuantity: 3,
                ),
              ],
            ),
          ];

          final controller = ReceivedOrdersController(
            'business-1',
            ReceivedOrdersUseCase(repository),
            autoLoad: false,
          );

          await controller.loadReceivedOrders();

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                receivedOrdersControllerProvider(
                  'business-1',
                ).overrideWith((ref) => controller),
              ],
              child: MaterialApp(
                theme: brightness == Brightness.dark
                    ? ThemeData(
                        brightness: Brightness.dark,
                        useMaterial3: true,
                        colorScheme: ColorScheme.fromSeed(
                          seedColor: const Color(0xFFE53935),
                          brightness: Brightness.dark,
                        ),
                      )
                    : AppTheme.light,
                builder: (context, child) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
                home: const ReceivedOrdersPage(businessId: 'business-1'),
              ),
            ),
          );

          await tester.pumpAndSettle();

          final details = find.text('عرض التفاصيل');

          await tester.ensureVisible(details);
          await tester.tap(details);
          await tester.pumpAndSettle();

          expect(find.text('صنف يدوي'), findsOneWidget);
          expect(
            find.text('الوحدة: كرتون'),
            unit?.trim().isNotEmpty == true ? findsOneWidget : findsNothing,
          );
          expect(
            Theme.of(tester.element(find.text('صنف يدوي'))).brightness,
            brightness,
          );
          expect(find.text('ملاحظة الصنف: الحجم الكبير'), findsOneWidget);
          expect(find.text('ملاحظة الطلب المستقلة'), findsOneWidget);
          expect(
            find.text(
              unit?.trim().isNotEmpty == true ? 'الكمية: 3 كرتون' : 'الكمية: 3',
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.ensureVisible(details);
          await tester.tap(details);
          await tester.pumpAndSettle();

          final respond = find.text('الرد على الطلب');

          await tester.ensureVisible(respond);
          await tester.tap(respond);
          await tester.pumpAndSettle();

          expect(find.text('رد المورد'), findsOneWidget);
          expect(find.text('صنف يدوي'), findsOneWidget);
          expect(
            find.text('الوحدة: كرتون'),
            unit?.trim().isNotEmpty == true ? findsOneWidget : findsNothing,
          );
          expect(
            Theme.of(tester.element(find.text('صنف يدوي'))).brightness,
            brightness,
          );
          expect(find.text('ملاحظة الصنف: الحجم الكبير'), findsOneWidget);
          expect(
            find.text(
              unit?.trim().isNotEmpty == true
                  ? 'الكمية المطلوبة: 3 كرتون'
                  : 'الكمية المطلوبة: 3',
            ),
            findsOneWidget,
          );
          expect(find.text('إرسال الرد'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('renders empty state in Light and Dark Mode', (tester) async {
      final darkTheme = ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          brightness: Brightness.dark,
        ),
      );

      final controller = ReceivedOrdersController(
        'business-1',
        ReceivedOrdersUseCase(repository),
        autoLoad: false,
      );
      await controller.loadReceivedOrders();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            receivedOrdersControllerProvider(
              'business-1',
            ).overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            theme: darkTheme,
            home: const ReceivedOrdersPage(businessId: 'business-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد طلبات الآن'), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
    });
  });
}
