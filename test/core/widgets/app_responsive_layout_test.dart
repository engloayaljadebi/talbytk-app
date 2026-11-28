import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';
import 'package:talbytk/features/navigation/presentation/widgets/home_bottom_navigation.dart';

Widget _narrowApp(Widget child, {double width = 180, double height = 500}) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2.0)),
      child: child!,
    ),
    home: Scaffold(
      body: Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('long RTL button label wraps and preserves the callback', (
    tester,
  ) async {
    const label = 'تأكيد الطلب وإرسال جميع الأصناف إلى المورد';
    var pressed = 0;
    await tester.pumpWidget(
      _narrowApp(
        Center(
          child: AppButton(
            label: label,
            leadingIcon: Icons.check,
            trailingIcon: Icons.send,
            size: AppButtonSize.large,
            onPressed: () => pressed++,
          ),
        ),
        width: 240,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byIcon(Icons.check)).dx,
      greaterThan(tester.getCenter(find.text(label)).dx),
    );
    await tester.tap(find.text(label));
    expect(pressed, 1);
  });

  testWidgets('loading label wraps and keeps action disabled', (tester) async {
    await tester.pumpWidget(
      _narrowApp(
        Center(
          child: AppButton(
            label: 'حفظ',
            isLoading: true,
            loadingLabel: 'جار حفظ بيانات الطلب وإرسالها إلى المورد',
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('long RTL badge label fits the available width', (tester) async {
    const label = 'بانتظار اعتماد رد المورد على الطلب';
    await tester.pumpWidget(
      _narrowApp(
        const Center(
          child: AppStatusBadge(label: label, icon: Icons.schedule),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AppStatusBadge)).width,
      lessThanOrEqualTo(180),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.schedule)).dx,
      greaterThan(tester.getCenter(find.text(label)).dx),
    );
  });

  testWidgets('empty state scrolls to its action in a short viewport', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      _narrowApp(
        AppEmptyState(
          title: 'لا توجد منتجات متاحة حاليا',
          message: 'يمكنك إضافة منتجات جديدة ثم العودة إلى هذه الصفحة.',
          actionLabel: 'إضافة منتج',
          onAction: () => pressed = true,
        ),
        width: 280,
        height: 180,
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('إضافة منتج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة منتج'));
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation keeps 62 logical pixels in narrow RTL layout', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      _narrowApp(
        Center(
          child: HomeBottomNavigation(
            currentIndex: 0,
            ordersBadgeCount: 120,
            onDestinationSelected: (index) => selected = index,
          ),
        ),
        width: 290,
      ),
    );
    final navigation = find.byKey(HomeBottomNavigation.navigationContainerKey);
    expect(tester.getSize(navigation).height, 62);
    expect(find.text('99+'), findsOneWidget);
    expect(
      tester.getCenter(find.text('الرئيسية')).dx,
      greaterThan(tester.getCenter(find.text('الحساب')).dx),
    );
    await tester.tap(find.text('الطلبات'));
    expect(selected, 3);
    expect(tester.takeException(), isNull);
  });
}
