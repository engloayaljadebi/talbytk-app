import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/features/home/presentation/widgets/banner_slider.dart';

void main() {
  for (final width in <double>[320, 360, 840]) {
    testWidgets('banner fits RTL at width $width and text scale 2', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var openedProducts = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: BannerSlider(
                onExploreProducts: () => openedProducts = true,
              ),
            ),
          ),
        ),
      );

      final page = find.byKey(const ValueKey('home-ad-page-view'));
      expect(Directionality.of(tester.element(page)), TextDirection.rtl);
      expect(tester.getSize(page).height, greaterThanOrEqualTo(142));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('استكشف المنتجات'));
      await tester.pump();
      expect(openedProducts, isTrue);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('وقتك اثمن '), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 4400));
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        find.byKey(
          const ValueKey(
            'https://yemenmobile.com.ye/uploads/images/202410/image_753x_67183ca456e19.webp',
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
