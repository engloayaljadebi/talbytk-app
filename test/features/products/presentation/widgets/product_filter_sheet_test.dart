import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/products/presentation/state/products_state.dart';
import 'package:talbytk/features/products/presentation/widgets/product_filter_sheet.dart';

void main() {
  testWidgets(
    'falls back to all governorates when selected value is no longer available',
    (tester) async {
      ProductFilterResult? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showModalBottomSheet<ProductFilterResult>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const ProductFilterSheet(
                      categories: ['شواحن'],
                      brands: ['Samsung'],
                      governorates: ['صنعاء', 'عدن'],
                      selectedCategory: '',
                      selectedBrand: '',
                      selectedGovernorate: 'تعز',
                      selectedAvailability: ProductAvailabilityFilter.all,
                      minimumPrice: 1000,
                      maximumPrice: 5000,
                      selectedMinPrice: null,
                      selectedMaxPrice: null,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('المحافظة'), findsOneWidget);
      expect(find.text('كل المحافظات'), findsOneWidget);

      await tester.tap(find.text('عرض النتائج'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.governorate, '');
    },
  );

  testWidgets('returns selected governorate and clears it on reset', (
    tester,
  ) async {
    ProductFilterResult? result;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showModalBottomSheet<ProductFilterResult>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ProductFilterSheet(
                    categories: ['شواحن'],
                    brands: ['Samsung'],
                    governorates: ['أمانة العاصمة', 'صنعاء', 'عدن'],
                    selectedCategory: '',
                    selectedBrand: '',
                    selectedGovernorate: 'صنعاء',
                    selectedAvailability: ProductAvailabilityFilter.all,
                    minimumPrice: 1000,
                    maximumPrice: 5000,
                    selectedMinPrice: null,
                    selectedMaxPrice: null,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('صنعاء'), findsOneWidget);

    await tester.tap(find.text('مسح الفلاتر'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.governorate, '');
  });
}
