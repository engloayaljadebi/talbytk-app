import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';
import 'package:talbytk/features/order_response_comparison/domain/entities/order_response_comparison_entity.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import 'package:talbytk/features/order_response_comparison/domain/repositories/order_response_comparison_repository.dart';
import 'package:talbytk/features/order_response_comparison/presentation/pages/order_response_comparison_page.dart';
import 'package:talbytk/features/order_response_comparison/presentation/providers/order_response_comparison_provider.dart';

void main() {
  testWidgets('shows supplier response and saves selected quantity', (
    tester,
  ) async {
    final repository = _FakeRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderResponseComparisonRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
        child: const MaterialApp(
          home: OrderResponseComparisonPage(orderId: 'order-1'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Product One'), findsOneWidget);
    expect(find.text('Supplier One'), findsOneWidget);
    expect(find.text('12.50 ر.ي'), findsOneWidget);
    expect(find.text('11.25 ر.ي'), findsOneWidget);
    expect(find.text('المتبقي غير المخصص'), findsOneWidget);
    expect(find.text('ملخص الاختيار'), findsOneWidget);
    expect(find.byType(AppCard), findsNWidgets(3));
    expect(find.byType(AppButton), findsOneWidget);
    expect(find.byType(AppStatusBadge), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('selection-increment-response-item-1')),
    );

    await tester.pump();

    final save = find.byKey(const Key('save-supplier-selections'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);

    await tester.pumpAndSettle();

    expect(repository.replaceCalls, 1);
    expect(repository.lastExpectedVersion, 1);
    expect(repository.lastSelections, hasLength(1));

    expect(repository.lastSelections.single.selectedQuantity, 1);
  });

  testWidgets('manual metadata is separate from supplier response', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = _FakeRepository(manual: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderResponseComparisonRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
        child: MaterialApp(
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const OrderResponseComparisonPage(orderId: 'order-1'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('صنف يدوي'), findsOneWidget);
    expect(find.text('الوحدة: علبة'), findsOneWidget);
    expect(find.text('ملاحظة الصنف: الحجم الكبير'), findsOneWidget);
    expect(find.text('ملاحظة المورد المستقلة'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final increment = find.byKey(
      const Key('selection-increment-response-item-1'),
    );
    await tester.ensureVisible(increment);
    await tester.pumpAndSettle();
    await tester.tap(increment);
    await tester.pump();

    final save = find.descendant(
      of: find.byKey(const Key('save-supplier-selections')),
      matching: find.byType(FilledButton),
    );

    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.replaceCalls, 1);
    expect(repository.lastSelections.single.selectedQuantity, 1);
    expect(find.text('ملاحظة الصنف: الحجم الكبير'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long supplier name fits narrow RTL comparison at large scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const supplierName = 'مؤسسة التوريدات التجارية للمنتجات والمستلزمات';
    final repository = _FakeRepository(supplierName: supplierName);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderResponseComparisonRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(2.0)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: const OrderResponseComparisonPage(orderId: 'order-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(supplierName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

final class _FakeRepository implements OrderResponseComparisonRepository {
  _FakeRepository({this.supplierName = 'Supplier One', this.manual = false});

  final bool manual;

  final String supplierName;
  int replaceCalls = 0;
  int? lastExpectedVersion;

  List<OrderResponseSelectionInput> lastSelections = const [];

  @override
  Future<OrderResponseComparisonEntity> getComparison({
    required String orderId,
  }) async {
    return _comparison(version: 1, supplierName: supplierName, manual: manual);
  }

  @override
  Future<OrderResponseComparisonEntity> replaceSelections({
    required String orderId,
    required int expectedVersion,
    required List<OrderResponseSelectionInput> selections,
  }) async {
    replaceCalls += 1;
    lastExpectedVersion = expectedVersion;

    lastSelections = List<OrderResponseSelectionInput>.unmodifiable(selections);

    return _comparison(
      version: expectedVersion + 1,
      supplierName: supplierName,
      selectedQuantity: selections.single.selectedQuantity,
      manual: manual,
    );
  }
}

OrderResponseComparisonEntity _comparison({
  required int version,
  String supplierName = 'Supplier One',
  int? selectedQuantity,
  bool manual = false,
}) {
  return OrderResponseComparisonEntity(
    id: 'order-1',
    version: version,
    status: 'pending',
    aggregateStatus: OrderAggregateStatus.responsesReceived,
    notes: null,
    createdAt: null,
    updatedAt: null,
    items: [
      OrderResponseComparisonItemEntity(
        id: 'order-item-1',
        productId: manual ? null : 'product-1',
        productName: 'Product One',
        itemType: manual ? 'manual' : 'catalog',
        unit: manual ? 'علبة' : null,
        note: manual ? 'الحجم الكبير' : null,
        requestedQuantity: 3,
        orderUnitPrice: '12.50',
        supplier: OrderResponseSupplierEntity(
          recipientId: 'recipient-1',
          supplierId: 'supplier-1',
          supplierName: supplierName,
        ),
        response: OrderResponseItemResponseEntity(
          id: 'response-item-1',
          orderRecipientItemId: 'recipient-item-1',
          requestedQuantity: 3,
          availableQuantity: 2,
          availability: OrderResponseAvailability.partial,
          offeredUnitPrice: '11.25',
          responseNotes: manual ? 'ملاحظة المورد المستقلة' : null,
          createdAt: null,
          updatedAt: null,
        ),
        selection: selectedQuantity == null
            ? null
            : OrderResponseSelectionEntity(
                id: 'selection-1',
                orderRecipientItemResponseId: 'response-item-1',
                selectedQuantity: selectedQuantity,
              ),
      ),
    ],
  );
}
