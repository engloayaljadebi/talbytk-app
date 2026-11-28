import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';

/// زر إضافة المنتج مع عرض حالته الحالية داخل السلة.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({
    super.key,
    required this.onPressed,
    this.quantity = 0,
    this.isProcessing = false,
  });

  final VoidCallback? onPressed;
  final int quantity;
  final bool isProcessing;

  bool get _isInCart => quantity > 0;

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.textScalerOf(context).scale(1);
    final buttonHeight = (38 + ((math.max(1.0, textScaleFactor) - 1) * 18))
        .toDouble();

    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: ElevatedButton.icon(
        onPressed: isProcessing ? null : onPressed,
        icon: isProcessing
            ? const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onPrimary,
                ),
              )
            : Icon(
                _isInCart
                    ? Icons.shopping_cart_rounded
                    : Icons.shopping_cart_outlined,
                size: 18,
              ),
        label: Text(
          isProcessing
              ? 'جاري الإضافة...'
              : _isInCart
              ? 'في السلة ($quantity)'
              : 'إضافة',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isInCart
              ? AppColors.successStrong
              : AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
