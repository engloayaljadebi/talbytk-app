import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

abstract final class FlexibleAttendanceTimeHelper {
  static bool _tzReady = false;

  static void ensureTimeZones() {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
  }

  /// Resolves [pickedTime] in [timezone] relative to [nowUtc].
  /// If [pickedTime] is not strictly after [nowUtc] in local wall time
  /// (e.g. crossing midnight from 11:30 PM to 02:00 AM), it rolls to the next day.
  static DateTime computeExpectedCheckOutUtc({
    required TimeOfDay pickedTime,
    required String timezone,
    required DateTime nowUtc,
  }) {
    ensureTimeZones();
    final location = tz.getLocation(timezone);
    final nowLocal = tz.TZDateTime.from(nowUtc.toUtc(), location);
    var candidate = tz.TZDateTime(
      location,
      nowLocal.year,
      nowLocal.month,
      nowLocal.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    if (!candidate.isAfter(nowLocal)) {
      candidate = tz.TZDateTime(
        location,
        nowLocal.year,
        nowLocal.month,
        nowLocal.day + 1,
        pickedTime.hour,
        pickedTime.minute,
      );
    }
    return candidate.toUtc();
  }

  static String formatWallTime(DateTime utcTime, String timezone) {
    ensureTimeZones();
    final location = tz.getLocation(timezone);
    final local = tz.TZDateTime.from(utcTime.toUtc(), location);
    final hour12 = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'م' : 'ص';
    return '$hour12:$minute $period';
  }

  static String formatRemaining(Duration diff) {
    final abs = diff.abs();
    final hours = abs.inHours;
    final minutes = abs.inMinutes.remainder(60);
    final parts = <String>[];
    if (hours > 0) parts.add('$hours س');
    if (minutes > 0 || hours == 0) parts.add('$minutes د');
    final span = parts.join(' و ');
    return diff.isNegative
        ? 'تجاوز الموعد المتوقع بـ $span'
        : 'متبقي $span';
  }
}

/// Active flexible period card showing expected check-out time and quick actions.
final class FlexiblePeriodCard extends StatefulWidget {
  const FlexiblePeriodCard({
    super.key,
    required this.expectedCheckOutAt,
    required this.timezone,
    required this.busy,
    required this.onExtend,
    required this.onSkip,
    required this.onCheckOutNow,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DateTime expectedCheckOutAt;
  final String timezone;
  final bool busy;
  final Future<void> Function(DateTime newExpectedCheckOutAt) onExtend;
  final Future<void> Function() onSkip;
  final VoidCallback onCheckOutNow;
  final DateTime Function() _clock;

  @override
  State<FlexiblePeriodCard> createState() => _FlexiblePeriodCardState();
}

class _FlexiblePeriodCardState extends State<FlexiblePeriodCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _showExtendSheet() async {
    final nowUtc = widget._clock().toUtc();
    final baseUtc = widget.expectedCheckOutAt.isAfter(nowUtc)
        ? widget.expectedCheckOutAt
        : nowUtc;

    final selected = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'تمديد وقت الانصراف المتوقع',
                    style: TextStyle(
                      fontSize: AppFontSizes.bodyMedium,
                      fontWeight: AppFontWeights.bold,
                      color: AttendanceUi.textPrimary(sheetContext),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('+30 دقيقة'),
                        onPressed: () => Navigator.of(sheetContext)
                            .pop(baseUtc.add(const Duration(minutes: 30))),
                      ),
                      ActionChip(
                        label: const Text('+1 ساعة'),
                        onPressed: () => Navigator.of(sheetContext)
                            .pop(baseUtc.add(const Duration(hours: 1))),
                      ),
                      ActionChip(
                        label: const Text('+2 ساعة'),
                        onPressed: () => Navigator.of(sheetContext)
                            .pop(baseUtc.add(const Duration(hours: 2))),
                      ),
                      ActionChip(
                        label: const Text('اختيار وقت مخصص'),
                        onPressed: () async {
                          FlexibleAttendanceTimeHelper.ensureTimeZones();
                          final loc = tz.getLocation(widget.timezone);
                          final localNow = tz.TZDateTime.from(baseUtc, loc);
                          final picked = await showTimePicker(
                            context: sheetContext,
                            initialTime: TimeOfDay(
                              hour: localNow.hour,
                              minute: localNow.minute,
                            ),
                          );
                          if (picked != null && sheetContext.mounted) {
                            Navigator.of(sheetContext).pop(
                              FlexibleAttendanceTimeHelper
                                  .computeExpectedCheckOutUtc(
                                    pickedTime: picked,
                                    timezone: widget.timezone,
                                    nowUtc: nowUtc,
                                  ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      await widget.onExtend(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nowUtc = widget._clock().toUtc();
    final diff = widget.expectedCheckOutAt.toUtc().difference(nowUtc);
    final isOverdue = diff.isNegative;
    final expectedLabel = FlexibleAttendanceTimeHelper.formatWallTime(
      widget.expectedCheckOutAt,
      widget.timezone,
    );
    final remainingLabel = FlexibleAttendanceTimeHelper.formatRemaining(diff);

    return Container(
      key: const ValueKey('flexible-active-card'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOverdue
            ? AttendanceUi.accentRedSoft
            : AttendanceUi.fieldFill(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOverdue
              ? AttendanceUi.accentRed.withValues(alpha: 0.35)
              : AttendanceUi.divider(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                isOverdue ? Icons.notifications_active_outlined : Icons.timer_outlined,
                size: 18,
                color: AttendanceUi.accentRed,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الانصراف المتوقع: $expectedLabel',
                  style: TextStyle(
                    fontSize: AppFontSizes.smallPlus,
                    fontWeight: AppFontWeights.bold,
                    color: AttendanceUi.textPrimary(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            remainingLabel,
            style: TextStyle(
              fontSize: AppFontSizes.small,
              fontWeight: AppFontWeights.semiBold,
              color: isOverdue
                  ? AttendanceUi.accentRed
                  : AttendanceUi.textSecondary(context),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('flexible-extend-button'),
                onPressed: widget.busy ? null : _showExtendSheet,
                icon: const Icon(Icons.update_rounded, size: 16),
                label: const Text('تمديد'),
              ),
              TextButton.icon(
                key: const ValueKey('flexible-skip-button'),
                onPressed: widget.busy ? null : widget.onSkip,
                icon: const Icon(Icons.notifications_off_outlined, size: 16),
                label: const Text('تخطي'),
              ),
              FilledButton.icon(
                key: const ValueKey('flexible-checkout-now-button'),
                onPressed: widget.busy ? null : widget.onCheckOutNow,
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text('انصراف الآن'),
                style: FilledButton.styleFrom(
                  backgroundColor: AttendanceUi.accentRed,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
