import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/cart/presentation/controllers/cart_controller.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/products/domain/entities/products_entity.dart';
import 'package:talbytk/features/products/presentation/widgets/add_to_cart_button.dart';
import 'package:talbytk/features/products/presentation/widgets/product_grid.dart';
import 'package:talbytk/features/products/presentation/widgets/product_price.dart';

void main() {
  group('ProductGrid responsive geometry', () {
    test('selects a suitable column count at each breakpoint', () {
      expect(ProductGrid.crossAxisCountFor(360), 2);
      expect(ProductGrid.crossAxisCountFor(599), 2);
      expect(ProductGrid.crossAxisCountFor(600), 3);
      expect(ProductGrid.crossAxisCountFor(839), 3);
      expect(ProductGrid.crossAxisCountFor(840), 4);
      expect(ProductGrid.crossAxisCountFor(1199), 4);
      expect(ProductGrid.crossAxisCountFor(1200), 5);
    });

    test('calculates card width after gutters and inter-column spacing', () {
      expect(ProductGrid.cardWidthFor(320), closeTo(142, 0.001));
      expect(ProductGrid.cardWidthFor(600), closeTo(184, 0.001));
      expect(ProductGrid.cardWidthFor(840), closeTo(195, 0.001));
      expect(ProductGrid.cardWidthFor(1200), closeTo(225.6, 0.001));
    });

    test('keeps enough card height and expands it with text scaling', () {
      expect(ProductGrid.cardHeightFor(320), greaterThanOrEqualTo(288));
      expect(
        ProductGrid.cardHeightFor(320, textScaleFactor: 2),
        greaterThan(ProductGrid.cardHeightFor(320)),
      );
      expect(
        ProductGrid.cardHeightFor(320, textScaleFactor: 2),
        closeTo(400, 0.001),
      );
    });
  });

  testWidgets('grid uses adaptive columns and scaled card extent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        ),
        home: const Scaffold(body: ProductGrid(products: [])),
      ),
    );

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

    expect(delegate.crossAxisCount, 4);
    expect(delegate.mainAxisExtent, closeTo(400, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid shows governorate without overflow at large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const products = [
      ProductEntity(
        id: 'p-1',
        name: 'منتج باسم طويل للاختبار',
        price: 1500,
        imageUrl: '',
        category: 'مواد غذائية',
        brand: 'ماركة تجريبية',
        isAvailable: true,
        supplierGovernorate: 'أمانة العاصمة',
      ),
      ProductEntity(
        id: 'p-2',
        name: 'منتج بدون محافظة',
        price: 2000,
        imageUrl: '',
        category: 'مواد غذائية',
        brand: 'ماركة',
        isAvailable: true,
        supplierGovernorate: '   ',
      ),
    ];

    final container = ProviderContainer(
      overrides: [cartProvider.overrideWith((ref) => CartController())],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: const Scaffold(body: ProductGrid(products: products)),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('أمانة العاصمة'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cart action stays within a narrow RTL width at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        ),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 112,
              child: AddToCartButton(quantity: 123456, onPressed: _noop),
            ),
          ),
        ),
      ),
    );

    expect(
      Directionality.of(tester.element(find.byType(AddToCartButton))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AddToCartButton)).height,
      greaterThan(38),
    );
  });

  testWidgets('long product price is ellipsized instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        ),
        home: const Scaffold(
          body: Center(
            child: SizedBox(width: 90, child: ProductPrice(price: 999999999)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final priceText = tester.widget<Text>(find.text('999999999 ريال'));
    expect(priceText.maxLines, 1);
    expect(priceText.overflow, TextOverflow.ellipsis);
  });
}

void _noop() {}
