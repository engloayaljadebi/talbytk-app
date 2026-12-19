import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_record_card.dart';

class AttendanceHistoryTab extends StatelessWidget {
  const AttendanceHistoryTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  Future<void> _pickDateRange(BuildContext context) async {
    final state = controller.state;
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

    await controller.setDateRange(
      fromWorkDate: AttendanceWorkCalendar.formatDate(picked.start),
      toWorkDate: AttendanceWorkCalendar.formatDate(picked.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final records = state.filteredRecords;
    final report = state.periodReport;
    final visibleEmployeeSummaries = state.selectedMembershipFilterId == null
        ? report.employeeSummaries
        : report.employeeSummaries
              .where((e) => e.membershipId == state.selectedMembershipFilterId)
              .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              key: const ValueKey('attendance-preset-current-month'),
              label: const Text('هذا الشهر'),
              selected: state.datePreset == AttendanceDatePreset.currentMonth,
              onSelected: state.isRefreshing
                  ? null
                  : (_) => unawaited(controller.selectCurrentMonth()),
            ),
            ChoiceChip(
              key: const ValueKey('attendance-preset-previous-month'),
              label: const Text('الشهر السابق'),
              selected: state.datePreset == AttendanceDatePreset.previousMonth,
              onSelected: state.isRefreshing
                  ? null
                  : (_) => unawaited(controller.selectPreviousMonth()),
            ),
            ChoiceChip(
              key: const ValueKey('attendance-preset-last-14'),
              label: const Text('آخر 14 يوماً'),
              selected: state.datePreset == AttendanceDatePreset.last14Days,
              onSelected: state.isRefreshing
                  ? null
                  : (_) => unawaited(controller.selectLast14Days()),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          key: const ValueKey('attendance-history-date-range'),
          onPressed: state.isRefreshing
              ? null
              : () => unawaited(_pickDateRange(context)),
          icon: const Icon(Icons.date_range_outlined),
          label: Text(
            'النطاق: ${state.fromWorkDate} ← ${state.toWorkDate}',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _PeriodAttendanceSummaryCard(
          report: report,
          employeeSummaries: visibleEmployeeSummaries,
          fromWorkDate: state.fromWorkDate,
          toWorkDate: state.toWorkDate,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          key: const ValueKey('attendance-history-employee-filter'),
          initialValue: state.selectedMembershipFilterId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'تصفية حسب الموظف',
            border: OutlineInputBorder(),
            isDense: true,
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
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: state.statusFilter == AttendanceHistoryStatusFilter.all,
              onSelected: (_) =>
                  controller.setStatusFilter(AttendanceHistoryStatusFilter.all),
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
        const SizedBox(height: AppSpacing.md),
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

class _PeriodAttendanceSummaryCard extends StatelessWidget {
  const _PeriodAttendanceSummaryCard({
    required this.report,
    required this.employeeSummaries,
    required this.fromWorkDate,
    required this.toWorkDate,
  });

  final AttendancePeriodReport report;
  final List<AttendanceEmployeeReportSummary> employeeSummaries;
  final String fromWorkDate;
  final String toWorkDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      key: const ValueKey('attendance-period-report-card'),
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
                Icon(Icons.analytics_outlined, size: 18, color: colors.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'تقرير فتح النشاط ودوام الموظفين',
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'الفترة: $fromWorkDate ← $toWorkDate',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _ReportMetricBox(
                    key: const ValueKey('report-business-open-days'),
                    label: 'فتح النشاط (باليوم)',
                    value: '${report.businessOpenDays} يوم',
                    subtitle:
                        report.businessCompletedDays ==
                                report.businessOpenDays &&
                            report.businessCompletedPeriods ==
                                report.businessCompletedDays
                        ? null
                        : 'أيام مكتملة: ${report.businessCompletedDays} · فترات مكتملة: ${report.businessCompletedPeriods}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ReportMetricBox(
                    key: const ValueKey('report-business-open-hours'),
                    label: 'فتح النشاط (بالساعة)',
                    value: AttendanceReportCalculator.formatDurationCompact(
                      report.businessOpenDuration,
                    ),
                    subtitle:
                        report.approvedBusinessOpenDuration ==
                            report.businessOpenDuration
                        ? null
                        : 'معتمد: ${AttendanceReportCalculator.formatDurationCompact(report.approvedBusinessOpenDuration)}',
                  ),
                ),
              ],
            ),
            if (report.openRecordsCount > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'ملاحظة: يوجد ${report.openRecordsCount} سجل حضور مفتوح بانتظار تسجيل الانصراف.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (employeeSummaries.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              Text('ساعات دوام الموظفين', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              for (final emp in employeeSummaries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          emp.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${emp.workedDays} يوم · ${emp.totalPeriods} فترة · ${AttendanceReportCalculator.formatDurationCompact(emp.totalDuration)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.primary,
              fontWeight: AppFontWeights.bold,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
