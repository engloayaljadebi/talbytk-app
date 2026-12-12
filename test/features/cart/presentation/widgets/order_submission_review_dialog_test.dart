import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/cart/presentation/widgets/order_submission_review_dialog.dart';

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await showDialog<String>(
                  context: context,
                  builder: (_) => const OrderSubmissionReviewDialog(),
                );

                if (context.mounted && result != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('submitted:${result.runes.length}')),
                  );
                }
              },
              child: const Text('Open review'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open review'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderSubmissionReviewDialog), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
  }

  Future<void> enterNote(WidgetTester tester, String value) async {
    await tester.enterText(find.byType(TextFormField), value);
    await tester.pumpAndSettle();
  }

  String currentText(WidgetTester tester) {
    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    return field.controller!.text;
  }

  FilledButton submitButton(WidgetTester tester) {
    return tester.widget<FilledButton>(find.byType(FilledButton));
  }

  testWidgets('accepts exactly 2000 Arabic code points', (tester) async {
    await openDialog(tester);

    final note = List.filled(2000, 'ب').join();

    await enterNote(tester, note);

    expect(currentText(tester), note);
    expect(find.text('2000 / 2000'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('submitted:2000'), findsOneWidget);
  });

  testWidgets('counts emoji using Unicode code points', (tester) async {
    await openDialog(tester);

    final note = List.filled(1000, '\u{1F600}').join();

    await enterNote(tester, note);

    expect(currentText(tester), note);
    expect(note.runes.length, 1000);
    expect(find.text('1000 / 2000'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('rejects Arabic combining marks beyond 2000 code points', (
    tester,
  ) async {
    await openDialog(tester);

    final note = '${List.filled(1000, 'ب\u064E').join()}ب';

    expect(note.runes.length, 2001);

    await enterNote(tester, note);

    expect(currentText(tester), note);
    expect(find.text('2001 / 2000'), findsOneWidget);

    expect(
      submitButton(tester).onPressed,
      isNull,
      reason: 'Notes exceeding the server limit must not be submitted.',
    );
  });

  testWidgets('accepts a trimmed note at the exact server limit', (
    tester,
  ) async {
    await openDialog(tester);

    final note = List.filled(2000, 'ب').join();

    await enterNote(tester, '  $note  ');

    expect(currentText(tester).trim(), note);
    expect(find.text('2000 / 2000'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('rejects 2001 plain characters without silent truncation', (
    tester,
  ) async {
    await openDialog(tester);

    final note = List.filled(2001, 'ب').join();

    await enterNote(tester, note);

    expect(currentText(tester), note);
    expect(find.text('2001 / 2000'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);
  });

  testWidgets('whitespace-only notes remain optional', (tester) async {
    await openDialog(tester);

    await enterNote(tester, '     ');

    expect(find.text('0 / 2000'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('submitted:0'), findsOneWidget);
  });
}
