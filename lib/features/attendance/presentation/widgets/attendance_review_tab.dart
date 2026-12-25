import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';
import 'package:talbytk_api/talbytk_api.dart';

class AttendanceReviewTab extends StatelessWidget {
  const AttendanceReviewTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  String _compactTime(DateTime? utcInstant) {
    if (utcInstant == null) return '—';
    final formatted = controller.formatInstant(utcInstant);
    final match = RegExp(r'\d{2}:\d{2}').firstMatch(formatted);
    return match?.group(0) ?? formatted;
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

  Future<void> _openDecisionSheet(
    BuildContext context,
    AttendanceManagedRecordItem item,
    AttendanceReviewRequestDecisionEnum decision,
  ) async {
    final hasCheckOut =
        item.record.checkOutAt != null || item.record.checkOutReportedAt != null;
    var selectedEvent =
        item.record.checkInApprovalStatus == 'pending' || !hasCheckOut
        ? AttendanceReviewRequestEventEnum.checkIn
        : AttendanceReviewRequestEventEnum.checkOut;

    final reasonController = TextEditingController();
    final initialHm = controller.extractLocalHourMinute(
      selectedEvent == AttendanceReviewRequestEventEnum.checkIn
          ? (item.record.checkInAt ?? item.record.checkInReportedAt)
          : (item.record.checkOutAt ?? item.record.checkOutReportedAt),
    );
    var selectedTime = TimeOfDay(
      hour: initialHm?.hour ?? 8,
      minute: initialHm?.minute ?? 0,
    );
    String? localError;
    bool busy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              final decisionTitle = switch (decision) {
                AttendanceReviewRequestDecisionEnum.approve => 'اعتماد السجل',
                AttendanceReviewRequestDecisionEnum.reject => 'رفض السجل',
                AttendanceReviewRequestDecisionEnum.correct =>
                  'تصحيح الوقت الرسمي',
                _ => 'مراجعة',
              };
              final requiresReason =
                  decision == AttendanceReviewRequestDecisionEnum.reject ||
                  decision == AttendanceReviewRequestDecisionEnum.correct;

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$decisionTitle (${item.record.workDate})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<AttendanceReviewRequestEventEnum>(
                      initialValue: selectedEvent,
                      decoration: const InputDecoration(
                        labelText: 'الحدث المطلوب مراجعته',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: AttendanceReviewRequestEventEnum.checkIn,
                          child: Text('تسجيل الحضور'),
                        ),
                        if (hasCheckOut)
                          const DropdownMenuItem(
                            value: AttendanceReviewRequestEventEnum.checkOut,
                            child: Text('تسجيل الانصراف'),
                          ),
                      ],
                      onChanged: busy
                          ? null
                          : (value) {
                              if (value == null) return;
                              final hm = controller.extractLocalHourMinute(
                                value == AttendanceReviewRequestEventEnum.checkIn
                                    ? (item.record.checkInAt ??
                                          item.record.checkInReportedAt)
                                    : (item.record.checkOutAt ??
                                          item.record.checkOutReportedAt),
                              );
                              setSheetState(() {
                                selectedEvent = value;
                                if (hm != null) {
                                  selectedTime = TimeOfDay(
                                    hour: hm.hour,
                                    minute: hm.minute,
                                  );
                                }
                              });
                            },
                    ),
                    if (decision ==
                        AttendanceReviewRequestDecisionEnum.correct) ...[
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: selectedTime,
                                );
                                if (picked != null && sheetContext.mounted) {
                                  setSheetState(() => selectedTime = picked);
                                }
                              },
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text(
                          'الوقت بتوقيت النشاط (${controller.state.timezone ?? "UTC"}): '
                          '${selectedTime.hour.toString().padLeft(2, '0')}:'
                          '${selectedTime.minute.toString().padLeft(2, '0')}',
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: reasonController,
                      enabled: !busy,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: requiresReason
                            ? 'السبب (مطلوب)'
                            : 'ملاحظة (اختياري)',
                        border: const OutlineInputBorder(),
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
                              final reason = reasonController.text.trim();
                              if (requiresReason && reason.isEmpty) {
                                setSheetState(() {
                                  localError = 'يرجى كتابة السبب أولاً.';
                                });
                                return;
                              }
                              setSheetState(() {
                                busy = true;
                                localError = null;
                              });
                              try {
                                await controller.reviewRecord(
                                  item: item,
                                  event: selectedEvent,
                                  decision: decision,
                                  reason: reason.isEmpty ? null : reason,
                                  localHour:
                                      decision ==
                                          AttendanceReviewRequestDecisionEnum
                                              .correct
                                      ? selectedTime.hour
                                      : null,
                                  localMinute:
                                      decision ==
                                          AttendanceReviewRequestDecisionEnum
                                              .correct
                                      ? selectedTime.minute
                                      : null,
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
                                        'تعذر إتمام المراجعة.';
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
                          : const Text('تأكيد القرار'),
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
    final items = state.reviewQueueRecords;
    final colors = Theme.of(context).colorScheme;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            'لا توجد سجلات تتطلب مراجعة حالياً.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final record = item.record;
        final canReview = item.canReview && !state.isMutating;
        final employeeName =
            state.findMember(record.businessMembershipId)?.displayName ??
            '#${record.businessMembershipId.substring(record.businessMembershipId.length - 6)}';
        final hasCheckOut =
            record.checkOutAt != null || record.checkOutReportedAt != null;
        final inTime = _compactTime(
          record.checkInAt ?? record.checkInReportedAt,
        );
        final outTime = _compactTime(
          record.checkOutAt ?? record.checkOutReportedAt,
        );
        final (syncLabel, syncColor) = switch (item.syncState) {
          AttendanceRecordSyncState.synced => (
            'متزامن',
            AppColors.successStrong,
          ),
          AttendanceRecordSyncState.pendingSync => (
            'بانتظار المزامنة',
            AppColors.warningStrong,
          ),
          AttendanceRecordSyncState.failedSync => (
            'تعذرت المزامنة',
            colors.error,
          ),
        };

        return AttendanceElevatedCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.sm),
          radius: AppRadius.input,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: AppFontWeights.bold,
                        color: AttendanceUi.textPrimary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    record.workDate,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.micro,
                children: [
                  _ReviewChipBadge(label: syncLabel, color: syncColor),
                  _ReviewChipBadge(
                    label: 'دخول: ${_approvalText(record.checkInApprovalStatus)}',
                    color: _approvalColor(
                      record.checkInApprovalStatus,
                      colors,
                    ),
                  ),
                  if (hasCheckOut)
                    _ReviewChipBadge(
                      label:
                          'خروج: ${_approvalText(record.checkOutApprovalStatus)}',
                      color: _approvalColor(
                        record.checkOutApprovalStatus,
                        colors,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$inTime → $outTime',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: AppFontWeights.bold,
                        color: AttendanceUi.textPrimary(context),
                      ),
                    ),
                  ),
                  Tooltip(
                    message: 'اعتماد السجل',
                    child: FilledButton.tonal(
                      key: ValueKey('review-approve-${record.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        maximumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        backgroundColor: AppColors.successStrong.withValues(
                          alpha: 0.14,
                        ),
                        foregroundColor: AppColors.successStrong,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadius.iconBadge,
                          ),
                        ),
                      ),
                      onPressed: canReview
                          ? () => unawaited(
                              _openDecisionSheet(
                                context,
                                item,
                                AttendanceReviewRequestDecisionEnum.approve,
                              ),
                            )
                          : null,
                      child: const Icon(
                        Icons.check_rounded,
                        size: AppIcons.medium,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Tooltip(
                    message: 'تصحيح الوقت الرسمي',
                    child: OutlinedButton(
                      key: ValueKey('review-correct-${record.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        maximumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        side: BorderSide.none,
                        backgroundColor: AttendanceUi.fieldFill(context),
                        foregroundColor: AttendanceUi.textPrimary(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadius.iconBadge,
                          ),
                        ),
                      ),
                      onPressed: canReview
                          ? () => unawaited(
                              _openDecisionSheet(
                                context,
                                item,
                                AttendanceReviewRequestDecisionEnum.correct,
                              ),
                            )
                          : null,
                      child: const Icon(
                        Icons.edit_outlined,
                        size: AppIcons.medium,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Tooltip(
                    message: 'رفض السجل',
                    child: TextButton(
                      key: ValueKey('review-reject-${record.id}'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        maximumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        backgroundColor: colors.error.withValues(alpha: 0.12),
                        foregroundColor: colors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadius.iconBadge,
                          ),
                        ),
                      ),
                      onPressed: canReview
                          ? () => unawaited(
                              _openDecisionSheet(
                                context,
                                item,
                                AttendanceReviewRequestDecisionEnum.reject,
                              ),
                            )
                          : null,
                      child: const Icon(
                        Icons.close_rounded,
                        size: AppIcons.medium,
                      ),
                    ),
                  ),
                ],
              ),
              if (!item.canReview) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'بانتظار المزامنة — تتاح أزرار المراجعة بعد اعتماد السجل في الخادم.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ReviewChipBadge extends StatelessWidget {
  const _ReviewChipBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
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
