import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_create_employee_sheet.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_pin_management_sheet.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';
import 'package:talbytk_api/talbytk_api.dart';
import 'package:timezone/timezone.dart' as tz;

class AttendanceCalendarTab extends StatefulWidget {
  const AttendanceCalendarTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  @override
  State<AttendanceCalendarTab> createState() => _AttendanceCalendarTabState();
}

class _AttendanceCalendarTabState extends State<AttendanceCalendarTab> {
  bool _schedulesExpanded = true;
  bool _leavesExpanded = false;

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
    final controller = widget.controller;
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
    final nowUtc = DateTime.now().toUtc();
    DateTime businessToday;
    final tzName = controller.state.timezone;
    if (tzName != null && tzName.isNotEmpty) {
      try {
        final localNow = tz.TZDateTime.from(nowUtc, tz.getLocation(tzName));
        businessToday = DateTime.utc(localNow.year, localNow.month, localNow.day);
      } catch (_) {
        businessToday = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
      }
    } else {
      businessToday = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    }

    final DateTime minEffectiveDate;
    if (existing != null) {
      final originalStart = AttendanceWorkCalendar.parseDate(
        existing.effectiveFrom,
      );
      final base = originalStart.isAfter(businessToday)
          ? originalStart
          : businessToday;
      minEffectiveDate = base.add(const Duration(days: 1));
    } else {
      minEffectiveDate = businessToday;
    }

    var effectiveFrom = AttendanceWorkCalendar.formatDate(minEffectiveDate);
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
                              final parsed = AttendanceWorkCalendar.parseDate(
                                effectiveFrom,
                              );
                              final initial = parsed.isBefore(minEffectiveDate)
                                  ? minEffectiveDate
                                  : parsed;
                              final maxDate = DateTime.utc(2030, 12, 31);
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: initial.isAfter(maxDate)
                                    ? maxDate
                                    : initial,
                                firstDate: minEffectiveDate,
                                lastDate: maxDate,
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
                    if (existing != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'التعديل يسري من تاريخ جديد لحفظ سجل الحضور السابق.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AttendanceUi.textSecondary(context),
                        ),
                      ),
                    ],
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
    String membershipId, {
    String? employeeName,
  }) async {
    final controller = widget.controller;
    var leaveType = AttendanceLeaveCreateRequestTypeEnum.annual;
    var startsOn = AttendanceWorkCalendar.formatDate(DateTime.now().toUtc());
    var endsOn = startsOn;
    final reasonController = TextEditingController();
    String? localError;
    bool busy = false;

    const leaveOptions = [
      (AttendanceLeaveCreateRequestTypeEnum.annual, 'سنوية'),
      (AttendanceLeaveCreateRequestTypeEnum.sick, 'مرضية'),
      (AttendanceLeaveCreateRequestTypeEnum.unpaid, 'بدون راتب'),
      (AttendanceLeaveCreateRequestTypeEnum.other, 'أخرى'),
    ];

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
              Future<void> pickRange() async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime.utc(2024, 1, 1),
                  lastDate: DateTime.utc(2030, 12, 31),
                  initialDateRange: DateTimeRange(
                    start: AttendanceWorkCalendar.parseDate(startsOn),
                    end: AttendanceWorkCalendar.parseDate(endsOn),
                  ),
                );
                if (picked != null && sheetContext.mounted) {
                  setSheetState(() {
                    startsOn = AttendanceWorkCalendar.formatDate(picked.start);
                    endsOn = AttendanceWorkCalendar.formatDate(picked.end);
                  });
                }
              }

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      employeeName == null || employeeName.trim().isEmpty
                          ? 'إضافة إجازة للموظف'
                          : 'إجازة · $employeeName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: AppFontWeights.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final option in leaveOptions)
                          ChoiceChip(
                            label: Text(option.$2),
                            selected: leaveType == option.$1,
                            onSelected: busy
                                ? null
                                : (_) => setSheetState(
                                    () => leaveType = option.$1,
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _LeaveDateField(
                            label: 'من',
                            value: startsOn,
                            enabled: !busy,
                            onTap: () => unawaited(pickRange()),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: AppIcons.small,
                          ),
                        ),
                        Expanded(
                          child: _LeaveDateField(
                            label: 'إلى',
                            value: endsOn,
                            enabled: !busy,
                            onTap: () => unawaited(pickRange()),
                          ),
                        ),
                      ],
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
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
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
    final controller = widget.controller;
    final state = controller.state;
    final colors = Theme.of(context).colorScheme;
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
        Row(
          children: [
            Expanded(
              child: state.members.isNotEmpty
                  ? DropdownButtonFormField<String>(
                      key: const ValueKey(
                        'attendance-calendar-employee-selector',
                      ),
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
                    )
                  : Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: AttendanceUi.fieldFill(context),
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      child: Text(
                        'لا يوجد موظفون بعد',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AttendanceUi.textSecondary(context),
                        ),
                      ),
                    ),
            ),
            if (selectedMember != null && pinStatus != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Tooltip(
                message: 'إدارة الرقم السري (PIN)',
                child: Material(
                  color: AppColors.warningStrong.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  child: InkWell(
                    key: const ValueKey('attendance-calendar-manage-pin'),
                    borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                    onTap: state.isMutating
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
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.vpn_key_outlined,
                        size: AppIcons.medium,
                        color: AppColors.warningStrong,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.xs),
            Tooltip(
              message: 'إضافة موظف',
              child: Material(
                color: colors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                child: InkWell(
                  key: const ValueKey('attendance-add-employee'),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  onTap: state.isMutating
                      ? null
                      : () => unawaited(
                          showAttendanceCreateEmployeeSheet(
                            context: context,
                            controller: controller,
                            allowManagerRole: state.actorIsOwner,
                          ),
                        ),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.person_add_alt_1_outlined,
                      size: AppIcons.medium,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (selectedMember != null && pinStatus != null) ...[
          const SizedBox(height: AppSpacing.micro),
          Text(
            pinStatus.canVerifyOffline
                ? 'الرقم السري (PIN): مفعّل محلياً'
                : 'الرقم السري (PIN): ${describeAttendancePinStatus(pinStatus)}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AttendanceUi.textSecondary(context),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        _CollapsibleSectionCard(
          title: 'جداول الدوام',
          count: state.schedules.length,
          expanded: _schedulesExpanded,
          onToggle: () =>
              setState(() => _schedulesExpanded = !_schedulesExpanded),
          addKey: const ValueKey('attendance-add-schedule'),
          addTooltip: 'إضافة جدول دوام',
          onAdd: selectedMembershipId == null || state.isMutating
              ? null
              : () =>
                    unawaited(_openScheduleSheet(context, selectedMembershipId)),
          child: state.schedules.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    'لا توجد جداول مسجلة',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < state.schedules.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: AppSpacing.sm,
                          color: AttendanceUi.divider(context),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_dayNames[state.schedules[i].dayOfWeek] ?? "يوم ${state.schedules[i].dayOfWeek}"} · '
                                  '${state.schedules[i].isRestDay ? "يوم راحة" : "${state.schedules[i].startsAt?.substring(0, 5)} - ${state.schedules[i].endsAt?.substring(0, 5)}${state.schedules[i].endDayOffset == 1 ? " (+1)" : ""}"}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontWeight: AppFontWeights.semiBold,
                                        color: AttendanceUi.textPrimary(
                                          context,
                                        ),
                                      ),
                                ),
                                Text(
                                  'من ${state.schedules[i].effectiveFrom}${state.schedules[i].effectiveTo != null ? " إلى ${state.schedules[i].effectiveTo}" : ""}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AttendanceUi.textSecondary(
                                          context,
                                        ),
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
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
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
                            icon: Icon(
                              Icons.edit_outlined,
                              size: AppIcons.medium,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _CollapsibleSectionCard(
          title: 'الإجازات',
          count: state.leaves.length,
          expanded: _leavesExpanded,
          onToggle: () => setState(() => _leavesExpanded = !_leavesExpanded),
          addKey: const ValueKey('attendance-add-leave'),
          addTooltip: 'إضافة إجازة',
          onAdd: selectedMembershipId == null || state.isMutating
              ? null
              : () => unawaited(
                  _openLeaveSheet(
                    context,
                    selectedMembershipId,
                    employeeName: selectedMember?.displayName,
                  ),
                ),
          child: state.leaves.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    'لا توجد إجازات مسجلة',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < state.leaves.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: AppSpacing.sm,
                          color: AttendanceUi.divider(context),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_leaveTypeNames[state.leaves[i].type] ?? state.leaves[i].type}: '
                                  '${state.leaves[i].startsOn} ← ${state.leaves[i].endsOn}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontWeight: AppFontWeights.semiBold,
                                        color: AttendanceUi.textPrimary(
                                          context,
                                        ),
                                      ),
                                ),
                                if (state.leaves[i].reason != null &&
                                    state.leaves[i].reason!.isNotEmpty)
                                  Text(
                                    state.leaves[i].reason!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AttendanceUi.textSecondary(
                                            context,
                                          ),
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            key: ValueKey(
                              'attendance-cancel-leave-${state.leaves[i].id}',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: colors.primary,
                              minimumSize: const Size(44, 44),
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

class _CollapsibleSectionCard extends StatelessWidget {
  const _CollapsibleSectionCard({
    required this.title,
    required this.count,
    required this.expanded,
    required this.onToggle,
    required this.addKey,
    required this.addTooltip,
    required this.onAdd,
    required this.child,
  });

  final String title;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;
  final Key addKey;
  final String addTooltip;
  final VoidCallback? onAdd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AttendanceElevatedCard(
      padding: EdgeInsets.zero,
      radius: AppRadius.input,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.micro,
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: onToggle,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              expanded
                                  ? Icons.keyboard_arrow_down_rounded
                                  : Icons.keyboard_arrow_left_rounded,
                              color: AttendanceUi.textSecondary(context),
                            ),
                            const SizedBox(width: AppSpacing.micro),
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      fontWeight: AppFontWeights.bold,
                                      color: AttendanceUi.textPrimary(context),
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AttendanceUi.fieldFill(context),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                '$count',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: AttendanceUi.textSecondary(
                                        context,
                                      ),
                                      fontWeight: AppFontWeights.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Tooltip(
                  message: addTooltip,
                  child: Material(
                    color: colors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                    child: InkWell(
                      key: addKey,
                      borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                      onTap: onAdd,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.add_rounded,
                          size: AppIcons.medium,
                          color: onAdd == null
                              ? AttendanceUi.textSecondary(context)
                              : colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, color: AttendanceUi.divider(context)),
            Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: child),
          ],
        ],
      ),
    );
  }
}

class _LeaveDateField extends StatelessWidget {
  const _LeaveDateField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.input),
      onTap: enabled ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AttendanceUi.fieldFill(context),
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AttendanceUi.textSecondary(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: AppFontWeights.semiBold,
                color: AttendanceUi.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
