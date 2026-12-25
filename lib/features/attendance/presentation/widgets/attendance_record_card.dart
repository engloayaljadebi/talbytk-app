import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

/// Shared attendance record summary card used in both History and Review tabs.
class AttendanceRecordCard extends StatefulWidget {
  const AttendanceRecordCard({
    super.key,
    required this.item,
    required this.employeeName,
    required this.formatInstant,
    this.footer,
    this.compactCollapsible = false,
    this.isAutoCheckOut = false,
  });

  final AttendanceManagedRecordItem item;
  final String employeeName;
  final String Function(DateTime? utcInstant) formatInstant;
  final Widget? footer;

  /// When true, renders a compact single-line row that expands on tap to show
  /// all record details (used in the History tab for Design B).
  final bool compactCollapsible;

  /// Derived flag indicating the check-out time matches the scheduled shift
  /// end to the exact second.
  final bool isAutoCheckOut;

  @override
  State<AttendanceRecordCard> createState() => _AttendanceRecordCardState();
}

class _AttendanceRecordCardState extends State<AttendanceRecordCard> {
  bool _expanded = false;

  String _shortDate(String workDate) {
    if (workDate.length >= 10) {
      return workDate.substring(5, 10);
    }
    return workDate;
  }

  String _compactTime(DateTime? utcInstant) {
    if (utcInstant == null) return '—';
    final formatted = widget.formatInstant(utcInstant);
    final match = RegExp(r'\d{2}:\d{2}').firstMatch(formatted);
    return match?.group(0) ?? formatted;
  }

  ({IconData icon, Color color, String tooltip}) _collapsedStatusVisual(
    AttendanceManagedRecordItem item,
    AttendanceRecordDuration durationInfo,
    ColorScheme colors,
  ) {
    if (item.syncState == AttendanceRecordSyncState.failedSync) {
      return (
        icon: Icons.cloud_off_rounded,
        color: colors.error,
        tooltip: 'تعذرت المزامنة',
      );
    }
    if (durationInfo.isRejected) {
      return (
        icon: Icons.cancel_outlined,
        color: colors.error,
        tooltip: 'سجل مرفوض',
      );
    }
    if (item.record.requiresReview || item.needsReview) {
      return (
        icon: Icons.priority_high_rounded,
        color: AppColors.warningStrong,
        tooltip: 'يحتاج مراجعة',
      );
    }
    if (durationInfo.isOpen) {
      return (
        icon: Icons.schedule_rounded,
        color: AppColors.info,
        tooltip: 'سجل مفتوح (لم ينصرف بعد)',
      );
    }
    if (item.syncState == AttendanceRecordSyncState.pendingSync) {
      return (
        icon: Icons.cloud_upload_outlined,
        color: AppColors.warningStrong,
        tooltip: 'بانتظار المزامنة',
      );
    }
    return (
      icon: Icons.check_rounded,
      color: AppColors.successStrong,
      tooltip: 'مكتمل ومتزامن',
    );
  }

  Widget _buildExpandedDetails(
    BuildContext context,
    AttendanceRecordDuration durationInfo,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final item = widget.item;
    final record = item.record;

    final (syncLabel, syncColor) = switch (item.syncState) {
      AttendanceRecordSyncState.synced => ('متزامن', AppColors.successStrong),
      AttendanceRecordSyncState.pendingSync => (
        'بانتظار المزامنة',
        AppColors.warningStrong,
      ),
      AttendanceRecordSyncState.failedSync => ('تعذرت المزامنة', colors.error),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compactCollapsible) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.employeeName,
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
        ] else ...[
          Text(
            record.workDate,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _StatusBadge(label: syncLabel, color: syncColor),
            _StatusBadge(
              label:
                  'دخول: ${_approvalText(record.checkInApprovalStatus)}',
              color: _approvalColor(
                record.checkInApprovalStatus,
                colors,
              ),
            ),
            if (record.checkOutAt != null || record.checkOutReportedAt != null)
              _StatusBadge(
                label:
                    'خروج: ${_approvalText(record.checkOutApprovalStatus)}',
                color: _approvalColor(
                  record.checkOutApprovalStatus,
                  colors,
                ),
              ),
            if (record.requiresReview)
              const _StatusBadge(
                label: 'يحتاج مراجعة',
                color: AppColors.warningStrong,
              ),
            if (widget.isAutoCheckOut)
              const _StatusBadge(
                label: 'تلقائي',
                color: AppColors.info,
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
              const _StatusBadge(
                label: 'مفتوح (لم ينصرف بعد)',
                color: AppColors.warningStrong,
              )
            else if (durationInfo.isRejected)
              _StatusBadge(label: 'سجل مرفوض', color: colors.error),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _TimeSlot(
                label: 'الحضور',
                time: widget.formatInstant(
                  record.checkInAt ?? record.checkInReportedAt,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _TimeSlot(
                label: 'الانصراف',
                time: widget.formatInstant(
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
        if (widget.footer != null) ...[
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          widget.footer!,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final record = widget.item.record;
    final durationInfo = AttendanceReportCalculator.evaluateRecord(record);

    if (!widget.compactCollapsible) {
      return Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _buildExpandedDetails(context, durationInfo),
        ),
      );
    }

    final statusVisual = _collapsedStatusVisual(
      widget.item,
      durationInfo,
      colors,
    );
    final inTime = _compactTime(record.checkInAt ?? record.checkInReportedAt);
    final outTime = _compactTime(
      record.checkOutAt ?? record.checkOutReportedAt,
    );

    return AttendanceElevatedCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: EdgeInsets.zero,
      radius: AppRadius.input,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('attendance-record-toggle-${record.id}'),
            borderRadius: BorderRadius.circular(AppRadius.input),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Text(
                      _shortDate(record.workDate),
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AttendanceUi.textSecondary(context),
                        fontWeight: AppFontWeights.semiBold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        widget.employeeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AttendanceUi.textPrimary(context),
                          fontWeight: AppFontWeights.semiBold,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '$inTime → $outTime',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AttendanceUi.textPrimary(context),
                        fontWeight: AppFontWeights.medium,
                      ),
                    ),
                    if (widget.isAutoCheckOut) ...[
                      const SizedBox(width: AppSpacing.micro),
                      const _StatusBadge(
                        label: 'تلقائي',
                        color: AppColors.info,
                      ),
                    ],
                    const SizedBox(width: AppSpacing.xs),
                    Tooltip(
                      message: statusVisual.tooltip,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: statusVisual.color.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          statusVisual.icon,
                          size: AppIcons.small,
                          color: statusVisual.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1, color: AttendanceUi.divider(context)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: _buildExpandedDetails(context, durationInfo),
            ),
          ],
        ],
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
