import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/skeleton/skeleton_block.dart';
import '../../../../core/widgets/skeleton/skeleton_shimmer.dart';
import 'product_grid.dart';
import 'product_card_text_styles.dart';

/// Placeholder matching the image, metadata, price, and action layout of a
/// product card. Set [animate] to false when composing multiple cards inside
/// one group-level [SkeletonShimmer].
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({
    super.key,
    this.width,
    this.height,
    this.animate = true,
  });

  final double? width;
  final double? height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final card = _ProductCardSkeletonContent(width: width, height: height);
    return animate ? SkeletonShimmer(child: card) : card;
  }
}

/// Responsive grid skeleton using the same breakpoints and card extent as
/// [ProductGrid].
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    super.key,
    this.itemCount = 6,
    this.animate = true,
  }) : assert(itemCount > 0);

  final int itemCount;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      animate: animate,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final columns = ProductGrid.crossAxisCountFor(availableWidth);
          final cardExtent = ProductGrid.cardHeightFor(
            availableWidth,
            textScaleFactor: MediaQuery.textScalerOf(context).scale(1),
          );

          return GridView.builder(
            key: const ValueKey<String>('product-grid-skeleton'),
            padding: const EdgeInsets.fromLTRB(
              ProductGrid.horizontalPadding,
              ProductGrid.verticalPadding,
              ProductGrid.horizontalPadding,
              90,
            ),
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: ProductGrid.crossAxisSpacing,
              mainAxisSpacing: ProductGrid.mainAxisSpacing,
              mainAxisExtent: cardExtent,
            ),
            itemBuilder: (context, index) =>
                const _ProductCardSkeletonContent(),
          );
        },
      ),
    );
  }
}

/// List skeleton matching [ProductList]'s gutters and separators.
class ProductListSkeleton extends StatelessWidget {
  const ProductListSkeleton({
    super.key,
    this.itemCount = 4,
    this.animate = true,
  }) : assert(itemCount > 0);

  final int itemCount;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      animate: animate,
      child: ListView.separated(
        key: const ValueKey<String>('product-list-skeleton'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          90,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, _) =>
            const SizedBox(height: ProductGrid.mainAxisSpacing),
        itemBuilder: (context, index) => const _ProductCardSkeletonContent(),
      ),
    );
  }
}

class _ProductCardSkeletonContent extends StatelessWidget {
  const _ProductCardSkeletonContent({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.textScalerOf(context).scale(1);
    final actionHeight = (38 + ((math.max(1.0, textScaleFactor) - 1) * 18))
        .toDouble();

    return SizedBox(
      width: width,
      height: height,
      child: AppCard(
        padding: EdgeInsets.zero,
        radius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isBounded = constraints.hasBoundedHeight;
            final cardWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 180.0;
            final nameHeight = ProductCardTextStyles.lineHeight(
              context,
              ProductCardTextStyles.name(context),
            );
            final brandHeight = ProductCardTextStyles.lineHeight(
              context,
              ProductCardTextStyles.brand(context),
            );
            final priceHeight = ProductCardTextStyles.lineHeight(
              context,
              ProductCardTextStyles.price(context),
            );

            return Column(
              mainAxisSize: isBounded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBlock(
                  width: double.infinity,
                  height: 120,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.card),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.smPlus,
                    AppSpacing.smPlus,
                    AppSpacing.smPlus,
                    AppSpacing.compact,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBlock(
                        width: cardWidth * 0.78,
                        height: nameHeight,
                      ),
                      const SizedBox(height: 4),
                      SkeletonBlock(
                        width: cardWidth * 0.52,
                        height: brandHeight,
                      ),
                      const SizedBox(height: 6),
                      SkeletonBlock(
                        width: cardWidth * 0.45,
                        height: priceHeight,
                      ),
                    ],
                  ),
                ),
                if (isBounded) const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.smPlus,
                    0,
                    AppSpacing.smPlus,
                    AppSpacing.smPlus,
                  ),
                  child: SkeletonBlock(
                    width: double.infinity,
                    height: actionHeight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
