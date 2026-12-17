import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_shimmer.dart';
import 'package:talbytk/features/stores/presentation/widgets/store_card_skeleton.dart';

void main() {
  testWidgets('a repeated store group uses one shared shimmer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: StoreCardsSkeleton(itemCount: 2)),
      ),
    );

    expect(find.byType(SkeletonShimmer), findsOneWidget);
    expect(find.byType(StoreCardSkeleton), findsNWidgets(2));
    expect(find.byType(AppCard), findsNWidgets(2));
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('stores-list-skeleton'))),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('store rows fit a ${width.toInt()}px viewport', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: StoreCardsSkeleton(itemCount: 1)),
        ),
      );

      final cardSize = tester.getSize(find.byType(AppCard));
      expect(cardSize.width, lessThan(width));
      expect(cardSize.height, greaterThanOrEqualTo(78));
      expect(tester.takeException(), isNull);
    });
  }
}
