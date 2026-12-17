import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/cart/presentation/controllers/cart_controller.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/products/data/datasources/products_datasource.dart';
import 'package:talbytk/features/products/data/models/products_model.dart';
import 'package:talbytk/features/products/data/repositories/products_repository_impl.dart';
import 'package:talbytk/features/products/domain/usecases/products_usecase.dart';
import 'package:talbytk/features/products/presentation/controllers/products_controller.dart';
import 'package:talbytk/features/products/presentation/pages/products_page.dart';
import 'package:talbytk/features/products/presentation/providers/products_provider.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card_skeleton.dart';

void main() {
  testWidgets('initial catalog loading shows the selected layout skeleton', (
    tester,
  ) async {
    final response = Completer<List<ProductModel>>();
    final controller = _controller(
      _SequencedProductsDataSource([() => response.future]),
    );
    await _pumpProductsPage(tester, controller);

    final load = controller.loadProducts();
    await tester.pump();

    expect(find.byType(ProductListSkeleton), findsOneWidget);
    expect(find.byType(ProductCard), findsNothing);

    response.complete([_product]);
    await load;
    await tester.pump();

    expect(find.byType(ProductListSkeleton), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('شاحن سريع'), findsOneWidget);
  });

  testWidgets('grid view uses the matching responsive skeleton', (
    tester,
  ) async {
    final response = Completer<List<ProductModel>>();
    final controller = _controller(
      _SequencedProductsDataSource([() => response.future]),
    )..changeView();
    await _pumpProductsPage(tester, controller);

    final load = controller.loadProducts();
    await tester.pump();

    expect(find.byType(ProductGridSkeleton), findsOneWidget);
    expect(find.byType(ProductListSkeleton), findsNothing);

    response.complete([_product]);
    await load;
    await tester.pump();

    expect(find.byType(ProductGridSkeleton), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
  });

  testWidgets('empty and initial error states are not replaced by skeletons', (
    tester,
  ) async {
    final emptyController = _controller(
      _SequencedProductsDataSource([() async => <ProductModel>[]]),
    );
    await _pumpProductsPage(tester, emptyController);

    await emptyController.loadProducts();
    await tester.pump();

    expect(find.text('لا توجد منتجات حاليًا'), findsOneWidget);
    expect(find.byType(ProductListSkeleton), findsNothing);

    final failingController = _controller(
      _SequencedProductsDataSource([() async => throw StateError('offline')]),
    );
    await _pumpProductsPage(tester, failingController);

    await failingController.loadProducts();
    await tester.pump();

    expect(find.text('تعذر تحميل المنتجات، حاول مرة أخرى'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(find.byType(ProductListSkeleton), findsNothing);
  });

  testWidgets('refresh retains loaded products during loading and on failure', (
    tester,
  ) async {
    final refresh = Completer<List<ProductModel>>();
    final controller = _controller(
      _SequencedProductsDataSource([
        () async => [_product],
        () => refresh.future,
      ]),
    );
    await _pumpProductsPage(tester, controller);

    await controller.loadProducts();
    await tester.pump();

    expect(find.text('شاحن سريع'), findsOneWidget);

    final refreshFuture = controller.loadProducts();
    await tester.pump();

    expect(find.byType(ProductListSkeleton), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('شاحن سريع'), findsOneWidget);

    refresh.completeError(StateError('offline'));
    await refreshFuture;
    await tester.pump();

    expect(controller.hasLoadedProducts, isTrue);
    expect(controller.state.products, hasLength(1));
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('شاحن سريع'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });
}

Future<void> _pumpProductsPage(
  WidgetTester tester,
  ProductsController controller,
) async {
  final container = ProviderContainer(
    overrides: [
      cartProvider.overrideWith((ref) => CartController()),
      productDiscoveryProvider.overrideWith((ref) => controller),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ProductsPage()),
    ),
  );
}

ProductsController _controller(ProductsDataSource source) {
  return ProductsController(
    ProductsUseCase(ProductsRepositoryImpl(source)),
    autoLoad: false,
  );
}

const _product = ProductModel(
  id: 'product-1',
  supplierId: 'supplier-1',
  supplierName: 'مورد الأجهزة',
  name: 'شاحن سريع',
  price: 4500,
  imageUrl: '',
  category: 'شواحن',
  brand: 'Brand',
  isAvailable: true,
);

final class _SequencedProductsDataSource implements ProductsDataSource {
  _SequencedProductsDataSource(this._requests);

  final List<Future<List<ProductModel>> Function()> _requests;
  var _requestIndex = 0;

  @override
  Future<List<ProductModel>> getProducts() {
    final index = _requestIndex++;
    return _requests[index]();
  }
}
