import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

abstract final class ProductCardTextStyles {
  static TextStyle name(BuildContext context) {
    return (Theme.of(context).textTheme.titleSmall ?? const TextStyle())
        .copyWith(fontWeight: AppFontWeights.bold);
  }

  static TextStyle brand(BuildContext context) {
    return (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
        .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
  }

  static const TextStyle _price = TextStyle(
    color: AppColors.primary,
    fontWeight: AppFontWeights.bold,
    fontSize: AppFontSizes.title,
  );

  static TextStyle price(BuildContext context) {
    return DefaultTextStyle.of(context).style.merge(_price);
  }

  static double lineHeight(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: 'المنتج', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();

    return painter.height;
  }
}
