import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/widgets/app_button.dart';
import 'package:talbytk/features/auth/presentation/widgets/auth_surface.dart';

void main() {
  group('Auth design contract', () {
    testWidgets('auth primary action uses the shared button component', (
      tester,
    ) async {
      var pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AuthPrimaryButton(
                label: 'تسجيل الدخول',
                busy: false,
                onPressed: () => pressed = true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AppButton), findsOneWidget);
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('auth surface keeps input outlines hidden until focus', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AuthSurface(
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: TextField(),
            ),
          ),
        ),
      );

      final fieldContext = tester.element(find.byType(TextField));
      final inputTheme = Theme.of(fieldContext).inputDecorationTheme;
      final colors = Theme.of(fieldContext).colorScheme;

      expect(inputTheme.border?.borderSide.style, BorderStyle.none);
      expect(inputTheme.focusedBorder?.borderSide.color, colors.primary);
    });
  });
}
