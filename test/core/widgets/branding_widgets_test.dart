import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/widgets/app_loading_state.dart';
import 'package:talbytk/core/widgets/branding/talbytk_brand_splash.dart';
import 'package:talbytk/core/widgets/branding/talbytk_logo_loader.dart';
import 'package:talbytk/core/widgets/branding/talbytk_notification_bell.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('TalbytkBrandSplash renders status message and completes', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      wrap(
        TalbytkBrandSplash(
          statusMessage: 'جارٍ التحقق من الجلسة...',
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.text('جارٍ التحقق من الجلسة...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    expect(completed, isTrue);
  });

  testWidgets('TalbytkBrandSplash respects disableAnimations', (tester) async {
    var completed = false;
    await tester.pumpWidget(
      wrap(
        TalbytkBrandSplash(onCompleted: () => completed = true),
        disableAnimations: true,
      ),
    );
    expect(completed, isTrue);
  });

  testWidgets('AppLoadingState uses TalbytkLogoLoader in both modes', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const AppLoadingState(message: 'تحميل...')));
    expect(find.byType(TalbytkLogoLoader), findsOneWidget);
    expect(find.text('تحميل...'), findsOneWidget);

    await tester.pumpWidget(wrap(const AppLoadingState(compact: true)));
    expect(find.byType(TalbytkLogoLoader), findsOneWidget);
  });

  testWidgets('TalbytkNotificationBell shows badge and rings on increment', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      wrap(
        TalbytkNotificationBell(
          unreadCount: 0,
          onPressed: () => pressed = true,
        ),
      ),
    );
    expect(find.text('1'), findsNothing);

    await tester.pumpWidget(
      wrap(
        TalbytkNotificationBell(
          unreadCount: 3,
          onPressed: () => pressed = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    expect(pressed, isTrue);

    await tester.pumpWidget(
      wrap(const TalbytkNotificationBell(unreadCount: 150)),
    );
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('TalbytkNotificationBell disables button when onPressed is null', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const TalbytkNotificationBell(unreadCount: 0)),
    );

    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.onPressed, isNull);
  });
}
