import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_item_metadata.dart';

void main() {
  Widget subject(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    );
  }

  testWidgets('legacy catalog item has no empty metadata', (tester) async {
    await tester.pumpWidget(
      subject(
        const OrderItemMetadata(itemType: 'catalog', unit: ' ', note: null),
      ),
    );

    expect(find.byType(Text), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual item displays type, unit and note', (tester) async {
    await tester.pumpWidget(
      subject(
        const OrderItemMetadata(
          itemType: 'manual',
          unit: 'كرتون',
          note: 'الحجم الكبير',
        ),
      ),
    );

    expect(find.text('صنف يدوي'), findsOneWidget);
    expect(find.text('الوحدة: كرتون'), findsOneWidget);
    expect(find.text('ملاحظة الصنف: الحجم الكبير'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual item without optional metadata', (tester) async {
    await tester.pumpWidget(
      subject(const OrderItemMetadata(itemType: 'manual')),
    );

    expect(find.text('صنف يدوي'), findsOneWidget);
    expect(find.textContaining('الوحدة:'), findsNothing);
    expect(find.textContaining('ملاحظة الصنف:'), findsNothing);
  });

  testWidgets('compact note can be opened without truncation', (tester) async {
    final note = List.filled(30, 'تفاصيل الصنف').join(' ');

    await tester.pumpWidget(
      subject(
        SizedBox(
          width: 176,
          child: OrderItemMetadata(
            itemType: 'manual',
            note: note,
            compact: true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('ملاحظة الصنف: $note'));
    await tester.pumpAndSettle();

    expect(find.text('بيانات الصنف'), findsOneWidget);

    final dialogNote = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('ملاحظة الصنف: $note'),
    );

    expect(dialogNote, findsOneWidget);
    expect(tester.widget<Text>(dialogNote).maxLines, isNull);
    expect(tester.takeException(), isNull);
  });
}
