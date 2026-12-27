import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_block.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_colors.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_shimmer.dart';
import 'package:talbytk/features/cart/presentation/controllers/cart_controller.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/products/domain/entities/products_entity.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card_skeleton.dart';
import 'package:talbytk/features/products/presentation/widgets/product_grid.dart';

void main() {
  testWidgets('skeleton block honors its geometry and theme colors', (
    tester,
  ) async {
    const radius = BorderRadius.all(Radius.circular(17));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: SkeletonBlock(
              key: ValueKey<String>('test-skeleton-block'),
              width: 120,
              height: 24,
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );

    final block = find.byKey(const ValueKey<String>('test-skeleton-block'));
    expect(tester.getSize(block), const Size(120, 24));

    final decoration = tester.widget<DecoratedBox>(
      find.descendant(of: block, matching: find.byType(DecoratedBox)),
    );
    final shape = decoration.decoration as BoxDecoration;
    final colors = AppTheme.light.colorScheme;

    expect(shape.borderRadius, radius);
    expect(shape.color, SkeletonColors.baseColor(colors));
  });

  testWidgets('product card skeleton preserves its supplied dimensions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: ProductCardSkeleton(width: 180, height: 264, animate: false),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(ProductCardSkeleton)),
      const Size(180, 264),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('product card skeleton matches loaded card list geometry', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [cartProvider.overrideWith((ref) => CartController())],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ListView(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: 180,
                    child: ProductCard(
                      key: const ValueKey<String>('loaded-product-card'),
                      product: _product,
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: 180,
                    child: ProductCardSkeleton(
                      key: const ValueKey<String>('skeleton-product-card'),
                      animate: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final loadedHeight = tester
        .getSize(find.byKey(const ValueKey<String>('loaded-product-card')))
        .height;
    final skeletonHeight = tester
        .getSize(find.byKey(const ValueKey<String>('skeleton-product-card')))
        .height;

    final skeletonBlocks = find.byType(SkeletonBlock);
    expect(
      tester.getSize(skeletonBlocks.at(2)).height,
      closeTo(tester.getSize(find.text(_product.supplierGovernorate!)).height, 0.01),
    );
    expect(
      tester.getSize(skeletonBlocks.at(3)).height,
      closeTo(tester.getSize(find.text(_product.name)).height, 0.01),
    );
    expect(
      tester.getSize(skeletonBlocks.at(4)).height,
      closeTo(tester.getSize(find.text(_product.brand)).height, 0.01),
    );
    expect(
      tester.getSize(skeletonBlocks.at(5)).height,
      closeTo(tester.getSize(find.text('4500 ريال')).height, 0.01),
    );
    expect(skeletonHeight, closeTo(loadedHeight, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('product grid skeleton uses responsive RTL grid geometry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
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
          body: ProductGridSkeleton(itemCount: 6, animate: false),
        ),
      ),
    );

    final gridFinder = find.byKey(
      const ValueKey<String>('product-grid-skeleton'),
    );
    final grid = tester.widget<GridView>(gridFinder);
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

    expect(delegate.crossAxisCount, ProductGrid.crossAxisCountFor(900));
    expect(
      delegate.mainAxisExtent,
      ProductGrid.cardHeightFor(900, textScaleFactor: 2),
    );
    expect(Directionality.of(tester.element(gridFinder)), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('product list skeleton retains the list layout and count', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProductListSkeleton(itemCount: 3, animate: false)),
      ),
    );

    final listFinder = find.byKey(
      const ValueKey<String>('product-list-skeleton'),
    );
    final list = tester.widget<ListView>(listFinder);

    expect(list.childrenDelegate.estimatedChildCount, 5);
    expect(find.byType(SkeletonShimmer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion stops the shimmer ticker', (tester) async {
    var disableAnimations = false;
    late StateSetter updateHarness;
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            updateHarness = setState;
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: disableAnimations),
              child: const Scaffold(
                body: SkeletonShimmer(
                  semanticsLabel: 'تحميل المنتجات',
                  child: SkeletonBlock(width: 80, height: 12),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(find.bySemanticsLabel('تحميل المنتجات'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    updateHarness(() {
      disableAnimations = true;
    });
    await tester.pump();

    expect(tester.binding.transientCallbackCount, 0);

    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0);
    semantics.dispose();
  });

  testWidgets('non-animated shimmer group schedules no ticker', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SkeletonShimmer(
            animate: false,
            child: SkeletonBlock(width: 80, height: 12),
          ),
        ),
      ),
    );

    expect(tester.binding.transientCallbackCount, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('custom block color is preserved by animated modulation', (
    tester,
  ) async {
    const color = Color(0xFF4080C0);
    const blockKey = ValueKey<String>('skeleton-color-block');

    Widget buildHarness({required bool animate}) {
      return MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SkeletonShimmer(
            animate: animate,
            child: const SkeletonBlock(
              key: blockKey,
              width: 100,
              height: 100,
              color: color,
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildHarness(animate: false));
    final block = find.byKey(blockKey);
    final decoration = find.descendant(
      of: block,
      matching: find.byType(DecoratedBox),
    );
    expect(
      (tester.widget<DecoratedBox>(decoration).decoration as BoxDecoration)
          .color,
      color,
    );

    await tester.pumpWidget(buildHarness(animate: true));
    await tester.pump();

    expect(
      (tester.widget<DecoratedBox>(decoration).decoration as BoxDecoration)
          .color,
      color,
    );
    expect(
      tester.widget<ShaderMask>(find.byType(ShaderMask)).blendMode,
      BlendMode.modulate,
    );
  });

  testWidgets('nested shimmer wrappers are rejected in debug builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SkeletonShimmer(
            child: SkeletonShimmer(child: SkeletonBlock(width: 80, height: 12)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isA<AssertionError>());
  });
}

const _product = ProductEntity(
  id: 'geometry-product',
  supplierId: 'supplier-1',
  supplierName: 'مورد الأجهزة',
  supplierGovernorate: 'صنعاء',
  name: 'شاحن سريع',
  price: 4500,
  imageUrl: '',
  category: 'شواحن',
  brand: 'Brand',
  isAvailable: true,
);
