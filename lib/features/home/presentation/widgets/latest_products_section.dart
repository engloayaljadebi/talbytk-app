import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/products/presentation/providers/products_provider.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card.dart';

import 'home_skeletons.dart';

/// قسم أحدث المنتجات في الصفحة الرئيسية.
///
/// يعرض شبكة بعمودين باستخدام ProductCard الرسمية مع الحفاظ على RTL
/// وحالات التحميل والخطأ والقائمة.
class LatestProductsSection extends ConsumerWidget {
  const LatestProductsSection({super.key, this.onViewAll});

  final VoidCallback? onViewAll;

  Widget _withRtl(Widget child) {
    return Directionality(textDirection: TextDirection.rtl, child: child);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(productDiscoveryProvider);
    final state = controller.state;
    final products = controller.latestProducts;

    if (state.isLoading && !controller.hasLoadedProducts) {
      return const HomeLatestProductsSkeleton();
    }

    if (state.errorMessage != null && products.isEmpty) {
      return _withRtl(
        _LatestProductsError(
          message: state.errorMessage!,
          onRetry: controller.loadProducts,
        ),
      );
    }

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final safeScale = textScale.isFinite ? math.max(1.0, textScale) : 1.0;
    final cardExtent = 256 + ((safeScale - 1) * 72);

    return _withRtl(
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.section,
          AppSpacing.section,
          AppSpacing.section,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: Text(
                    'أحدث المنتجات',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'عرض الكل',
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                      fontWeight: AppFontWeights.semiBold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (state.errorMessage != null) ...[
              _LatestProductsInlineError(
                message: state.errorMessage!,
                onRetry: controller.loadProducts,
              ),
              const SizedBox(height: AppSpacing.smPlus),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                mainAxisExtent: cardExtent,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  key: ValueKey<String>('home-latest-product-${product.id}'),
                  product: product,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestProductsInlineError extends StatelessWidget {
  const _LatestProductsInlineError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(Icons.info_outline_rounded, size: 17, color: colors.error),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(color: colors.error),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
      ],
    );
  }
}

class _LatestProductsError extends StatelessWidget {
  const _LatestProductsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        height: 150,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 32,
                color: AppColors.mediaIcon,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: onRetry,
                child: const Text(
                  'إعادة المحاولة',
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
