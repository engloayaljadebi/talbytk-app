import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';

class OrderBusinessIdentitySection extends StatelessWidget {
  const OrderBusinessIdentitySection({
    super.key,
    required this.order,
    this.compact = true,
  });

  final OrderEntity order;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buyerName = order.buyerBusinessName?.trim();
    final recipients = order.recipients
        .where((r) => r.name.trim().isNotEmpty)
        .toList(growable: false);

    if ((buyerName == null || buyerName.isEmpty) && recipients.isEmpty) {
      final isSynced =
          order.orderNumber != null && order.orderNumber!.trim().isNotEmpty;
      final fallbackText = isSynced
          ? 'بيانات النشاط غير متوفرة'
          : 'بانتظار مزامنة بيانات الطلب';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          fallbackText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visibleRecipients = compact && recipients.length > 3
        ? recipients.take(3).toList(growable: false)
        : recipients;
    final remainingCount = recipients.length - visibleRecipients.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (buyerName != null && buyerName.isNotEmpty) ...[
            Text(
              'مقدم الطلب',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              buyerName,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (buyerName != null &&
              buyerName.isNotEmpty &&
              recipients.isNotEmpty)
            const SizedBox(height: AppSpacing.xs),
          if (recipients.isNotEmpty) ...[
            Text(
              'الجهات المستلمة (${recipients.length})',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            ...visibleRecipients.map(
              (recipient) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  recipient.name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (remainingCount > 0)
              Text(
                'و $remainingCount جهات أخرى',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
