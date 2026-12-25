import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_record_card.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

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
        const SizedBox(height: 8),
        AttendanceSoftButton(
          key: const ValueKey('attendance-history-date-range'),
          height: 44,
          onPressed: state.isRefreshing
              ? null
              : () => unawaited(_pickDateRange(context)),
          icon: Icons.date_range_outlined,
          label: 'النطاق: ${state.fromWorkDate} ← ${state.toWorkDate}',
        ),
        const SizedBox(height: 12),
        _PeriodAttendanceSummaryCard(
          report: report,
          employeeSummaries: visibleEmployeeSummaries,
          fromWorkDate: state.fromWorkDate,
          toWorkDate: state.toWorkDate,
        ),
        const SizedBox(height: 12),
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
    return AttendanceElevatedCard(
      key: const ValueKey('attendance-period-report-card'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AttendanceSectionHeader(
            icon: Icons.analytics_outlined,
            title: 'ملخص الدوام',
            subtitle: '$fromWorkDate ← $toWorkDate',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ReportMetricBox(
                  key: const ValueKey('report-business-open-days'),
                  label: 'أيام الفتح',
                  value: '${report.businessOpenDays} يوم',
                  subtitle:
                      report.businessCompletedDays == report.businessOpenDays &&
                          report.businessCompletedPeriods ==
                              report.businessCompletedDays
                      ? null
                      : 'مكتمل: ${report.businessCompletedDays} · فترات: ${report.businessCompletedPeriods}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReportMetricBox(
                  key: const ValueKey('report-business-open-hours'),
                  label: 'إجمالي الساعات',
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
          if (employeeSummaries.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: AttendanceUi.divider(context)),
            const SizedBox(height: 10),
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
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AttendanceUi.accentRedSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${emp.workedDays} يوم · ${AttendanceReportCalculator.formatDurationCompact(emp.totalDuration)}',
                        style: const TextStyle(
                          fontSize: AppFontSizes.caption,
                          fontWeight: AppFontWeights.bold,
                          color: AttendanceUi.accentRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AttendanceUi.fieldFill(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppFontSizes.captionCompact,
              fontWeight: AppFontWeights.semiBold,
              color: AttendanceUi.textSecondary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: AppFontSizes.titleSmall,
              color: AttendanceUi.accentRed,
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
