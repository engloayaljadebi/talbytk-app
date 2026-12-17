import 'package:flutter/material.dart';

import 'product_card_text_styles.dart';

class ProductPrice extends StatelessWidget {
  const ProductPrice({super.key, required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${price.toStringAsFixed(0)} ريال',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ProductCardTextStyles.price(context),
    );
  }
}
