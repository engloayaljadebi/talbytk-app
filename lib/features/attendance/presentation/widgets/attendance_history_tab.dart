import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_auto_check_out_service.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_record_card.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

class AttendanceHistoryTab extends StatefulWidget {
  const AttendanceHistoryTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  @override
  State<AttendanceHistoryTab> createState() => _AttendanceHistoryTabState();
}

class _AttendanceHistoryTabState extends State<AttendanceHistoryTab> {
  bool _filtersExpanded = false;

  Future<void> _pickDateRange(BuildContext context) async {
    final state = widget.controller.state;
    final initialStart = AttendanceWorkCalendar.parseDate(state.fromWorkDate);
    final initialEnd = AttendanceWorkCalendar.parseDate(state.toWorkDate);
    final now = DateTime.now().toUtc();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.utc(2024, 1, 1),
      lastDate: DateTime.utc(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      helpText: 'اختر نطاق التاريخ (بحد أقصى 31 يوماً)',
    );
    if (picked == null) return;

    await widget.controller.setDateRange(
      fromWorkDate: AttendanceWorkCalendar.formatDate(picked.start),
      toWorkDate: AttendanceWorkCalendar.formatDate(picked.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final state = controller.state;
    final records = state.filteredRecords;
    final report = state.periodReport;
    final visibleEmployeeSummaries = state.selectedMembershipFilterId == null
        ? report.employeeSummaries
        : report.employeeSummaries
              .where((e) => e.membershipId == state.selectedMembershipFilterId)
              .toList(growable: false);
    final hasActiveFilter =
        state.selectedMembershipFilterId != null ||
        state.statusFilter != AttendanceHistoryStatusFilter.all;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.micro),
                decoration: BoxDecoration(
                  color: AttendanceUi.fieldFill(context),
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Row(
                  children: [
                    _PresetSegment(
                      key: const ValueKey('attendance-preset-current-month'),
                      label: 'الشهر',
                      selected:
                          state.datePreset == AttendanceDatePreset.currentMonth,
                      enabled: !state.isRefreshing,
                      onTap: () => unawaited(controller.selectCurrentMonth()),
                    ),
                    _PresetSegment(
                      key: const ValueKey('attendance-preset-previous-month'),
                      label: 'السابق',
                      selected:
                          state.datePreset ==
                          AttendanceDatePreset.previousMonth,
                      enabled: !state.isRefreshing,
                      onTap: () => unawaited(controller.selectPreviousMonth()),
                    ),
                    _PresetSegment(
                      key: const ValueKey('attendance-preset-last-14'),
                      label: '14 يوماً',
                      selected:
                          state.datePreset == AttendanceDatePreset.last14Days,
                      enabled: !state.isRefreshing,
                      onTap: () => unawaited(controller.selectLast14Days()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Tooltip(
              message: 'اختر نطاق التاريخ',
              child: Material(
                color: AttendanceUi.fieldFill(context),
                borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                child: InkWell(
                  key: const ValueKey('attendance-history-date-range'),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  onTap: state.isRefreshing
                      ? null
                      : () => unawaited(_pickDateRange(context)),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.date_range_outlined,
                      size: AppIcons.medium,
                      color: state.isRefreshing
                          ? AttendanceUi.textSecondary(context)
                          : colors.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.micro),
            Tooltip(
              message: _filtersExpanded
                  ? 'إخفاء التصفية'
                  : 'إظهار التصفية حسب الموظف والحالة',
              child: Badge(
                isLabelVisible: !_filtersExpanded && hasActiveFilter,
                smallSize: 8,
                backgroundColor: colors.primary,
                child: Material(
                  color: _filtersExpanded || hasActiveFilter
                      ? colors.primary.withValues(alpha: 0.14)
                      : AttendanceUi.fieldFill(context),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  child: InkWell(
                    key: const ValueKey('attendance-history-filter-toggle'),
                    borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                    onTap: () =>
                        setState(() => _filtersExpanded = !_filtersExpanded),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        _filtersExpanded
                            ? Icons.filter_alt_rounded
                            : Icons.filter_alt_outlined,
                        size: AppIcons.medium,
                        color: _filtersExpanded || hasActiveFilter
                            ? colors.primary
                            : AttendanceUi.textSecondary(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.micro),
        Text(
          '${state.fromWorkDate} ← ${state.toWorkDate}',
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AttendanceUi.textSecondary(context),
          ),
        ),
        if (_filtersExpanded) ...[
          const SizedBox(height: AppSpacing.sm),
          AttendanceElevatedCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            radius: AppRadius.input,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String?>(
                  key: const ValueKey('attendance-history-employee-filter'),
                  initialValue: state.selectedMembershipFilterId,
                  isExpanded: true,
                  decoration: AttendanceUi.fieldDecoration(
                    context,
                    labelText: 'تصفية حسب الموظف',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('جميع الموظفين'),
                    ),
                    for (final member in state.members)
                      DropdownMenuItem<String?>(
                        value: member.membershipId,
                        child: Text(
                          member.displayName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      unawaited(controller.setHistoryEmployeeFilter(value)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ChoiceChip(
                      label: const Text('الكل'),
                      selected:
                          state.statusFilter ==
                          AttendanceHistoryStatusFilter.all,
                      onSelected: (_) => controller.setStatusFilter(
                        AttendanceHistoryStatusFilter.all,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('يحتاج مراجعة'),
                      selected:
                          state.statusFilter ==
                          AttendanceHistoryStatusFilter.needsReview,
                      onSelected: (_) => controller.setStatusFilter(
                        AttendanceHistoryStatusFilter.needsReview,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('بانتظار المزامنة'),
                      selected:
                          state.statusFilter ==
                          AttendanceHistoryStatusFilter.pendingSync,
                      onSelected: (_) => controller.setStatusFilter(
                        AttendanceHistoryStatusFilter.pendingSync,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        _PeriodAttendanceSummaryCard(
          report: report,
          employeeSummaries: visibleEmployeeSummaries,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (records.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(
              child: Text(
                'لا توجد سجلات حضور في هذا النطاق.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (final item in records)
            AttendanceRecordCard(
              item: item,
              compactCollapsible: true,
              isAutoCheckOut: AttendanceAutoCheckOutService.isAutoCheckOutRecord(
                record: item.record,
                schedules: state.allBusinessSchedules,
              ),
              employeeName:
                  state
                      .findMember(item.record.businessMembershipId)
                      ?.displayName ??
                  '#${item.record.businessMembershipId.substring(item.record.businessMembershipId.length - 6)}',
              formatInstant: controller.formatInstant,
            ),
      ],
    );
  }
}

class _PresetSegment extends StatelessWidget {
  const _PresetSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 38),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
          decoration: BoxDecoration(
            color: selected
                ? (isDark
                      ? colors.surfaceContainerHigh
                      : AppColors.surfaceElevated)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: selected ? AttendanceUi.badgeShadow(context) : const [],
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: selected
                  ? AppFontWeights.bold
                  : AppFontWeights.semiBold,
              color: !enabled
                  ? AttendanceUi.textSecondary(context)
                  : selected
                  ? AttendanceUi.textPrimary(context)
                  : AttendanceUi.textSecondary(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodAttendanceSummaryCard extends StatefulWidget {
  const _PeriodAttendanceSummaryCard({
    required this.report,
    required this.employeeSummaries,
  });

  final AttendancePeriodReport report;
  final List<AttendanceEmployeeReportSummary> employeeSummaries;

  @override
  State<_PeriodAttendanceSummaryCard> createState() =>
      _PeriodAttendanceSummaryCardState();
}

class _PeriodAttendanceSummaryCardState
    extends State<_PeriodAttendanceSummaryCard> {
  bool _detailsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final employeeSummaries = widget.employeeSummaries;
    final colors = Theme.of(context).colorScheme;

    final openDaysSubtitle =
        report.businessCompletedDays == report.businessOpenDays &&
            report.businessCompletedPeriods == report.businessCompletedDays
        ? null
        : 'مكتمل: ${report.businessCompletedDays} · فترات: ${report.businessCompletedPeriods}';
    final openHoursSubtitle =
        report.approvedBusinessOpenDuration == report.businessOpenDuration
        ? null
        : 'معتمد: ${AttendanceReportCalculator.formatDurationCompact(report.approvedBusinessOpenDuration)}';

    return AttendanceElevatedCard(
      key: const ValueKey('attendance-period-report-card'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      radius: AppRadius.input,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _ReportMetricBox(
                  key: const ValueKey('report-business-open-days'),
                  label: 'أيام الفتح',
                  value: '${report.businessOpenDays} يوم',
                  subtitle: _detailsExpanded ? openDaysSubtitle : null,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _ReportMetricBox(
                  key: const ValueKey('report-business-open-hours'),
                  label: 'ساعات الفتح',
                  value: AttendanceReportCalculator.formatDurationCompact(
                    report.businessOpenDuration,
                  ),
                  subtitle: _detailsExpanded ? openHoursSubtitle : null,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Tooltip(
                message: _detailsExpanded
                    ? 'إخفاء تفاصيل التقرير'
                    : 'عرض تفاصيل التقرير وساعات الموظفين',
                child: Material(
                  color: _detailsExpanded
                      ? colors.primary.withValues(alpha: 0.14)
                      : AttendanceUi.fieldFill(context),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  child: InkWell(
                    key: const ValueKey('attendance-report-details-toggle'),
                    borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                    onTap: () =>
                        setState(() => _detailsExpanded = !_detailsExpanded),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        _detailsExpanded
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: AppIcons.medium,
                        color: _detailsExpanded
                            ? colors.primary
                            : AttendanceUi.textSecondary(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_detailsExpanded) ...[
            if (report.openRecordsCount > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'ملاحظة: يوجد ${report.openRecordsCount} سجل حضور مفتوح بانتظار تسجيل الانصراف.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.warningStrong,
                ),
              ),
            ],
            if (employeeSummaries.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Divider(height: 1, color: AttendanceUi.divider(context)),
              const SizedBox(height: AppSpacing.xs),
              for (final emp in employeeSummaries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          emp.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.small,
                            fontWeight: AppFontWeights.semiBold,
                            color: AttendanceUi.textPrimary(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.micro,
                        ),
                        decoration: BoxDecoration(
                          color: AttendanceUi.accentRedSoft,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          '${emp.workedDays} يوم · ${AttendanceReportCalculator.formatDurationCompact(emp.totalDuration)}',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption,
                            fontWeight: AppFontWeights.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ReportMetricBox extends StatelessWidget {
  const _ReportMetricBox({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AttendanceUi.fieldFill(context),
        borderRadius: BorderRadius.circular(AppRadius.iconBadge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.captionCompact,
              fontWeight: AppFontWeights.semiBold,
              color: AttendanceUi.textSecondary(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.titleSmall,
              color: colors.primary,
              fontWeight: AppFontWeights.extraBold,
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: TextStyle(
                  fontSize: AppFontSizes.tiny,
                  color: AttendanceUi.textSecondary(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
