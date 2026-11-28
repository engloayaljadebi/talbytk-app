import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';

import '../controllers/cart_controller.dart';

/// يعرض Feedback واضحًا بعد محاولة إضافة منتج إلى السلة.
void showCartAddResultMessage(
  BuildContext context,
  CartAddResult result, {
  int? quantity,
}) {
  final String message;
  final Color backgroundColor;

  switch (result) {
    case CartAddResult.added:
      message = quantity != null
          ? 'تمت الإضافة إلى السلة — الكمية: $quantity'
          : 'تمت إضافة المنتج إلى السلة';
      backgroundColor = AppColors.successStrong;

    case CartAddResult.unavailable:
      message = 'هذا المنتج غير متوفر حاليًا';
      backgroundColor = AppColors.warningStrong;

    case CartAddResult.busy:
      message = 'جارٍ تبديل السلة، حاول مجددًا بعد اكتمال العملية';
      backgroundColor = AppColors.busyStrong;

    case CartAddResult.differentSupplier:
      // Legacy compatibility only.
      message = 'تعذر إضافة المنتج إلى السلة';
      backgroundColor = AppColors.errorStrong;
  }

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
