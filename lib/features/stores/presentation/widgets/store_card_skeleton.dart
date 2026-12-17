import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/skeleton/skeleton_block.dart';
import '../../../../core/widgets/skeleton/skeleton_colors.dart';
import '../../../../core/widgets/skeleton/skeleton_shimmer.dart';

final class StoreCardSkeleton extends StatelessWidget {
  const StoreCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      key: key,
      radius: AppRadius.card,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SkeletonBlock(
            width: 54,
            height: 54,
            borderRadius: BorderRadius.circular(AppRadius.md),
            color: SkeletonColors.baseColor(colors),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final titleStyle = theme.textTheme.titleSmall?.copyWith(
                  fontWeight: AppFontWeights.bold,
                );
                final descriptionStyle = theme.textTheme.bodySmall;
                final titleWidths = _lineWidths(
                  context,
                  text: 'متجر تجريبي',
                  style: titleStyle,
                  maxWidth: constraints.maxWidth,
                  maxLines: 2,
                  ellipsis: '…',
                );
                final descriptionWidths = _lineWidths(
                  context,
                  text: 'عرض الملف التجاري والمنتجات',
                  style: descriptionStyle,
                  maxWidth: constraints.maxWidth,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final width in titleWidths)
                      SkeletonBlock(
                        width: width,
                        height: _lineHeight(context, titleStyle),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final width in descriptionWidths)
                      SkeletonBlock(
                        width: width,
                        height: _lineHeight(context, descriptionStyle),
                      ),
                  ],
                );
              },
            ),
          ),
          SkeletonBlock(
            width: 24,
            height: 24,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ],
      ),
    );
  }
}

/// Repeated store rows share one shimmer animation for the whole list.
final class StoreCardsSkeleton extends StatelessWidget {
  const StoreCardsSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    assert(itemCount > 0);

    return SkeletonShimmer(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          key: const ValueKey<String>('stores-list-skeleton'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.mdPlus,
            AppSpacing.lg,
            28,
          ),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, index) =>
              StoreCardSkeleton(key: ValueKey<String>('store-skeleton-$index')),
        ),
      ),
    );
  }
}

double _lineHeight(BuildContext context, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: 'متجر تجريبي', style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();

  return painter.height;
}

List<double> _lineWidths(
  BuildContext context, {
  required String text,
  required TextStyle? style,
  required double maxWidth,
  int? maxLines,
  String? ellipsis,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: maxLines,
    ellipsis: ellipsis,
  )..layout(maxWidth: maxWidth);

  return painter
      .computeLineMetrics()
      .map((line) => line.width)
      .toList(growable: false);
}
