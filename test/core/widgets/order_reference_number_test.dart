import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';

void main() {
  const number = 'TK-000000000125';

  Future<void> render(
    WidgetTester tester, {
    String? value = number,
    bool awaitingSync = false,
    double width = 320,
    double scale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: width,
                child: OrderReferenceNumber(
                  orderNumber: value,
                  awaitingSync: awaitingSync,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
  }

  group('OrderReferenceNumber', () {
    testWidgets('shows the full official number', (tester) async {
      await render(tester);

      expect(find.text('رقم الطلب'), findsOneWidget);
      expect(find.text(number), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    });

    testWidgets('keeps the number LTR inside Arabic layout', (tester) async {
      await render(tester);

      final text = tester.widget<Text>(find.text(number));

      expect(text.textDirection, TextDirection.ltr);
    });

    testWidgets('copies the exact official number', (tester) async {
      String? copied;

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          final arguments = call.arguments as Map;
          copied = arguments['text'] as String?;
        }

        return null;
      });

      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await render(tester);

      await tester.tap(find.byTooltip('نسخ رقم الطلب'));
      await tester.pumpAndSettle();

      expect(copied, number);
      expect(find.text('تم نسخ رقم الطلب'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('handles clipboard failure', (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'clipboard_unavailable');
        }

        return null;
      });

      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await render(tester);

      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pumpAndSettle();

      expect(find.text('تعذر نسخ رقم الطلب'), findsOneWidget);
      expect(find.text('تم نسخ رقم الطلب'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('handles pending offline orders', (tester) async {
      await render(tester, value: null, awaitingSync: true);

      expect(find.text('رقم الطلب بانتظار المزامنة'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNothing);
    });

    testWidgets('handles a legacy response without a number', (tester) async {
      await render(tester, value: null);

      expect(find.text('رقم الطلب غير متاح'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNothing);
    });

    testWidgets('never displays internal identifiers', (tester) async {
      for (final value in [
        '550e8400-e29b-41d4-a716-446655440099',
        'local-order-123',
        'server-order-1',
      ]) {
        await render(tester, value: value);

        expect(find.text(value), findsNothing);
        expect(find.byIcon(Icons.copy_rounded), findsNothing);
      }
    });

    testWidgets('rejects malformed reference numbers', (tester) async {
      for (final value in [
        '',
        'TK-000000000000',
        'TK-123',
        'TK-1234567890123',
        'tk-000000000125',
        'TK-00000000012A',
        ' TK-000000000125',
      ]) {
        await render(tester, value: value);

        expect(find.text('رقم الطلب غير متاح'), findsOneWidget);
        expect(find.byIcon(Icons.copy_rounded), findsNothing);
      }
    });

    testWidgets('supports official boundary numbers', (tester) async {
      for (final value in [
        'TK-000000000001',
        'TK-000000000010',
        'TK-123456789012',
        'TK-999999999999',
      ]) {
        await render(tester, value: value);

        expect(find.text(value), findsOneWidget);
        expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
      }
    });

    testWidgets('handles narrow layouts', (tester) async {
      await render(tester, width: 140);

      expect(find.text(number), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports enlarged text', (tester) async {
      await render(tester, width: 180, scale: 1.8);

      expect(find.text(number), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports dark theme', (tester) async {
      await render(tester, brightness: Brightness.dark);

      expect(find.text(number), findsOneWidget);
      expect(find.byTooltip('نسخ رقم الطلب'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
