import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_shimmer.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_card_skeleton.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_card_surface.dart';

void main() {
  testWidgets('sent skeleton group has one shimmer and the requested cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: OrderCardsSkeleton.sent(cardCount: 2)),
      ),
    );

    expect(find.byType(SkeletonShimmer), findsOneWidget);
    expect(find.byType(OrderCardSurface), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey('sent-order-cards-skeleton')),
      findsOneWidget,
    );
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('sent-order-cards-skeleton'))),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('received skeleton group includes its heading and one shimmer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: OrderCardsSkeleton.received(cardCount: 2)),
      ),
    );

    expect(find.byType(SkeletonShimmer), findsOneWidget);
    expect(find.byType(OrderCardSurface), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey('received-order-cards-skeleton')),
      findsOneWidget,
    );
    expect(
      Directionality.of(
        tester.element(
          find.byKey(const ValueKey('received-order-cards-skeleton')),
        ),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('order skeletons fit a ${width.toInt()}px viewport', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: OrderCardsSkeleton.sent(cardCount: 1)),
        ),
      );

      final sentCardSize = tester.getSize(find.byType(OrderCardSurface));
      expect(sentCardSize.width, lessThanOrEqualTo(680));
      expect(sentCardSize.width, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: OrderCardsSkeleton.received(cardCount: 1)),
        ),
      );

      final receivedCardSize = tester.getSize(find.byType(OrderCardSurface));
      expect(receivedCardSize.width, lessThanOrEqualTo(680));
      expect(receivedCardSize.width, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull);
    });
  }
}
