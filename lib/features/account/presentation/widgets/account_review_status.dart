import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

import '../providers/account_business_approvals_provider.dart';

/// Icon-only edit action shown beside the account identity.
///
/// Presentation only: the caller keeps the existing navigation callback.
class ProfileEditIconButton extends StatelessWidget {
  const ProfileEditIconButton({required this.onPressed, super.key});

  static const String label = 'تعديل الملف الشخصي';

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      onTap: onPressed,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surfaceMuted,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          key: const ValueKey<String>('account-profile-edit'),
          tooltip: label,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          icon: const Icon(
            Icons.edit_outlined,
            size: 20,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Compact review state for one role (shop or supplier).
class ReviewStatusChip extends StatelessWidget {
  const ReviewStatusChip({
    required this.roleLabel,
    required this.status,
    super.key,
  });

  final String roleLabel;
  final String status;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      Color background,
      Color foreground,
    ) = switch (status) {
      'pending' => (
        Icons.hourglass_top_rounded,
        AppColors.warning.withValues(alpha: 0.14),
        AppColors.warningStrong,
      ),
      'approved' => (
        Icons.verified_rounded,
        AppColors.success.withValues(alpha: 0.14),
        AppColors.successStrong,
      ),
      'rejected' => (
        Icons.cancel_outlined,
        AppColors.error.withValues(alpha: 0.14),
        AppColors.errorStrong,
      ),
      _ => (
        Icons.info_outline_rounded,
        AppColors.surfaceMuted,
        AppColors.textMuted,
      ),
    };
    final text = '$roleLabel: ${AccountBusinessApproval.statusLabel(status)}';

    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.smPlus,
          vertical: AppSpacing.compact,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: AppSpacing.compact),
            Flexible(
              child: Text(
                text,
                style: AppTextStyles.labelMedium.copyWith(
                  color: foreground,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Always-visible review status with an icon-only refresh action.
///
/// It never changes the status itself: it only shows what the server returned
/// and calls [onRefresh], which must re-query the server.
class ReviewStatusBar extends StatelessWidget {
  const ReviewStatusBar({
    required this.approval,
    required this.isLoading,
    required this.hasError,
    required this.onRefresh,
    this.embedded = false,
    super.key,
  });

  static const String refreshLabel = 'تحديث حالة المراجعة';

  final AccountBusinessApproval? approval;
  final bool isLoading;
  final bool hasError;
  final bool embedded;

  /// Null disables the action (for example when no user is signed in).
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (approval?.shopStatus != null)
        ReviewStatusChip(roleLabel: 'العميل', status: approval!.shopStatus!),
      if (approval?.supplierStatus != null)
        ReviewStatusChip(
          roleLabel: 'المورد',
          status: approval!.supplierStatus!,
        ),
    ];

    final Widget content;
    if (chips.isNotEmpty) {
      content = Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.compact,
        children: chips,
      );
    } else if (isLoading) {
      content = Text(
        'جار جلب حالة النشاط من الخادم',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
      );
    } else if (hasError) {
      content = const SizedBox.shrink();
    } else {
      content = Text(
        'لا يوجد طلب اعتماد مسجل',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
      );
    }

    return Container(
      key: const ValueKey<String>('account-review-status'),
      padding: EdgeInsetsDirectional.only(
        start: embedded ? 0 : AppSpacing.md,
        end: embedded ? 0 : AppSpacing.xs,
      ),
      decoration: embedded
          ? null
          : BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.tab),
            ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.smPlus),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'حالة المراجعة',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: AppFontWeights.semiBold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.compact),
                  content,
                  if (hasError && !isLoading) ...[
                    if (chips.isNotEmpty)
                      const SizedBox(height: AppSpacing.compact),
                    Text(
                      'تعذر تحديث حالة المراجعة. حاول مجددًا.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.errorStrong,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Semantics(
            container: true,
            button: true,
            enabled: !isLoading && onRefresh != null,
            onTap: isLoading ? null : onRefresh,
            label: refreshLabel,
            excludeSemantics: true,
            child: isLoading
                ? const SizedBox(
                    key: ValueKey<String>('account-review-refresh-loading'),
                    width: 48,
                    height: 48,
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : IconButton(
                    key: const ValueKey<String>('account-review-refresh'),
                    tooltip: refreshLabel,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: onRefresh,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
