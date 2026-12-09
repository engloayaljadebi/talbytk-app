import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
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

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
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
                  state.findMember(item.record.businessMembershipId)?.displayName ??
                  '#${item.record.businessMembershipId.substring(item.record.businessMembershipId.length - 6)}',
              formatInstant: controller.formatInstant,
            ),
      ],
    );
  }
}
