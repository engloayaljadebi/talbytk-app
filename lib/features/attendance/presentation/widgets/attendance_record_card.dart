import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';

/// Shared attendance record summary card used in both History and Review tabs.
class AttendanceRecordCard extends StatelessWidget {
  const AttendanceRecordCard({
    super.key,
    required this.item,
    required this.employeeName,
    required this.formatInstant,
    this.footer,
  });

  final AttendanceManagedRecordItem item;
  final String employeeName;
  final String Function(DateTime? utcInstant) formatInstant;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final record = item.record;

    final durationInfo = AttendanceReportCalculator.evaluateRecord(record);

    final (syncLabel, syncColor) = switch (item.syncState) {
      AttendanceRecordSyncState.synced => ('متزامن', AppColors.successStrong),
      AttendanceRecordSyncState.pendingSync => (
        'بانتظار المزامنة',
        AppColors.warningStrong,
      ),
      AttendanceRecordSyncState.failedSync => (
        'تعذرت المزامنة',
        colors.error,
      ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    employeeName,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  record.workDate,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _StatusBadge(label: syncLabel, color: syncColor),
                _StatusBadge(
                  label: 'دخول: ${_approvalText(record.checkInApprovalStatus)}',
                  color: _approvalColor(record.checkInApprovalStatus, colors),
                ),
                if (record.checkOutAt != null ||
                    record.checkOutReportedAt != null)
                  _StatusBadge(
                    label:
                        'خروج: ${_approvalText(record.checkOutApprovalStatus)}',
                    color: _approvalColor(
                      record.checkOutApprovalStatus,
                      colors,
                    ),
                  ),
                if (record.requiresReview)
                  _StatusBadge(
                    label: 'يحتاج مراجعة',
                    color: AppColors.warningStrong,
                  ),
                if (durationInfo.duration != null)
                  _StatusBadge(
                    label:
                        'المدة: ${AttendanceReportCalculator.formatDurationCompact(durationInfo.duration!)}',
                    color: durationInfo.isApproved
                        ? AppColors.successStrong
                        : colors.primary,
                  )
                else if (durationInfo.isOpen)
                  _StatusBadge(
                    label: 'مفتوح (لم ينصرف بعد)',
                    color: AppColors.warningStrong,
                  )
                else if (durationInfo.isRejected)
                  _StatusBadge(
                    label: 'سجل مرفوض',
                    color: colors.error,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _TimeSlot(
                    label: 'الحضور',
                    time: formatInstant(
                      record.checkInAt ?? record.checkInReportedAt,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _TimeSlot(
                    label: 'الانصراف',
                    time: formatInstant(
                      record.checkOutAt ?? record.checkOutReportedAt,
                    ),
                  ),
                ),
              ],
            ),
            if (record.correctionReason != null &&
                record.correctionReason!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'سبب التصحيح: ${record.correctionReason}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.sm),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              footer!,
            ],
          ],
        ),
      ),
    );
  }

  static String _approvalText(String status) {
    return switch (status) {
      'approved' => 'معتمد',
      'rejected' => 'مرفوض',
      _ => 'قيد المراجعة',
    };
  }

  static Color _approvalColor(String status, ColorScheme colors) {
    return switch (status) {
      'approved' => AppColors.successStrong,
      'rejected' => colors.error,
      _ => colors.primary,
    };
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.micro,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: AppFontWeights.semiBold,
        ),
      ),
    );
  }
}

class _TimeSlot extends StatelessWidget {
  const _TimeSlot({required this.label, required this.time});

  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            time,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: AppFontWeights.semiBold,
            ),
          ),
        ],
      ),
    );
  }
}
