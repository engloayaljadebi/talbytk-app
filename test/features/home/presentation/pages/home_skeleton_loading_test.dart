import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/cart/presentation/controllers/cart_controller.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/home/presentation/pages/home_page.dart';
import 'package:talbytk/features/products/data/datasources/products_datasource.dart';
import 'package:talbytk/features/products/data/models/products_model.dart';
import 'package:talbytk/features/products/data/repositories/products_repository_impl.dart';
import 'package:talbytk/features/products/domain/usecases/products_usecase.dart';
import 'package:talbytk/features/products/presentation/controllers/products_controller.dart';
import 'package:talbytk/features/products/presentation/providers/products_provider.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card.dart';

void main() {
  testWidgets(
    'Home shows category and latest skeletons initially, then retains data on refresh failure',
    (tester) async {
      tester.view.physicalSize = const Size(440, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final initialResponse = Completer<List<ProductModel>>();
      final refreshResponse = Completer<List<ProductModel>>();
      final controller = ProductsController(
        ProductsUseCase(
          ProductsRepositoryImpl(
            _SequencedProductsDataSource([
              () => initialResponse.future,
              () => refreshResponse.future,
            ]),
          ),
        ),
        autoLoad: false,
      );
      final authController = AuthController(
        AuthUseCase(_UnusedAuthRepository()),
        autoRestore: false,
      );
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith((ref) => authController),
          businessRepositoryProvider.overrideWithValue(
            const _EmptyBusinessRepository(),
          ),
          cartProvider.overrideWith((ref) => CartController()),
          productDiscoveryProvider.overrideWith((ref) => controller),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: HomePage(
              onViewProducts: () {},
              onOpenCart: () {},
              onOpenNotifications: () {},
            ),
          ),
        ),
      );

      final initialLoad = controller.loadProducts();
      await tester.pump();

      final categoriesSkeleton = find.byKey(
        const ValueKey<String>('home-categories-skeleton'),
      );
      expect(categoriesSkeleton, findsOneWidget);
      expect(
        Directionality.of(tester.element(categoriesSkeleton)),
        TextDirection.rtl,
      );
      expect(
        find.byKey(const ValueKey<String>('home-latest-products-skeleton')),
        findsOneWidget,
      );
      expect(find.byType(ProductCard), findsNothing);

      initialResponse.complete([_product]);
      await initialLoad;
      await tester.pump();

      expect(categoriesSkeleton, findsNothing);
      expect(
        find.byKey(const ValueKey<String>('home-category-شواحن')),
        findsOneWidget,
      );
      expect(find.text('شاحن سريع'), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);

      final refreshLoad = controller.loadProducts();
      await tester.pump();

      expect(categoriesSkeleton, findsNothing);
      expect(
        find.byKey(const ValueKey<String>('home-latest-products-skeleton')),
        findsNothing,
      );
      expect(find.text('شاحن سريع'), findsOneWidget);

      refreshResponse.completeError(StateError('offline'));
      await refreshLoad;
      await tester.pump();

      expect(find.text('شاحن سريع'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsWidgets);
      expect(controller.loadedDiscoveryProducts, hasLength(1));
      expect(tester.takeException(), isNull);
    },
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

final class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

final class _EmptyBusinessRepository implements BusinessRepository {
  const _EmptyBusinessRepository();

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => const [];

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError('createBusiness not used here.');
  }
}
