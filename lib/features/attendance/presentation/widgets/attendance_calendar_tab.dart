import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_create_employee_sheet.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_pin_management_sheet.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';
import 'package:talbytk_api/talbytk_api.dart';

class AttendanceCalendarTab extends StatelessWidget {
  const AttendanceCalendarTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  static const Map<int, String> _dayNames = {
    1: 'الاثنين',
    2: 'الثلاثاء',
    3: 'الأربعاء',
    4: 'الخميس',
    5: 'الجمعة',
    6: 'السبت',
    7: 'الأحد',
  };

  static const Map<String, String> _leaveTypeNames = {
    'annual': 'سنوية',
    'sick': 'مرضية',
    'unpaid': 'بدون راتب',
    'other': 'أخرى',
  };

  String _formatTimeOfDay(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}:00';
  }

  TimeOfDay _parseShiftTime(String? raw, TimeOfDay fallback) {
    if (raw == null || raw.length < 5) return fallback;
    final parts = raw.split(':');
    if (parts.length < 2) return fallback;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return fallback;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  Future<void> _openScheduleSheet(
    BuildContext context,
    String membershipId, {
    EmployeeWorkScheduleRecord? existing,
  }) async {
    var dayOfWeek = existing?.dayOfWeek ?? 6;
    var isRestDay = existing?.isRestDay ?? false;
    var startsAt = _parseShiftTime(
      existing?.startsAt,
      const TimeOfDay(hour: 8, minute: 0),
    );
    var endsAt = _parseShiftTime(
      existing?.endsAt,
      const TimeOfDay(hour: 18, minute: 0),
    );
    var endDayOffset = existing?.endDayOffset ?? 0;
    var effectiveFrom =
        existing?.effectiveFrom ??
        AttendanceWorkCalendar.formatDate(DateTime.now().toUtc());
    String? localError;
    bool busy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null
                          ? 'إضافة جدول دوام'
                          : 'تعديل جدول ${_dayNames[existing.dayOfWeek] ?? ""}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (existing == null)
                      DropdownButtonFormField<int>(
                        initialValue: dayOfWeek,
                        decoration: const InputDecoration(
                          labelText: 'اليوم',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _dayNames.entries
                            .map(
                              (e) => DropdownMenuItem<int>(
                                value: e.key,
                                child: Text(e.value),
                              ),
                            )
                            .toList(),
                        onChanged: busy
                            ? null
                            : (v) {
                                if (v != null) {
                                  setSheetState(() => dayOfWeek = v);
                                }
                              },
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('يوم راحة'),
                      value: isRestDay,
                      onChanged: busy
                          ? null
                          : (val) => setSheetState(() {
                              isRestDay = val;
                              if (val) endDayOffset = 0;
                            }),
                    ),
                    if (!isRestDay) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () async {
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: startsAt,
                                      );
                                      if (picked != null &&
                                          sheetContext.mounted) {
                                        setSheetState(() => startsAt = picked);
                                      }
                                    },
                              child: Text(
                                'بدء: ${_formatTimeOfDay(startsAt).substring(0, 5)}',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () async {
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: endsAt,
                                      );
                                      if (picked != null &&
                                          sheetContext.mounted) {
                                        setSheetState(() => endsAt = picked);
                                      }
                                    },
                              child: Text(
                                'انتهاء: ${_formatTimeOfDay(endsAt).substring(0, 5)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('يمتد لليوم التالي (وردية ليلية)'),
                        value: endDayOffset == 1,
                        onChanged: busy
                            ? null
                            : (v) => setSheetState(
                                () => endDayOffset = (v == true) ? 1 : 0,
                              ),
                      ),
                    ],
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              final initial = AttendanceWorkCalendar.parseDate(
                                effectiveFrom,
                              );
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: initial,
                                firstDate: DateTime.utc(2024, 1, 1),
                                lastDate: DateTime.utc(2030, 12, 31),
                              );
                              if (picked != null && sheetContext.mounted) {
                                setSheetState(
                                  () => effectiveFrom =
                                      AttendanceWorkCalendar.formatDate(picked),
                                );
                              }
                            },
                      icon: const Icon(Icons.event_outlined),
                      label: Text('ساري من: $effectiveFrom'),
                    ),
                    if (localError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        localError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              setSheetState(() {
                                busy = true;
                                localError = null;
                              });
                              try {
                                if (existing == null) {
                                  await controller.createSchedule(
                                    membershipId: membershipId,
                                    dayOfWeek: dayOfWeek,
                                    isRestDay: isRestDay,
                                    startsAt: isRestDay
                                        ? null
                                        : _formatTimeOfDay(startsAt),
                                    endsAt: isRestDay
                                        ? null
                                        : _formatTimeOfDay(endsAt),
                                    endDayOffset: endDayOffset,
                                    effectiveFrom: effectiveFrom,
                                  );
                                } else {
                                  await controller.reviseSchedule(
                                    membershipId: membershipId,
                                    scheduleId: existing.id,
                                    expectedVersion: existing.version,
                                    isRestDay: isRestDay,
                                    startsAt: isRestDay
                                        ? null
                                        : _formatTimeOfDay(startsAt),
                                    endsAt: isRestDay
                                        ? null
                                        : _formatTimeOfDay(endsAt),
                                    endDayOffset: endDayOffset,
                                    effectiveFrom: effectiveFrom,
                                  );
                                }
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              } catch (_) {
                                if (sheetContext.mounted) {
                                  setSheetState(() {
                                    busy = false;
                                    localError =
                                        controller.state.bannerMessage ??
                                        'تعذر حفظ جدول الدوام.';
                                  });
                                }
                              }
                            },
                      child: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('حفظ الجدول'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openLeaveSheet(
    BuildContext context,
    String membershipId,
  ) async {
    var leaveType = AttendanceLeaveCreateRequestTypeEnum.annual;
    var startsOn = AttendanceWorkCalendar.formatDate(DateTime.now().toUtc());
    var endsOn = startsOn;
    final reasonController = TextEditingController();
    String? localError;
    bool busy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إضافة إجازة للموظف',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<
                      AttendanceLeaveCreateRequestTypeEnum
                    >(
                      initialValue: leaveType,
                      decoration: const InputDecoration(
                        labelText: 'نوع الإجازة',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: AttendanceLeaveCreateRequestTypeEnum.annual,
                          child: Text('سنوية'),
                        ),
                        DropdownMenuItem(
                          value: AttendanceLeaveCreateRequestTypeEnum.sick,
                          child: Text('مرضية'),
                        ),
                        DropdownMenuItem(
                          value: AttendanceLeaveCreateRequestTypeEnum.unpaid,
                          child: Text('بدون راتب'),
                        ),
                        DropdownMenuItem(
                          value: AttendanceLeaveCreateRequestTypeEnum.other,
                          child: Text('أخرى'),
                        ),
                      ],
                      onChanged: busy
                          ? null
                          : (val) {
                              if (val != null) {
                                setSheetState(() => leaveType = val);
                              }
                            },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime.utc(2024, 1, 1),
                                lastDate: DateTime.utc(2030, 12, 31),
                                initialDateRange: DateTimeRange(
                                  start: AttendanceWorkCalendar.parseDate(
                                    startsOn,
                                  ),
                                  end: AttendanceWorkCalendar.parseDate(endsOn),
                                ),
                              );
                              if (picked != null && sheetContext.mounted) {
                                setSheetState(() {
                                  startsOn = AttendanceWorkCalendar.formatDate(
                                    picked.start,
                                  );
                                  endsOn = AttendanceWorkCalendar.formatDate(
                                    picked.end,
                                  );
                                });
                              }
                            },
                      icon: const Icon(Icons.date_range_outlined),
                      label: Text('من $startsOn إلى $endsOn'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: reasonController,
                      enabled: !busy,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'السبب (اختياري)',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                    if (localError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        localError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              setSheetState(() {
                                busy = true;
                                localError = null;
                              });
                              try {
                                await controller.createLeave(
                                  membershipId: membershipId,
                                  type: leaveType,
                                  startsOn: startsOn,
                                  endsOn: endsOn,
                                  reason: reasonController.text.trim(),
                                );
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              } catch (_) {
                                if (sheetContext.mounted) {
                                  setSheetState(() {
                                    busy = false;
                                    localError =
                                        controller.state.bannerMessage ??
                                        'تعذر تسجيل الإجازة.';
                                  });
                                }
                              }
                            },
                      child: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('حفظ الإجازة'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final selectedMembershipId = state.selectedCalendarMembershipId;
    final selectedMember = selectedMembershipId == null
        ? null
        : state.findMember(selectedMembershipId);
    final pinStatus = selectedMembershipId == null
        ? null
        : state.pinStatusByMembershipId[selectedMembershipId];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AttendanceElevatedCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttendanceSectionHeader(
                icon: Icons.people_outline_rounded,
                title: 'الموظفون',
                trailing: AttendancePrimaryButton(
                  key: const ValueKey('attendance-add-employee'),
                  onPressed: state.isMutating
                      ? null
                      : () => unawaited(
                          showAttendanceCreateEmployeeSheet(
                            context: context,
                            controller: controller,
                            allowManagerRole: state.actorIsOwner,
                          ),
                        ),
                  icon: Icons.person_add_alt_1_outlined,
                  label: 'إضافة موظف',
                  compact: true,
                ),
              ),
              if (state.members.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('attendance-calendar-employee-selector'),
                  initialValue: selectedMembershipId,
                  isExpanded: true,
                  decoration: AttendanceUi.fieldDecoration(
                    context,
                    labelText: 'الموظف',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  items: state.members
                      .map(
                        (m) => DropdownMenuItem<String>(
                          value: m.membershipId,
                          child: Text(
                            m.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      unawaited(controller.selectCalendarEmployee(value));
                    }
                  },
                ),
              ],
              if (selectedMember != null && pinStatus != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AttendanceUi.fieldFill(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const AttendanceIconBadge(
                        icon: Icons.vpn_key_outlined,
                        size: 36,
                        iconSize: 18,
                        radius: 11,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الرقم السري (PIN)',
                              style: TextStyle(
                                fontSize: AppFontSizes.smallPlus,
                                fontWeight: AppFontWeights.bold,
                                color: AttendanceUi.textPrimary(context),
                              ),
                            ),
                            Text(
                              pinStatus.canVerifyOffline
                                  ? 'مفعّل محلياً'
                                  : describeAttendancePinStatus(pinStatus),
                              style: TextStyle(
                                fontSize: AppFontSizes.captionCompact,
                                color: AttendanceUi.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('attendance-calendar-manage-pin'),
                        onPressed: state.isMutating
                            ? null
                            : () => unawaited(
                                showAttendancePinManagementSheet(
                                  context: context,
                                  employeeName: selectedMember.displayName,
                                  pinStatus: pinStatus,
                                  onSet: (pin) => controller.setEmployeePin(
                                    membershipId: selectedMember.membershipId,
                                    pin: pin,
                                  ),
                                  onRevoke: () => controller.revokeEmployeePin(
                                    membershipId: selectedMember.membershipId,
                                  ),
                                ),
                              ),
                        style: TextButton.styleFrom(
                          foregroundColor: AttendanceUi.accentRed,
                          textStyle: const TextStyle(
                            fontWeight: AppFontWeights.bold,
                            fontSize: AppFontSizes.smallPlus,
                          ),
                        ),
                        child: const Text('إدارة'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AttendanceElevatedCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttendanceSectionHeader(
                icon: Icons.schedule_outlined,
                title: 'جداول الدوام',
                trailing: selectedMembershipId == null
                    ? null
                    : AttendancePrimaryButton(
                        key: const ValueKey('attendance-add-schedule'),
                        onPressed: state.isMutating
                            ? null
                            : () => unawaited(
                                _openScheduleSheet(
                                  context,
                                  selectedMembershipId,
                                ),
                              ),
                        icon: Icons.add_rounded,
                        label: 'إضافة جدول',
                        compact: true,
                      ),
              ),
              const SizedBox(height: 10),
              if (state.schedules.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'لا توجد جداول مسجلة',
                    style: TextStyle(
                      fontSize: AppFontSizes.small,
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                )
              else
                for (var i = 0; i < state.schedules.length; i++) ...[
                  if (i > 0)
                    Divider(height: 12, color: AttendanceUi.divider(context)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_dayNames[state.schedules[i].dayOfWeek] ?? "يوم ${state.schedules[i].dayOfWeek}"} · '
                              '${state.schedules[i].isRestDay ? "يوم راحة" : "${state.schedules[i].startsAt?.substring(0, 5)} - ${state.schedules[i].endsAt?.substring(0, 5)}${state.schedules[i].endDayOffset == 1 ? " (+1)" : ""}"}',
                              style: TextStyle(
                                fontSize: AppFontSizes.smallPlus,
                                fontWeight: AppFontWeights.semiBold,
                                color: AttendanceUi.textPrimary(context),
                              ),
                            ),
                            Text(
                              'من ${state.schedules[i].effectiveFrom}${state.schedules[i].effectiveTo != null ? " إلى ${state.schedules[i].effectiveTo}" : ""}',
                              style: TextStyle(
                                fontSize: AppFontSizes.captionCompact,
                                color: AttendanceUi.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: ValueKey(
                          'attendance-revise-schedule-${state.schedules[i].id}',
                        ),
                        tooltip: 'تعديل الجدول',
                        onPressed:
                            state.isMutating || selectedMembershipId == null
                            ? null
                            : () => unawaited(
                                _openScheduleSheet(
                                  context,
                                  selectedMembershipId,
                                  existing: state.schedules[i],
                                ),
                              ),
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: AttendanceUi.accentRed,
                        ),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AttendanceElevatedCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttendanceSectionHeader(
                icon: Icons.event_busy_outlined,
                title: 'الإجازات',
                trailing: selectedMembershipId == null
                    ? null
                    : AttendancePrimaryButton(
                        key: const ValueKey('attendance-add-leave'),
                        onPressed: state.isMutating
                            ? null
                            : () => unawaited(
                                _openLeaveSheet(context, selectedMembershipId),
                              ),
                        icon: Icons.event_busy_outlined,
                        label: 'إضافة إجازة',
                        compact: true,
                      ),
              ),
              const SizedBox(height: 10),
              if (state.leaves.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'لا توجد إجازات مسجلة',
                    style: TextStyle(
                      fontSize: AppFontSizes.small,
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                )
              else
                for (var i = 0; i < state.leaves.length; i++) ...[
                  if (i > 0)
                    Divider(height: 12, color: AttendanceUi.divider(context)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_leaveTypeNames[state.leaves[i].type] ?? state.leaves[i].type}: '
                              '${state.leaves[i].startsOn} ← ${state.leaves[i].endsOn}',
                              style: TextStyle(
                                fontSize: AppFontSizes.smallPlus,
                                fontWeight: AppFontWeights.semiBold,
                                color: AttendanceUi.textPrimary(context),
                              ),
                            ),
                            if (state.leaves[i].reason != null &&
                                state.leaves[i].reason!.isNotEmpty)
                              Text(
                                state.leaves[i].reason!,
                                style: TextStyle(
                                  fontSize: AppFontSizes.captionCompact,
                                  color: AttendanceUi.textSecondary(context),
                                ),
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        key: ValueKey(
                          'attendance-cancel-leave-${state.leaves[i].id}',
                        ),
                        onPressed: state.isMutating
                            ? null
                            : () => unawaited(
                                controller.cancelLeave(
                                  membershipId:
                                      state.leaves[i].businessMembershipId,
                                  leaveId: state.leaves[i].id,
                                  expectedVersion: state.leaves[i].version,
                                ),
                              ),
                        style: TextButton.styleFrom(
                          foregroundColor: AttendanceUi.accentRed,
                        ),
                        child: const Text('إلغاء'),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}
