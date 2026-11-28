import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/features/navigation/presentation/widgets/home_bottom_navigation.dart';

void main() {
  testWidgets('keeps the existing navigation size and rounded geometry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: HomeBottomNavigation(
            currentIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );

    final navigationFinder = find.byKey(
      HomeBottomNavigation.navigationContainerKey,
    );
    final navigation = tester.widget<Container>(navigationFinder);
    final decoration = navigation.decoration! as BoxDecoration;

    expect(tester.getSize(navigationFinder).height, 62);
    expect(
      decoration.borderRadius,
      BorderRadius.circular(AppRadius.navigation),
    );
    expect(decoration.color, AppColors.navigationBackground);
    expect(decoration.border, isNull);
    expect(decoration.boxShadow, AppShadows.navigation);
  });
}
