import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton/skeleton_block.dart';
import '../../../../core/widgets/skeleton/skeleton_shimmer.dart';
import 'order_card_surface.dart';

enum OrderCardSkeletonLayout { sent, received }

/// Static order-card placeholder. Animate its containing list once with
/// [SkeletonShimmer], rather than wrapping each repeated card separately.
final class OrderCardSkeleton extends StatelessWidget {
  const OrderCardSkeleton({super.key, required this.layout});

  final OrderCardSkeletonLayout layout;

  @override
  Widget build(BuildContext context) {
    return switch (layout) {
      OrderCardSkeletonLayout.sent => const _SentOrderCardSkeleton(),
      OrderCardSkeletonLayout.received => const _ReceivedOrderCardSkeleton(),
    };
  }
}

/// Initial-loading list templates for both order directions.
final class OrderCardsSkeleton extends StatelessWidget {
  const OrderCardsSkeleton.sent({super.key, this.cardCount = 3})
    : _layout = OrderCardSkeletonLayout.sent;

  const OrderCardsSkeleton.received({super.key, this.cardCount = 3})
    : _layout = OrderCardSkeletonLayout.received;

  final OrderCardSkeletonLayout _layout;
  final int cardCount;

  @override
  Widget build(BuildContext context) {
    assert(cardCount > 0);

    final isReceived = _layout == OrderCardSkeletonLayout.received;

    return SkeletonShimmer(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = !isReceived && constraints.maxWidth >= 700
                ? AppSpacing.xl
                : AppSpacing.lg;
            final itemCount = cardCount + (isReceived ? 1 : 0);

            return ListView.separated(
              key: ValueKey<String>(
                isReceived
                    ? 'received-order-cards-skeleton'
                    : 'sent-order-cards-skeleton',
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: isReceived
                  ? const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    )
                  : EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppSpacing.lg,
                      horizontalPadding,
                      108,
                    ),
              itemCount: itemCount,
              separatorBuilder: (_, _) =>
                  SizedBox(height: isReceived ? AppSpacing.sm : AppSpacing.md),
              itemBuilder: (context, index) {
                if (isReceived && index == 0) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: const _ReceivedOrdersHeadingSkeleton(),
                    ),
                  );
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: OrderCardSkeleton(
                      layout: _layout,
                      key: ValueKey<String>(
                        'order-card-skeleton-${_layout.name}-$index',
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

final class _SentOrderCardSkeleton extends StatelessWidget {
  const _SentOrderCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return OrderCardSurface(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _OrderReferenceSkeleton(),
                  const SizedBox(height: 8),
                  _BusinessIdentitySkeleton(
                    backgroundColor: colors.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      SkeletonBlock(
                        width: 120,
                        height: 24,
                        borderRadius: BorderRadius.circular(AppRadius.tab),
                      ),
                      SkeletonBlock(
                        width: 32,
                        height: 24,
                        borderRadius: BorderRadius.circular(AppRadius.tab),
                      ),
                      SkeletonBlock(
                        width: 112,
                        height: _lineHeight(
                          context,
                          Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SkeletonBlock(
                      width: 64,
                      height: _lineHeight(
                        context,
                        Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: const [
                      SkeletonBlock(width: 48, height: 14),
                      SkeletonBlock(width: 88, height: 16),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SkeletonBlock(
              width: 38,
              height: 38,
              borderRadius: BorderRadius.circular(AppRadius.full),
              color: colors.primaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

final class _ReceivedOrderCardSkeleton extends StatelessWidget {
  const _ReceivedOrderCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return OrderCardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _OrderReferenceSkeleton(),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final hasWrappedName = constraints.maxWidth < 380;
                    final titleHeight = _lineHeight(
                      context,
                      theme.textTheme.titleSmall,
                    );
                    final bodyHeight = _lineHeight(
                      context,
                      theme.textTheme.bodyMedium,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasWrappedName) ...[
                          SkeletonBlock(
                            width: constraints.maxWidth,
                            height: titleHeight,
                          ),
                          SkeletonBlock(
                            width: constraints.maxWidth * 0.55,
                            height: titleHeight,
                          ),
                        ] else
                          SkeletonBlock(
                            width: constraints.maxWidth * 0.7,
                            height: titleHeight,
                          ),
                        SkeletonBlock(
                          width: 138,
                          height: _lineHeight(
                            context,
                            theme.textTheme.bodySmall,
                          ),
                        ),
                        if (hasWrappedName) ...[
                          SkeletonBlock(
                            width: constraints.maxWidth,
                            height: bodyHeight,
                          ),
                          SkeletonBlock(
                            width: constraints.maxWidth * 0.55,
                            height: bodyHeight,
                          ),
                        ] else
                          SkeletonBlock(
                            width: constraints.maxWidth * 0.7,
                            height: bodyHeight,
                          ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SkeletonBlock(
                            width: 140,
                            height: 48,
                            borderRadius: BorderRadius.circular(
                              AppRadius.button,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          children: const [
                            SkeletonBlock(
                              width: 160,
                              height: 24,
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppRadius.tab),
                              ),
                            ),
                            SkeletonBlock(width: 210, height: 17),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lgPlus,
              AppSpacing.compact,
              AppSpacing.lgPlus,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: const [
                    SkeletonBlock(width: 60, height: 17),
                    SkeletonBlock(width: 140, height: 20),
                  ],
                ),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(
                        child: SkeletonBlock(
                          width: double.infinity,
                          height: _lineHeight(
                            context,
                            theme.textTheme.labelLarge,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: const SkeletonBlock(
              width: double.infinity,
              height: 44,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
            ),
          ),
        ],
      ),
    );
  }
}

final class _OrderReferenceSkeleton extends StatelessWidget {
  const _OrderReferenceSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelHeight = _lineHeight(context, theme.textTheme.labelMedium);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBlock(width: 70, height: labelHeight),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: const [
              SkeletonBlock(width: 272, height: 27),
              SkeletonBlock(
                width: 48,
                height: 48,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.full)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _BusinessIdentitySkeleton extends StatelessWidget {
  const _BusinessIdentitySkeleton({required this.backgroundColor});

  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBlock(
            width: 76,
            height: _lineHeight(context, theme.textTheme.labelSmall),
          ),
          const SizedBox(height: 2),
          SkeletonBlock(
            width: 158,
            height: _lineHeight(context, theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          SkeletonBlock(
            width: 112,
            height: _lineHeight(context, theme.textTheme.labelSmall),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: SkeletonBlock(
              width: 122,
              height: _lineHeight(context, theme.textTheme.bodySmall),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ReceivedOrdersHeadingSkeleton extends StatelessWidget {
  const _ReceivedOrdersHeadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SkeletonBlock(
        width: 150,
        height: _lineHeight(context, Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

double _lineHeight(BuildContext context, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: 'الطلب', style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();

  return painter.height;
}
