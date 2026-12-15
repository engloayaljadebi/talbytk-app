import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/database/database_provider.dart';
import 'package:talbytk/features/cart/presentation/pages/cart_page.dart';
import 'package:talbytk/features/cart/data/datasources/local/cart_local_datasource.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/orders/data/datasources/orders_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';
import 'package:talbytk/features/auth/presentation/providers/account_session_fence_provider.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/orders/presentation/providers/orders_provider.dart';
import '../../../../support/legacy_order_test_fence.dart';
import 'package:talbytk/features/products/domain/entities/products_entity.dart';
import 'package:talbytk/features/supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import 'package:talbytk/features/supplier_discovery/domain/repositories/supplier_discovery_repository.dart';
import 'package:talbytk/features/supplier_discovery/presentation/providers/supplier_discovery_provider.dart';

const ProductEntity _supplierAProduct = ProductEntity(
  id: 'product-a',
  name: 'Product A',
  price: 4500,
  imageUrl: '',
  category: 'Category A',
  brand: 'Brand A',
  isAvailable: true,
  supplierId: 'supplier-a',
  supplierName: 'Source Supplier A',
);

const ProductEntity _supplierBProduct = ProductEntity(
  id: 'product-b',
  name: 'Product B',
  price: 7000,
  imageUrl: '',
  category: 'Category B',
  brand: 'Brand B',
  isAvailable: true,
  supplierId: 'supplier-b',
  supplierName: 'Source Supplier B',
);

const SupplierCandidateEntity _supplierA = SupplierCandidateEntity(
  id: 'supplier-a',
  name: 'Supplier A',
);

const SupplierCandidateEntity _supplierB = SupplierCandidateEntity(
  id: 'supplier-b',
  name: 'Supplier B',
);

void main() {
  testWidgets('cart page remains overflow-free at 360px with long product text', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    final database = AppDatabase.forTesting(NativeDatabase.memory());

    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    const product = ProductEntity(
      id: 'cart-overflow-product',
      name:
          'Professional multi function diagnostic and repair device with extended product title',
      price: 7500,
      imageUrl: '',
      category: 'Service tools',
      brand: 'H.B MAX PROFESSIONAL SERVICE TOOLS',
      isAvailable: true,
      supplierId: 'supplier-a',
      supplierName: 'Source Supplier A',
      quantity: 1,
    );

    final cart = container.read(cartProvider);

    cart.addProduct(product);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CartPage()),
      ),
    );

    await tester.pump();

    expect(find.text(product.name), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'requires explicit supplier selection even when one candidate exists',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final remoteDataSource = _FakeOrdersRemoteDataSource();

      final container = ProviderContainer(
        overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
          appDatabaseProvider.overrideWithValue(database),
          cartLocalDataSourceProvider.overrideWithValue(
            CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
          ),
          ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
          accountSessionFenceProvider.overrideWithValue(
            createLegacyOrderTestFence(),
          ),
          supplierDiscoveryRepositoryProvider.overrideWithValue(
            const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
              _supplierA,
            ]),
          ),
        ],
      );

      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final cart = container.read(cartProvider);

      cart.addProduct(_supplierAProduct);

      await _pumpCartPage(tester, container);

      final checkoutButton = find.widgetWithText(FilledButton, 'إرسال الطلبية');

      expect(checkoutButton, findsOneWidget);

      await tester.tap(checkoutButton);
      await _waitForSupplierDialog(tester);

      final supplierCheckbox = find.widgetWithText(
        CheckboxListTile,
        _supplierA.name,
      );

      expect(supplierCheckbox, findsOneWidget);

      // Explicit selection: even the only candidate starts unselected.
      expect(tester.widget<CheckboxListTile>(supplierCheckbox).value, isFalse);

      await tester.tap(supplierCheckbox);
      await tester.pump();

      expect(tester.widget<CheckboxListTile>(supplierCheckbox).value, isTrue);

      await _confirmSupplierSelection(tester);
      await _submitReviewDialog(tester);
      await _waitForSubmission(tester, container, remoteDataSource);

      expect(remoteDataSource.requests, hasLength(1));

      final request = remoteDataSource.requests.single;

      expect(request.supplierIds, <String>['supplier-a']);
      expect(request.items, hasLength(1));
      expect(request.items.single.productId, _supplierAProduct.id);
      expect(request.items.single.supplierId, 'supplier-a');

      final persistedOrders = await container
          .read(ordersLocalDataSourceProvider)
          .getOrders();

      expect(persistedOrders, hasLength(1));
      expect(persistedOrders.single.items, hasLength(1));

      expect(cart.isEmpty, isTrue);

      await _expectEmptyCartUi(tester);
    },
  );

  testWidgets('submits catalog and manual items in the same order', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    final manualId = cart.addManualItem(
      name: 'Manual bolts',
      unitPrice: 1250,
      quantity: 3,
      unit: 'box',
      note: 'Galvanized',
    );
    expect(manualId, isNotNull);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);

    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);
    await _submitReviewDialog(tester);
    await _waitForSubmission(tester, container, remoteDataSource);

    expect(remoteDataSource.requests, hasLength(1));
    final request = remoteDataSource.requests.single;
    expect(request.supplierIds, <String>[_supplierA.id]);
    expect(request.items, hasLength(2));

    final catalog = request.items.singleWhere(
      (item) => item.itemType == 'catalog',
    );
    expect(catalog.productId, _supplierAProduct.id);
    expect(catalog.supplierId, _supplierAProduct.supplierId);
    expect(catalog.quantity, 1);

    final manual = request.items.singleWhere(
      (item) => item.itemType == 'manual',
    );
    expect(manual.productId, isNull);
    expect(manual.supplierId, isNull);
    expect(manual.productName, 'Manual bolts');
    expect(manual.unitPrice, 1250);
    expect(manual.quantity, 3);
    expect(manual.unit, 'box');
    expect(manual.note, 'Galvanized');

    expect(cart.isEmpty, isTrue);
  });

  testWidgets('keeps items added while an order is being submitted', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final responseGate = Completer<void>();
    final remoteDataSource = _FakeOrdersRemoteDataSource(responseGate);

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);
    await _submitReviewDialog(tester);

    for (
      var attempt = 0;
      attempt < 100 && remoteDataSource.requests.isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(remoteDataSource.requests, hasLength(1));

    cart.addProduct(_supplierBProduct);

    responseGate.complete();
    await _waitForSubmission(tester, container, remoteDataSource);

    expect(cart.quantityOf(_supplierAProduct.id), 0);
    expect(cart.quantityOf(_supplierBProduct.id), 1);
    await cart.flushPersistence();
  });

  testWidgets('keeps the newly active cart when an earlier order finishes', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final responseGate = Completer<void>();
    final remoteDataSource = _FakeOrdersRemoteDataSource(responseGate);

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);
    await _submitReviewDialog(tester);

    for (
      var attempt = 0;
      attempt < 100 && remoteDataSource.requests.isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(remoteDataSource.requests, hasLength(1));

    final replacement = await cart.createCartAndActivate('Another cart');
    // The same product ID can appear in both carts.
    cart.addProduct(_supplierAProduct);

    responseGate.complete();
    await _waitForSubmission(tester, container, remoteDataSource);

    expect(cart.activeCartId, replacement.id);
    expect(cart.quantityOf(_supplierAProduct.id), 1);
    await cart.flushPersistence();
  });

  testWidgets('selected recipient receives the entire cross-source basket', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
            _supplierB,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);
    cart.addProduct(_supplierBProduct);

    expect(cart.items, hasLength(2));

    await _pumpCartPage(tester, container);

    final checkoutButton = find.widgetWithText(FilledButton, 'إرسال الطلبية');

    expect(checkoutButton, findsOneWidget);

    await tester.tap(checkoutButton);
    await _waitForSupplierDialog(tester);

    final supplierACheckbox = find.widgetWithText(
      CheckboxListTile,
      _supplierA.name,
    );

    final supplierBCheckbox = find.widgetWithText(
      CheckboxListTile,
      _supplierB.name,
    );

    expect(supplierACheckbox, findsOneWidget);
    expect(supplierBCheckbox, findsOneWidget);

    // Recipient selection is explicit, not inferred from product sources.
    expect(tester.widget<CheckboxListTile>(supplierACheckbox).value, isFalse);
    expect(tester.widget<CheckboxListTile>(supplierBCheckbox).value, isFalse);

    // Select only Supplier A as the RFQ recipient.
    await tester.tap(supplierACheckbox);
    await tester.pump();

    await _confirmSupplierSelection(tester);
    await _submitReviewDialog(tester);
    await _waitForSubmission(tester, container, remoteDataSource);

    expect(remoteDataSource.requests, hasLength(1));

    final request = remoteDataSource.requests.single;

    // Routing authority: only Supplier A is a recipient.
    expect(request.supplierIds, <String>['supplier-a']);

    // Basket authority: both products are submitted unchanged.
    expect(request.items, hasLength(2));

    expect(request.items.map((item) => item.productId).toSet(), <String>{
      'product-a',
      'product-b',
    });

    // Product supplier remains catalog/source provenance.
    expect(request.items.map((item) => item.supplierId).toSet(), <String>{
      'supplier-a',
      'supplier-b',
    });

    final ordersState = container.read(ordersProvider).state;

    expect(ordersState.errorMessage, isNull, reason: ordersState.errorMessage);

    expect(ordersState.orders, hasLength(1));
    expect(ordersState.orders.single.items, hasLength(2));

    final persistedOrders = await container
        .read(ordersLocalDataSourceProvider)
        .getOrders();

    expect(persistedOrders, hasLength(1));
    expect(persistedOrders.single.items, hasLength(2));

    expect(
      persistedOrders.single.items.map((item) => item.productId).toSet(),
      <String>{'product-a', 'product-b'},
    );

    // The whole basket entered the RFQ, therefore the whole cart is cleared.
    expect(cart.isEmpty, isTrue);
    expect(cart.quantityOf(_supplierAProduct.id), 0);
    expect(cart.quantityOf(_supplierBProduct.id), 0);

    await _expectEmptyCartUi(tester);

    expect(find.byKey(const ValueKey('checkout-bar')), findsNothing);
  });

  testWidgets(
    'multiple selected recipients receive the same entire basket request',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final remoteDataSource = _FakeOrdersRemoteDataSource();

      final container = ProviderContainer(
        overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
          appDatabaseProvider.overrideWithValue(database),
          cartLocalDataSourceProvider.overrideWithValue(
            CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
          ),
          ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
          accountSessionFenceProvider.overrideWithValue(
            createLegacyOrderTestFence(),
          ),
          supplierDiscoveryRepositoryProvider.overrideWithValue(
            const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
              _supplierA,
              _supplierB,
            ]),
          ),
        ],
      );

      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final cart = container.read(cartProvider);

      cart.addProduct(_supplierAProduct);
      cart.addProduct(_supplierBProduct);

      await _pumpCartPage(tester, container);

      final checkoutButton = find.widgetWithText(FilledButton, 'إرسال الطلبية');

      await tester.tap(checkoutButton);
      await _waitForSupplierDialog(tester);

      final supplierACheckbox = find.widgetWithText(
        CheckboxListTile,
        _supplierA.name,
      );

      final supplierBCheckbox = find.widgetWithText(
        CheckboxListTile,
        _supplierB.name,
      );

      await tester.tap(supplierACheckbox);
      await tester.pump();

      await tester.tap(supplierBCheckbox);
      await tester.pump();

      expect(tester.widget<CheckboxListTile>(supplierACheckbox).value, isTrue);
      expect(tester.widget<CheckboxListTile>(supplierBCheckbox).value, isTrue);

      await _confirmSupplierSelection(tester);
      await _submitReviewDialog(tester);
      await _waitForSubmission(tester, container, remoteDataSource);

      expect(remoteDataSource.requests, hasLength(1));

      final request = remoteDataSource.requests.single;

      expect(request.supplierIds, <String>['supplier-a', 'supplier-b']);

      expect(request.items, hasLength(2));

      expect(request.items.map((item) => item.productId).toSet(), <String>{
        'product-a',
        'product-b',
      });

      expect(request.items.map((item) => item.supplierId).toSet(), <String>{
        'supplier-a',
        'supplier-b',
      });

      final persistedOrders = await container
          .read(ordersLocalDataSourceProvider)
          .getOrders();

      expect(persistedOrders, hasLength(1));
      expect(persistedOrders.single.items, hasLength(2));

      expect(cart.isEmpty, isTrue);

      await _expectEmptyCartUi(tester);
    },
  );
  testWidgets(
    'includes cart changes made while supplier discovery is pending',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final remoteDataSource = _FakeOrdersRemoteDataSource();
      final supplierRepository = _CompleterSupplierDiscoveryRepository();

      final container = ProviderContainer(
        overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
          appDatabaseProvider.overrideWithValue(database),
          cartLocalDataSourceProvider.overrideWithValue(
            CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
          ),
          ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
          accountSessionFenceProvider.overrideWithValue(
            createLegacyOrderTestFence(),
          ),
          supplierDiscoveryRepositoryProvider.overrideWithValue(
            supplierRepository,
          ),
        ],
      );

      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final cart = container.read(cartProvider);

      cart.addProduct(_supplierAProduct);

      await cart.ready;
      expect(cart.items, hasLength(1));

      await _pumpCartPage(tester, container);

      await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));

      await tester.pump();

      expect(
        container.read(supplierDiscoveryControllerProvider).state.isLoading,
        isTrue,
      );

      // Simulate adding another product while suppliers are loading.
      cart.addProduct(_supplierBProduct);

      expect(cart.quantityOf(_supplierBProduct.id), 1);

      supplierRepository.completer.complete(<SupplierCandidateEntity>[
        _supplierA,
      ]);

      await _waitForSupplierDialog(tester);

      final supplierCheckbox = find.widgetWithText(
        CheckboxListTile,
        _supplierA.name,
      );

      expect(supplierCheckbox, findsOneWidget);

      await tester.tap(supplierCheckbox);
      await tester.pump();

      await _confirmSupplierSelection(tester);
      await _submitReviewDialog(tester);
      await _waitForSubmission(tester, container, remoteDataSource);

      final submittedProductIds = remoteDataSource.requests.single.items
          .map((item) => item.productId)
          .toSet();

      expect(
        submittedProductIds,
        <String>{_supplierAProduct.id, _supplierBProduct.id},
        reason: 'The order must use the current cart after supplier loading.',
      );

      expect(cart.isEmpty, isTrue);
    },
  );

  testWidgets('submits order with general notes trimmed', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);

    final notesField = find.byType(TextFormField);
    expect(notesField, findsOneWidget);

    await tester.enterText(notesField, '  ملاحظة تجريبية بالعربية  ');
    await tester.pump();

    await _submitReviewDialog(tester);
    await _waitForSubmission(tester, container, remoteDataSource);

    expect(remoteDataSource.requests, hasLength(1));
    final request = remoteDataSource.requests.single;
    expect(request.notes, 'ملاحظة تجريبية بالعربية');
  });

  testWidgets('cancelling review dialog does not create order or clear cart', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);

    final cancelButton = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextButton),
    );
    expect(cancelButton, findsOneWidget);
    await tester.tap(cancelButton);
    await tester.pump();

    expect(remoteDataSource.requests, isEmpty);

    expect(cart.items, hasLength(1));
    expect(cart.quantityOf(_supplierAProduct.id), 1);
  });

  testWidgets('retains general notes when order submission fails', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSourceFailure();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);

    // إدخال ملاحظة عربية غير فارغة في حوار المراجعة
    final notesField = find.byType(TextFormField);
    expect(notesField, findsOneWidget);
    await tester.enterText(notesField, 'ملاحظة عند الفشل');
    await tester.pump();

    // تنفيذ الإرسال - سيfail لأن Remote Data Source يُحاكي فشل الخادم
    await _submitReviewDialog(tester);

    // انتظار انتهاء الإرسال (فشل) من خلال مراقبة تغيير حالة OrdersController
    var submissionFinished = false;
    for (var attempt = 0; attempt < 100 && !submissionFinished; attempt++) {
      final state = container.read(ordersProvider).state;
      if (remoteDataSource.requests.isNotEmpty && !state.isSubmitting) {
        submissionFinished = true;
        await tester.pump();
      } else {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    expect(
      submissionFinished,
      isTrue,
      reason: 'Order submission did not complete before timeout.',
    );

    // تحقق من عدم إنشاء طلب ناجح (محاولة واحدة فقط، لا إعادة إرسال تلقائية)
    expect(remoteDataSource.requests, hasLength(1));
    final ordersState = container.read(ordersProvider).state;
    expect(ordersState.orders, isEmpty);

    // تحقق من بقاء أصناف السلة دون حذف
    expect(cart.items, hasLength(1));
    expect(cart.quantityOf(_supplierAProduct.id), 1);

    // إعادة فتح حوار المراجعة بالنقر على إرسال الطلبية مرة أخرى
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);

    // تحقق من أن الملاحظة السابقة ما زالت موجودة في حقل الإدخال
    final notesFieldAgain = find.byType(TextFormField);
    expect(notesFieldAgain, findsOneWidget);
    final textField = tester.widget<TextFormField>(notesFieldAgain);
    expect(textField.controller?.text, 'ملاحظة عند الفشل');
  });

  testWidgets('does not submit order from switched cart during review dialog', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    final originalCartId = cart.activeCartId;

    await _pumpCartPage(tester, container);
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
    await _waitForSupplierDialog(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
    await tester.pump();
    await _confirmSupplierSelection(tester);

    // انتظار ظهور حوار المراجعة
    await _waitForReviewDialog(tester);

    // تبديل السلة أثناء ظهور حوار المراجعة
    await cart.createCartAndActivate(' Cart آخر');
    expect(cart.activeCartId, isNot(originalCartId));

    // إرسال حوار المراجعة - يجب ألا يُرسل الطلب من السلة القديمة
    await _submitReviewDialog(tester);
    await tester.pump();

    // تحقق من عدم إنشاء أي طلب
    expect(remoteDataSource.requests, isEmpty);

    // تحقق من أن معرف السلة تغير (تم التبديل فعلياً)
    expect(cart.activeCartId, isNot(originalCartId));
  });

  testWidgets(
    'does not submit order when session changes during review dialog',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final remoteDataSource = _FakeOrdersRemoteDataSource();

      final container = ProviderContainer(
        overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
          appDatabaseProvider.overrideWithValue(database),
          cartLocalDataSourceProvider.overrideWithValue(
            CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
          ),
          ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
          accountSessionFenceProvider.overrideWithValue(
            createAlwaysNewSessionFence(),
          ),
          supplierDiscoveryRepositoryProvider.overrideWithValue(
            const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
              _supplierA,
            ]),
          ),
        ],
      );

      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final cart = container.read(cartProvider);

      cart.addProduct(_supplierAProduct);

      await _pumpCartPage(tester, container);
      await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
      await _waitForSupplierDialog(tester);
      await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
      await tester.pump();
      await _confirmSupplierSelection(tester);

      // انتظار ظهور حوار المراجعة
      await _waitForReviewDialog(tester);

      // إرسال حوار المراجعة - السياج سيعيد جلسة جديدة في كل قراءة،
      // ما يؤدي إلى فشل ensureCurrent() ومنع الإرسال
      await _submitReviewDialog(tester);
      await tester.pump();

      // تحقق من عدم إنشاء أي طلب عبر المصدر البعيد
      expect(remoteDataSource.requests, isEmpty);

      // تحقق من بقاء أصناف السلة دون حذف
      expect(cart.items, hasLength(1));
      expect(cart.quantityOf(_supplierAProduct.id), 1);
    },
  );

  testWidgets(
    'blocks submission when account switches before review confirmation',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final remoteDataSource = _FakeOrdersRemoteDataSource();

      final sessionA = _makeSession(legacyOrderTestUserId);
      final sessionB = _makeSession('phase2-account-b');
      var currentSession = sessionA;
      final fence = AccountSessionFence(() => currentSession);

      final container = ProviderContainer(
        overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
          appDatabaseProvider.overrideWithValue(database),
          cartLocalDataSourceProvider.overrideWithValue(
            CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
          ),
          ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
          accountSessionFenceProvider.overrideWithValue(fence),
          supplierDiscoveryRepositoryProvider.overrideWithValue(
            const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
              _supplierA,
            ]),
          ),
        ],
      );

      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final cart = container.read(cartProvider);
      cart.addProduct(_supplierAProduct);

      await _pumpCartPage(tester, container);

      final leaseA = fence.capture();
      expect(leaseA.isCurrent, isTrue);
      expect(leaseA.ownerUserId, sessionA.user.id);
      expect(sessionA.user.id, isNot(sessionB.user.id));

      await tester.tap(find.widgetWithText(FilledButton, 'إرسال الطلبية'));
      await _waitForSupplierDialog(tester);
      await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
      await tester.pump();
      await _confirmSupplierSelection(tester);
      await _waitForReviewDialog(tester);

      final notesField = find.byType(TextFormField);
      expect(notesField, findsOneWidget);

      await tester.enterText(notesField, 'Private note for account A');
      await tester.pump();

      expect(find.text('Private note for account A'), findsOneWidget);
      expect(leaseA.isCurrent, isTrue);

      // Switch only after the review dialog is visible.
      currentSession = sessionB;
      await tester.pump();

      expect(leaseA.isCurrent, isFalse);

      final leaseB = fence.capture();
      expect(leaseB.ownerUserId, sessionB.user.id);
      expect(leaseB.isCurrent, isTrue);

      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        await _submitReviewDialog(tester);
      }

      await tester.pumpAndSettle();

      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (!container.read(ordersProvider).state.isSubmitting) {
          break;
        }
      }

      expect(container.read(ordersProvider).state.isSubmitting, isFalse);
      expect(leaseB.isCurrent, isTrue);
      expect(find.byType(AlertDialog), findsNothing);

      final localOrders = await database.select(database.orderRecords).get();
      final outbox = await database.select(database.syncOperations).get();

      expect(
        <String, int>{
          'remote': remoteDataSource.requests.length,
          'local': localOrders.length,
          'outbox': outbox.length,
        },
        <String, int>{'remote': 0, 'local': 0, 'outbox': 0},
        reason: 'Account switch must not create or send the old order.',
      );

      expect(cart.items, hasLength(1));
      expect(cart.quantityOf(_supplierAProduct.id), 1);
    },
  );

  testWidgets('isolates failed order notes between account sessions', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _FakeOrdersRemoteDataSourceFailure();

    final sessionA = _makeSession(legacyOrderTestUserId);
    final sessionB = _makeSession('phase2-account-b');
    var currentSession = sessionA;
    final fence = AccountSessionFence(() => currentSession);

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(fence),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);
    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);

    const privateNote = 'Private draft for account A only';

    final leaseA = fence.capture();
    expect(leaseA.isCurrent, isTrue);

    await _openReview(tester);

    await tester.enterText(find.byType(TextFormField), privateNote);
    await tester.pump();
    expect(_readNotes(tester), privateNote);

    await _submitReviewDialog(tester);

    var finished = false;

    for (var attempt = 0; attempt < 100; attempt++) {
      final state = container.read(ordersProvider).state;
      if (remoteDataSource.requests.isNotEmpty && !state.isSubmitting) {
        finished = true;
        break;
      }
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(finished, isTrue);
    await tester.pumpAndSettle();

    expect(remoteDataSource.requests, hasLength(1));
    expect(container.read(ordersProvider).state.orders, isEmpty);
    expect(cart.items, hasLength(1));

    // Verify that account A can recover its own failed draft.
    await _openReview(tester);

    final restoredForA = _readNotes(tester);
    expect(restoredForA, privateNote);

    // Close without submitting another request.
    final dialogContext = tester.element(find.byType(AlertDialog));
    Navigator.of(dialogContext).pop();
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(remoteDataSource.requests, hasLength(1));

    // Change the authenticated session while keeping the same container.
    currentSession = sessionB;
    await tester.pump();

    expect(leaseA.isCurrent, isFalse);

    final leaseB = fence.capture();
    expect(leaseB.isCurrent, isTrue);
    expect(leaseB.ownerUserId, sessionB.user.id);
    expect(sessionA.user.id, isNot(sessionB.user.id));

    await _openReview(tester);

    final notesForB = _readNotes(tester);

    expect(
      notesForB,
      isEmpty,
      reason: 'Account B must not see account A failed submission notes.',
    );

    expect(remoteDataSource.requests, hasLength(1));
    expect(leaseB.isCurrent, isTrue);
  });

  testWidgets('isolates failed order notes between carts of the same account', (
    WidgetTester tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final remoteDataSource = _RetryOrdersRemoteDataSource();

    final container = ProviderContainer(
      overrides: [
          businessUseCaseProvider.overrideWithValue(BusinessUseCase(_FakeBusinessRepository())),
        appDatabaseProvider.overrideWithValue(database),
        cartLocalDataSourceProvider.overrideWithValue(
          CartLocalDataSource(database, ownerUserId: legacyOrderTestUserId),
        ),
        ordersRemoteDataSourceProvider.overrideWithValue(remoteDataSource),
        accountSessionFenceProvider.overrideWithValue(
          createLegacyOrderTestFence(),
        ),
        supplierDiscoveryRepositoryProvider.overrideWithValue(
          const _FakeSupplierDiscoveryRepository(<SupplierCandidateEntity>[
            _supplierA,
          ]),
        ),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final cart = container.read(cartProvider);

    cart.addProduct(_supplierAProduct);

    await _pumpCartPage(tester, container);

    Future<void> closeReview() async {
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      Navigator.of(tester.element(dialog)).pop();
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    }

    Future<void> failSubmission(String note, int expectedCount) async {
      await tester.enterText(find.byType(TextFormField), note);
      await tester.pump();
      expect(_readNotes(tester), note);

      await _submitReviewDialog(tester);

      var finished = false;

      for (var attempt = 0; attempt < 100; attempt++) {
        final state = container.read(ordersProvider).state;

        if (remoteDataSource.requests.length == expectedCount &&
            !state.isSubmitting) {
          finished = true;
          break;
        }

        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(finished, isTrue);
      await tester.pumpAndSettle();

      expect(remoteDataSource.requests, hasLength(expectedCount));
      expect(remoteDataSource.requests.last.notes, note);
      expect(cart.items, hasLength(1));
      expect(find.byType(AlertDialog), findsNothing);
    }

    const firstNote = 'Private draft for cart one';
    const secondNote = 'Private draft for cart two';

    await cart.ready;

    final firstCartId = cart.activeCartId;
    expect(firstCartId, isNotNull);

    // Save the first cart draft after a failed submission.
    await _openReview(tester);
    expect(_readNotes(tester), isEmpty);
    await failSubmission(firstNote, 1);

    // Create another cart within the same account.
    final secondCart = await cart.createCartAndActivate('Second cart');

    expect(secondCart.id, isNot(firstCartId));
    expect(cart.activeCartId, secondCart.id);
    expect(cart.isSwitching, isFalse);

    cart.addProduct(_supplierAProduct);
    await tester.pumpAndSettle();

    expect(cart.items, hasLength(1));

    // The second cart must not inherit the first draft.
    await _openReview(tester);

    expect(
      _readNotes(tester),
      isEmpty,
      reason: 'The second cart must not inherit the first cart draft.',
    );

    await failSubmission(secondNote, 2);

    // Recover the original draft from the first cart.
    await cart.switchToCart(firstCartId!);
    await tester.pumpAndSettle();

    expect(cart.activeCartId, firstCartId);
    expect(cart.isSwitching, isFalse);
    expect(cart.items, hasLength(1));

    await _openReview(tester);

    expect(_readNotes(tester), firstNote);
    expect(_readNotes(tester), isNot(secondNote));

    await closeReview();

    // Recover the second cart's independent draft.
    await cart.switchToCart(secondCart.id);
    await tester.pumpAndSettle();

    expect(cart.activeCartId, secondCart.id);
    expect(cart.isSwitching, isFalse);
    expect(cart.items, hasLength(1));

    await _openReview(tester);

    expect(_readNotes(tester), secondNote);
    expect(_readNotes(tester), isNot(firstNote));
    expect(remoteDataSource.requests, hasLength(2));

    // Retry the second cart successfully without changing its draft.
    remoteDataSource.allowSuccess = true;

    await _submitReviewDialog(tester);

    var successFinished = false;

    for (var attempt = 0; attempt < 100; attempt++) {
      final state = container.read(ordersProvider).state;

      if (remoteDataSource.requests.length == 3 &&
          !state.isSubmitting &&
          cart.items.isEmpty) {
        successFinished = true;
        break;
      }

      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(successFinished, isTrue);
    await tester.pumpAndSettle();

    expect(remoteDataSource.requests, hasLength(3));
    expect(remoteDataSource.requests.last.notes, secondNote);
    expect(cart.activeCartId, secondCart.id);
    expect(cart.items, isEmpty);

    // A new order in the same cart must start without the old draft.
    cart.addProduct(_supplierAProduct);
    await tester.pumpAndSettle();

    await _openReview(tester);

    expect(
      _readNotes(tester),
      isEmpty,
      reason: 'Successful submission must remove its own draft.',
    );

    await closeReview();

    // Success in cart two must not delete cart one's draft.
    await cart.switchToCart(firstCartId);
    await tester.pumpAndSettle();

    expect(cart.activeCartId, firstCartId);
    expect(cart.items, hasLength(1));

    await _openReview(tester);

    expect(_readNotes(tester), firstNote);
    expect(remoteDataSource.requests, hasLength(3));

    await closeReview();
  });
}

AuthSessionEntity _makeSession(String id) {
  return AuthSessionEntity(
    user: AuthUserEntity(
      id: id,
      username: 'user-$id',
      displayName: 'Test $id',
      status: 'active',
      lastLoginAt: null,
      contacts: const <AuthContactEntity>[],
    ),
  );
}

Future<void> _openReview(WidgetTester tester) async {
  await tester.pumpAndSettle();

  // Allow the failure SnackBar to expire before tapping again.
  for (var attempt = 0; attempt < 60; attempt++) {
    if (find.byType(SnackBar).evaluate().isEmpty) {
      break;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pumpAndSettle();

  expect(
    find.byType(SnackBar),
    findsNothing,
    reason: 'Failure SnackBar is still covering the cart.',
  );

  final submitButton = find.widgetWithText(FilledButton, 'إرسال الطلبية');

  expect(submitButton, findsOneWidget);
  expect(
    submitButton.hitTestable(),
    findsOneWidget,
    reason: 'The cart submission button must be reachable.',
  );

  await tester.tap(submitButton);
  await _waitForSupplierDialog(tester);
  await tester.tap(find.widgetWithText(CheckboxListTile, _supplierA.name));
  await tester.pump();
  await _confirmSupplierSelection(tester);
  await _waitForReviewDialog(tester);
  await tester.pumpAndSettle();
  expect(find.byType(TextFormField), findsOneWidget);
}

String _readNotes(WidgetTester tester) {
  final field = tester.widget<TextFormField>(find.byType(TextFormField));
  expect(field.controller, isNotNull);
  return field.controller!.text;
}

Future<void> _pumpCartPage(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CartPage()),
    ),
  );

  await tester.pump();
}

Future<void> _waitForSupplierDialog(WidgetTester tester) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      return;
    }

    await tester.pump(const Duration(milliseconds: 20));
  }

  fail('Supplier selection dialog did not appear before timeout.');
}

/// ينتظر اكتمال الإرسال بعد تأكيد الموردين.
Future<void> _waitForSubmission(
  WidgetTester tester,
  ProviderContainer container,
  _FakeOrdersRemoteDataSource remoteDataSource,
) async {
  var requestStarted = false;

  for (var attempt = 0; attempt < 100; attempt++) {
    if (remoteDataSource.requests.isNotEmpty) {
      requestStarted = true;
    }

    final state = container.read(ordersProvider).state;

    if (requestStarted && !state.isSubmitting) {
      await tester.pump();
      return;
    }

    await tester.pump(const Duration(milliseconds: 50));
  }

  fail('Order submission did not complete before timeout.');
}

/// يرسل حوار مراجعة الطلبية بملاحظات فارغة (بما أن الاختبارات الحالية
/// لا تملأ ملاحظات). يُستدعى بين تأكيد الموردين وانتظار الإرسال.
Future<void> _submitReviewDialog(WidgetTester tester) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    final dialogFinder = find.byType(AlertDialog);
    if (dialogFinder.evaluate().isNotEmpty) {
      final submitButton = find.descendant(
        of: dialogFinder,
        matching: find.byType(FilledButton),
      );
      if (submitButton.evaluate().isNotEmpty) {
        await tester.tap(submitButton);
        await tester.pump(const Duration(milliseconds: 20));
        return;
      }
    }

    await tester.pump(const Duration(milliseconds: 20));
  }

  fail('Order submission review dialog did not appear before timeout.');
}

Future<void> _confirmSupplierSelection(WidgetTester tester) async {
  final dialog = find.byType(AlertDialog);

  expect(dialog, findsOneWidget);

  final submitButton = find.descendant(
    of: dialog,
    matching: find.byType(FilledButton),
  );

  expect(submitButton, findsOneWidget);

  await tester.tap(submitButton);
  await tester.pump();
}

Future<void> _expectEmptyCartUi(WidgetTester tester) async {
  await tester.pump();

  expect(find.byKey(const ValueKey('empty-cart')), findsOneWidget);

  await tester.pump(const Duration(milliseconds: 400));

  expect(find.byKey(const ValueKey('cart-content')), findsNothing);
}

/// ينتظر ظهور حوار مراجعة الطلبية (بدون إرساله).
/// يُستخدم بين تأكيد الموردين وإرسال حوار المراجعة.
Future<void> _waitForReviewDialog(WidgetTester tester) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 20));
  }
  fail('Review dialog did not appear before timeout.');
}

/// سياج جلسة يُعيد كائن جلسة جديد في كل قراءة.
/// يؤدي إلى فشل ensureCurrent() بعد أي حد async، ما يمنع الإرسال
/// عند تغيير سياق الحساب أثناء عرض حوار المراجعة.
AccountSessionFence createAlwaysNewSessionFence() {
  return AccountSessionFence(() {
    return AuthSessionEntity(
      user: AuthUserEntity(
        id: 'dynamic-account-${DateTime.now().millisecondsSinceEpoch}',
        username: 'dynamic-user',
        displayName: 'Dynamic Test User',
        status: 'active',
        lastLoginAt: null,
        contacts: const <AuthContactEntity>[],
      ),
    );
  });
}

final class _FakeSupplierDiscoveryRepository
    implements SupplierDiscoveryRepository {
  const _FakeSupplierDiscoveryRepository(this.suppliers);

  final List<SupplierCandidateEntity> suppliers;

  @override
  Future<List<SupplierCandidateEntity>> getSuppliers() async {
    return suppliers;
  }
}

final class _CompleterSupplierDiscoveryRepository
    implements SupplierDiscoveryRepository {
  final Completer<List<SupplierCandidateEntity>> completer =
      Completer<List<SupplierCandidateEntity>>();

  @override
  Future<List<SupplierCandidateEntity>> getSuppliers() {
    return completer.future;
  }
}

/// Simulates failed submissions followed by a successful retry.
final class _RetryOrdersRemoteDataSource extends _FakeOrdersRemoteDataSource {
  bool allowSuccess = false;

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    if (!allowSuccess) {
      requests.add(request);
      throw Exception('Simulated order submission failure');
    }

    return super.createOrder(request);
  }
}

final class _FakeOrdersRemoteDataSource implements OrdersDataSource {
  _FakeOrdersRemoteDataSource([this._responseGate]);

  final Completer<void>? _responseGate;
  final List<CreateOrderModel> requests = <CreateOrderModel>[];

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    requests.add(request);
    final responseGate = _responseGate;
    if (responseGate != null) {
      await responseGate.future;
    }

    return OrderModel(
      id: 'server-order-${requests.length}',
      status: 'pending',
      items: request.items,
      createdAt: DateTime.utc(2026, 8, 24, 12),
      notes: request.notes,
    );
  }

  @override
  Future<List<OrderModel>> getOrders() {
    throw UnsupportedError('GET orders is not used by this test.');
  }
}

/// محاكاة لمصدر البيانات البعيد يُحاكي فشل إنشاء الطلب من الخادم.
/// يستخدم لاختبار احتفاظ الملاحظة عند فشل الإرسال.
final class _FakeOrdersRemoteDataSourceFailure implements OrdersDataSource {
  final List<CreateOrderModel> requests = <CreateOrderModel>[];

  @override
  Future<OrderModel> createOrder(CreateOrderModel request) async {
    requests.add(request);
    throw Exception('فشل إنشاء الطلب من الخادم');
  }

  @override
  Future<List<OrderModel>> getOrders() {
    throw UnsupportedError('GET orders is not used by this test.');
  }
}

class _FakeBusinessRepository implements BusinessRepository {
  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => const [
        BusinessEntity(
          id: 'buyer-biz-1',
          name: 'Test Buyer Business',
          roleCodes: ['owner'],
        ),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}