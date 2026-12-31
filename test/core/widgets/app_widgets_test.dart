import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';
import 'package:talbytk/core/widgets/branding/talbytk_logo_loader.dart';

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppCard', () {
    testWidgets('renders its content and forwards taps', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _testApp(
          AppCard(
            onTap: () => tapped = true,
            child: const Text('Card content'),
          ),
        ),
      );

      expect(find.text('Card content'), findsOneWidget);
      await tester.tap(find.text('Card content'));
      expect(tapped, isTrue);
    });
  });

  group('AppButton', () {
    testWidgets('invokes the supplied callback', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _testApp(AppButton(label: 'Continue', onPressed: () => presses++)),
      );

      await tester.tap(find.text('Continue'));
      expect(presses, 1);
    });

    testWidgets('shows progress and disables the action while loading', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _testApp(
          AppButton(
            label: 'Save',
            onPressed: () => presses++,
            isLoading: true,
            loadingLabel: 'Saving...',
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Saving...'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(presses, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('forwards entered text to onChanged', (tester) async {
      String? value;
      await tester.pumpWidget(
        _testApp(
          AppTextField(
            hintText: 'Business name',
            onChanged: (next) => value = next,
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Talbytk');
      expect(value, 'Talbytk');
    });

    testWidgets('forwards multiline label alignment to the field decoration', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          const AppTextField(
            labelText: 'Description',
            minLines: 2,
            maxLines: 4,
            alignLabelWithHint: true,
          ),
        ),
      );

      final decorator = tester.widget<InputDecorator>(
        find.descendant(
          of: find.byType(TextFormField),
          matching: find.byType(InputDecorator),
        ),
      );

      expect(decorator.decoration.alignLabelWithHint, isTrue);
    });
  });

  group('AppDialog', () {
    testWidgets('uses the shared dialog component', (tester) async {
      await tester.pumpWidget(
        _testApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => AppDialog.show<void>(
                context: context,
                builder: (_) => const AppDialog(
                  title: Text('Confirmation'),
                  content: Text('Dialog content'),
                ),
              ),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmation'), findsOneWidget);
      expect(find.text('Dialog content'), findsOneWidget);
    });
  });

  group('AppBottomSheet', () {
    testWidgets('opens content inside the shared sheet frame', (tester) async {
      await tester.pumpWidget(
        _testApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => AppBottomSheet.show<void>(
                context: context,
                builder: (_) => const Text('Sheet content'),
              ),
              child: const Text('Open sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet content'), findsOneWidget);
      expect(find.byType(AppBottomSheet), findsOneWidget);
    });
  });

  group('AppStatusBadge', () {
    testWidgets('renders its semantic label', (tester) async {
      await tester.pumpWidget(
        _testApp(
          const AppStatusBadge(
            label: 'Completed',
            tone: AppStatusTone.success,
            icon: Icons.check_circle_outline,
          ),
        ),
      );

      expect(find.text('Completed'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });
  });

  group('AppEmptyState', () {
    testWidgets('renders an optional action', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        _testApp(
          AppEmptyState(
            title: 'No products',
            message: 'Add your first product.',
            actionLabel: 'Add product',
            onAction: () => pressed = true,
          ),
        ),
      );

      await tester.tap(find.text('Add product'));
      expect(pressed, isTrue);
    });

    testWidgets('supports a title without a supporting message', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(const AppEmptyState(title: 'No products')),
      );

      expect(find.text('No products'), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
    });
  });

  group('AppLoadingState', () {
    testWidgets('renders progress and its message', (tester) async {
      await tester.pumpWidget(
        _testApp(const AppLoadingState(message: 'Loading products')),
      );

      expect(find.byType(TalbytkLogoLoader), findsOneWidget);
      expect(find.text('Loading products'), findsOneWidget);
    });
  });
}
