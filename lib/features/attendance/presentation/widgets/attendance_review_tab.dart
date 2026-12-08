import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_record_card.dart';
import 'package:talbytk_api/talbytk_api.dart';

class AttendanceReviewTab extends StatelessWidget {
  const AttendanceReviewTab({super.key, required this.controller});

  final AttendanceManagementController controller;

  Future<void> _openDecisionSheet(
    BuildContext context,
    AttendanceManagedRecordItem item,
    AttendanceReviewRequestDecisionEnum decision,
  ) async {
    final hasCheckOut =
        item.record.checkOutAt != null || item.record.checkOutReportedAt != null;
    var selectedEvent = item.record.checkInApprovalStatus == 'pending' || !hasCheckOut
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

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            'لا توجد سجلات تتطلب مراجعة حالياً.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
        final canReview = item.canReview && !state.isMutating;
        return AttendanceRecordCard(
          item: item,
          employeeName:
              state.findMember(item.record.businessMembershipId)?.displayName ??
              '#${item.record.businessMembershipId.substring(item.record.businessMembershipId.length - 6)}',
          formatInstant: controller.formatInstant,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!item.canReview)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    'بانتظار المزامنة — تتاح أزرار المراجعة بعد اعتماد السجل في الخادم.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  FilledButton.tonalIcon(
                    key: ValueKey('review-approve-${item.record.id}'),
                    onPressed: canReview
                        ? () => unawaited(
                            _openDecisionSheet(
                              context,
                              item,
                              AttendanceReviewRequestDecisionEnum.approve,
                            ),
                          )
                        : null,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('اعتماد'),
                  ),
                  OutlinedButton.icon(
                    key: ValueKey('review-correct-${item.record.id}'),
                    onPressed: canReview
                        ? () => unawaited(
                            _openDecisionSheet(
                              context,
                              item,
                              AttendanceReviewRequestDecisionEnum.correct,
                            ),
                          )
                        : null,
                    icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                    label: const Text('تصحيح'),
                  ),
                  TextButton.icon(
                    key: ValueKey('review-reject-${item.record.id}'),
                    onPressed: canReview
                        ? () => unawaited(
                            _openDecisionSheet(
                              context,
                              item,
                              AttendanceReviewRequestDecisionEnum.reject,
                            ),
                          )
                        : null,
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('رفض'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
