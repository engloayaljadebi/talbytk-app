import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presentation uses palette tokens rather than hex color literals', () {
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.dart') &&
              file.path.split(Platform.pathSeparator).contains('presentation'),
        );
    final hex = RegExp(r'\bColor\s*\(\s*0x', caseSensitive: true);
    final offenders = files.where(
      (file) => hex.hasMatch(file.readAsStringSync()),
    );
    expect(offenders.map((file) => file.path), isEmpty);
  });

  test('order detail cards and promotional surfaces use shared design', () {
    final details = File(
      'lib/features/orders/presentation/pages/order_details_page.dart',
    ).readAsStringSync();
    final banner = File(
      'lib/features/home/presentation/widgets/banner_slider.dart',
    ).readAsStringSync();
    final price = File(
      'lib/features/products/presentation/widgets/product_price.dart',
    ).readAsStringSync();
    final productCardTextStyles = File(
      'lib/features/products/presentation/widgets/product_card_text_styles.dart',
    ).readAsStringSync();
    expect(RegExp(r'\bAppCard\(').allMatches(details).length, 2);
    expect(banner, contains('AppColors.primary'));
    expect(price, contains('ProductCardTextStyles.price(context)'));
    expect(productCardTextStyles, contains('AppColors.primary'));
  });
}
