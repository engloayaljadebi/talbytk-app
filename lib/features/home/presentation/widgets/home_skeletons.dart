import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton/skeleton_block.dart';
import '../../../../core/widgets/skeleton/skeleton_shimmer.dart';
import '../../../products/presentation/widgets/product_card_skeleton.dart';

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
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.section,
              AppSpacing.section,
              AppSpacing.section,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SkeletonBlock(width: 64, height: 18),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 4,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) => const SkeletonBlock(
                      width: 80,
                      height: 44,
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppRadius.full),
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

/// Two-column latest-product placeholders matching the Home calm layout.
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
                  children: const [
                    Expanded(child: SkeletonBlock(width: null, height: 18)),
                    SizedBox(width: AppSpacing.sm),
                    SkeletonBlock(width: 56, height: 14),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    mainAxisExtent: 256,
                  ),
                  itemBuilder: (context, index) =>
                      const ProductCardSkeleton(animate: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
