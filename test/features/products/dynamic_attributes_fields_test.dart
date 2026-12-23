import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/products/data/dto/catalog_schema_dto.dart';
import 'package:talbytk/features/products/presentation/widgets/dynamic_attributes_fields.dart';

void main() {
  testWidgets('renders required, select, multi_select, and boolean attributes',
      (tester) async {
    final values = <String, dynamic>{};

    final attrs = [
      const ProductAttributeDto(
        id: 'attr-int',
        code: 'warranty',
        nameAr: 'الضمان',
        dataType: 'integer',
        unit: 'شهر',
        isRequired: true,
        isFilterable: true,
        scope: 'global',
      ),
      const ProductAttributeDto(
        id: 'attr-bool',
        code: 'original',
        nameAr: 'أصلي',
        dataType: 'boolean',
        isFilterable: false,
        scope: 'business_category',
      ),
      const ProductAttributeDto(
        id: 'attr-multi',
        code: 'features',
        nameAr: 'المزايا',
        dataType: 'multi_select',
        isFilterable: true,
        scope: 'product_category',
        options: [
          ProductAttributeOptionDto(id: 'o-1', code: 'five_g', labelAr: '5G'),
          ProductAttributeOptionDto(id: 'o-2', code: 'nfc', labelAr: 'NFC'),
        ],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DynamicAttributesFields(
                attributes: attrs,
                values: values,
                onChanged: (id, value) => setState(() => values[id] = value),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('الضمان (شهر) *'), findsOneWidget);
    expect(find.text('أصلي'), findsOneWidget);
    expect(find.text('5G'), findsOneWidget);
    expect(find.text('NFC'), findsOneWidget);

    await tester.tap(find.text('5G'));
    await tester.pump();
    expect(values['attr-multi'], ['o-1']);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(values['attr-bool'], isTrue);
  });

  testWidgets('filterMode hides non-filterable attributes', (tester) async {
    const attrs = [
      ProductAttributeDto(
        id: 'a-1',
        code: 'visible_attr',
        nameAr: 'ظاهر',
        dataType: 'text',
        isFilterable: true,
        scope: 'global',
      ),
      ProductAttributeDto(
        id: 'a-2',
        code: 'hidden_attr',
        nameAr: 'مخفي',
        dataType: 'text',
        isFilterable: false,
        scope: 'global',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DynamicAttributesFields(
            attributes: attrs,
            values: const {},
            filterMode: true,
            onChanged: (_, __) {},
          ),
        ),
      ),
    );

    expect(find.text('ظاهر'), findsOneWidget);
    expect(find.text('مخفي'), findsNothing);
  });
}
