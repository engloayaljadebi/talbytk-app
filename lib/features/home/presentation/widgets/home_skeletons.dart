import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton/skeleton_block.dart';
import '../../../../core/widgets/skeleton/skeleton_shimmer.dart';
import '../../../products/presentation/widgets/product_card_skeleton.dart';
import '../../../products/presentation/widgets/product_grid.dart';

/// Loading placeholders for the Home page's data-backed discovery sections.
class HomeCategoriesSkeleton extends StatelessWidget {
  const HomeCategoriesSkeleton({super.key, this.animate = true});

  final bool animate;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      animate: animate,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          key: const ValueKey<String>('home-categories-skeleton'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lgPlus,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SkeletonBlock(width: 56, height: 18),
                ),
                const SizedBox(height: 13),
                SizedBox(
                  height: 88,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) => const SizedBox(
                      width: 68,
                      child: Column(
                        children: [
                          SkeletonBlock(
                            width: 52,
                            height: 52,
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppRadius.full),
                            ),
                          ),
                          SizedBox(height: 7),
                          SkeletonBlock(width: 48, height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal latest-product placeholders sized with ProductGrid's geometry.
class HomeLatestProductsSkeleton extends StatelessWidget {
  const HomeLatestProductsSkeleton({super.key, this.animate = true});

  final bool animate;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      animate: animate,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: KeyedSubtree(
          key: const ValueKey<String>('home-latest-products-skeleton'),
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.mdPlus),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ProductGrid.horizontalPadding,
                  ),
                  child: Row(
                    children: const [
                      Expanded(child: SkeletonBlock(width: null, height: 18)),
                      SizedBox(width: AppSpacing.sm),
                      SkeletonBlock(width: 46, height: 14),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.smPlus),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = ProductGrid.cardWidthFor(
                      constraints.maxWidth,
                    );
                    final cardHeight = ProductGrid.cardHeightFor(
                      constraints.maxWidth,
                      textScaleFactor: MediaQuery.textScalerOf(
                        context,
                      ).scale(1),
                    );

                    return SizedBox(
                      height: cardHeight,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ProductGrid.horizontalPadding,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: 4,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: ProductGrid.crossAxisSpacing),
                        itemBuilder: (context, index) => SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: const ProductCardSkeleton(animate: false),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
