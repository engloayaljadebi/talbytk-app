import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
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
          color: AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          fallbackText,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    final visibleRecipients = compact && recipients.length > 3
        ? recipients.take(3).toList(growable: false)
        : recipients;
    final remainingCount = recipients.length - visibleRecipients.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.smPlus),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (buyerName != null && buyerName.isNotEmpty) ...[
            Text(
              'مقدم الطلب',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.micro),
            Text(
              buyerName,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: AppFontWeights.semiBold,
              ),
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
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ...visibleRecipients.map(
              (recipient) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.micro),
                child: Text(
                  recipient.name,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (remainingCount > 0)
              Text(
                'و $remainingCount جهات أخرى',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: AppFontWeights.semiBold,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
