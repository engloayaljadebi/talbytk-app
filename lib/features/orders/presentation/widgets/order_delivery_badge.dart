import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_radius.dart';

import '../providers/order_delivery_status_provider.dart';

/// A transport-status badge, separate from the order's commercial lifecycle.
class OrderDeliveryBadge extends StatelessWidget {
  const OrderDeliveryBadge({super.key, required this.status});

  final OrderDeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = status.label;
    final (icon, color) = switch (status) {
      OrderDeliveryStatus.savedLocally => (
        Icons.save_outlined,
        colors.tertiary,
      ),
      OrderDeliveryStatus.awaitingRetry => (
        Icons.sync_problem_outlined,
        colors.tertiary,
      ),
      OrderDeliveryStatus.failed => (Icons.error_outline_rounded, colors.error),
      OrderDeliveryStatus.sent => (Icons.cloud_done_outlined, colors.primary),
      OrderDeliveryStatus.checking => (
        Icons.hourglass_empty_rounded,
        colors.onSurfaceVariant,
      ),
    };

    return Container(
      key: ValueKey<String>('order-delivery-${status.name}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.smPlus,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.tab),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == OrderDeliveryStatus.sent)
            Tooltip(
              message: label,
              child: Icon(icon, size: 16, color: color, semanticLabel: label),
            )
          else ...[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
