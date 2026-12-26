import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

/// زر إضافة المنتج مربع 44×44 مع عرض حالات:
/// إضافة، في السلة مع الكمية، جاري الإضافة، غير متاح.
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
  bool get _isUnavailable => !isProcessing && onPressed == null;

  String get _tooltip {
    if (isProcessing) return 'جاري الإضافة...';
    if (_isUnavailable) return 'غير متاح';
    if (_isInCart) return 'في السلة ($quantity)';
    return 'إضافة';
  }

  Color get _backgroundColor {
    if (_isUnavailable) return AppColors.disabled;
    if (_isInCart) return AppColors.successStrong;
    return AppColors.secondary;
  }

  Color get _foregroundColor {
    if (_isUnavailable) return AppColors.textMuted;
    return AppColors.onPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.md);

    return Tooltip(
      message: _tooltip,
      child: Material(
        color: _backgroundColor,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: isProcessing ? null : onPressed,
          borderRadius: borderRadius,
          child: Container(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: _isInCart && !isProcessing
                ? const EdgeInsets.symmetric(horizontal: AppSpacing.sm)
                : EdgeInsets.zero,
            alignment: Alignment.center,
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (isProcessing) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.onPrimary,
        ),
      );
    }

    if (_isUnavailable) {
      return Icon(
        Icons.block_rounded,
        size: 18,
        color: _foregroundColor,
      );
    }

    if (_isInCart) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_rounded,
            size: 16,
            color: _foregroundColor,
          ),
          const SizedBox(width: AppSpacing.micro),
          Flexible(
            child: Text(
              '$quantity',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge.copyWith(
                color: _foregroundColor,
                height: 1,
              ),
            ),
          ),
        ],
      );
    }

    return Icon(
      Icons.add_rounded,
      size: 22,
      color: _foregroundColor,
    );
  }
}
