import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_colors.dart';

class ProductPrice extends StatelessWidget {
  const ProductPrice({super.key, required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${price.toStringAsFixed(0)} ريال',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.primary,
        fontWeight: AppFontWeights.bold,
        fontSize: AppFontSizes.title,
      ),
    );
  }
}
