import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../domain/entities/notifications_entity.dart';
import '../state/notifications_state.dart';

class NotificationsWidget extends StatelessWidget {
  const NotificationsWidget({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onRefresh,
    required this.onMarkRead,
  });

  final NotificationsState state;
  final Future<void> Function() onRetry;
  final Future<void> Function() onRefresh;
  final Future<bool> Function(String notificationId) onMarkRead;

  @override
  Widget build(BuildContext context) {
    if ((state.status == NotificationsLoadStatus.initial ||
            state.status == NotificationsLoadStatus.loading) &&
        state.notifications.isEmpty) {
      return const AppLoadingState(message: 'جارٍ تحميل الإشعارات...');
    }

    if (state.hasFailure && state.notifications.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_off_outlined,
        title: 'تعذر تحميل الإشعارات',
        message: state.errorMessage ?? 'تحقق من الاتصال وحاول مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        actionVariant: AppButtonVariant.primary,
        onAction: () async => onRetry(),
      );
    }

    if (state.notifications.isEmpty) {
      return _EmptyState(onRefresh: onRefresh);
    }

    return Column(
      children: [
        if (state.errorMessage != null)
          _InlineError(message: state.errorMessage!),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              itemCount: state.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final notification = state.notifications[index];

                return _NotificationTile(
                  notification: notification,
                  isMutating:
                      state.markingReadNotificationId == notification.id,
                  mutationsLocked: state.isMarkingAllRead,
                  onMarkRead: onMarkRead,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

final class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.isMutating,
    required this.mutationsLocked,
    required this.onMarkRead,
  });

  final NotificationsEntity notification;
  final bool isMutating;
  final bool mutationsLocked;
  final Future<bool> Function(String notificationId) onMarkRead;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      key: ValueKey<String>('notification-tile-${notification.id}'),
      color: isUnread
          ? colors.primaryContainer.withValues(alpha: 0.42)
          : colors.surface,
      radius: AppRadius.card,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      onTap: !isUnread || isMutating || mutationsLocked
          ? null
          : () async {
              await onMarkRead(notification.id);
            },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: isUnread
                  ? colors.primary.withValues(alpha: 0.12)
                  : colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 42,
              child: Icon(
                isUnread
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_outlined,
                color: isUnread ? colors.primary : colors.onSurfaceVariant,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isUnread) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        key: ValueKey<String>(
                          'notification-unread-${notification.id}',
                        ),
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notification.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _formatDate(notification.createdAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    if (isMutating)
                      const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();

    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/'
        '${twoDigits(local.month)}/'
        '${local.year} '
        '• '
        '${twoDigits(local.hour)}:'
        '${twoDigits(local.minute)}';
  }
}

final class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxxl,
          vertical: 80,
        ),
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 64,
            color: colors.onSurfaceVariant.withValues(alpha: 0.45),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'لا توجد إشعارات',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'ستظهر هنا تنبيهات الطلبات والتحديثات المهمة.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

final class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: AppCard(
        color: colors.errorContainer,
        radius: AppRadius.md,
        padding: const EdgeInsets.all(AppSpacing.md),
        shadows: const [],
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
