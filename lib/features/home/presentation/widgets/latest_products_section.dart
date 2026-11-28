import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/products/presentation/providers/products_provider.dart';
import 'package:talbytk/features/products/presentation/widgets/product_card.dart';
import 'package:talbytk/features/products/presentation/widgets/product_grid.dart';

/// قسم أحدث المنتجات في الصفحة الرئيسية.
///
/// يستخدم ProductCard الرسمية ونفس Geometry Contract المستخدم في ProductGrid.
/// يفرض اتجاه RTL على القسم بالكامل، بما في ذلك حالات التحميل والخطأ والقائمة.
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

    if (state.isLoading && products.isEmpty) {
      return _withRtl(
        const SizedBox(
          height: 260,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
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

    return _withRtl(
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.mdPlus),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ProductGrid.horizontalPadding,
              ),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  const Expanded(
                    child: Text(
                      'أحدث المنتجات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppFontSizes.bodyLarge,
                        fontWeight: AppFontWeights.extraBold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onViewAll,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.micro,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'عرض الكل',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppFontSizes.tiny,
                        fontWeight: AppFontWeights.medium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.smPlus),
            // نفس عرض وارتفاع ProductCard داخل ProductGrid تماماً.
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = ProductGrid.cardWidthFor(
                  constraints.maxWidth,
                );

                final cardHeight = ProductGrid.cardHeightFor(
                  constraints.maxWidth,
                  textScaleFactor: MediaQuery.textScalerOf(context).scale(1),
                );

                return SizedBox(
                  height: cardHeight,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ProductGrid.horizontalPadding,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: ProductGrid.crossAxisSpacing),
                    itemBuilder: (context, index) {
                      final product = products[index];

                      return SizedBox(
                        width: cardWidth,
                        height: cardHeight,
                        child: ProductCard(
                          key: ValueKey<String>(
                            'home-latest-product-${product.id}',
                          ),
                          product: product,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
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
