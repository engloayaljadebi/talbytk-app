import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';

String describeAttendancePinStatus(AttendancePinLocalStatus status) {
  return switch (status.state) {
    AttendancePinCredentialState.active =>
      'PIN مفعّل محلياً (يعمل دون إنترنت)',
    AttendancePinCredentialState.missing =>
      'PIN غير مفعّل محلياً — يتطلب الإنترنت للتفعيل',
    AttendancePinCredentialState.expired =>
      'انتهت صلاحية التفعيل المحلي — يلزم التحديث',
    AttendancePinCredentialState.locked =>
      'الرقم السري مقفل مؤقتاً بعد محاولات خاطئة',
    AttendancePinCredentialState.versionMismatch =>
      'تغيّر PIN على الخادم — يلزم إعادة التفعيل',
  };
}

/// Shared bottom sheet for provisioning, setting, or revoking an employee's
/// attendance PIN across Kiosk and Management screens.
Future<void> showAttendancePinManagementSheet({
  required BuildContext context,
  required String employeeName,
  required AttendancePinLocalStatus pinStatus,
  required Future<void> Function(String pin) onProvision,
  required Future<void> Function(String pin) onSet,
  required Future<void> Function() onRevoke,
}) async {
  final pinController = TextEditingController();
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
            Future<void> runAction(Future<void> Function() action) async {
              setSheetState(() {
                busy = true;
                localError = null;
              });
              try {
                await action();
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              } catch (_) {
                if (sheetContext.mounted) {
                  setSheetState(() {
                    busy = false;
                    localError =
                        'تعذر تنفيذ العملية. تأكد من الاتصال بالإنترنت وصحة الرقم السري والصلاحية.';
                  });
                }
              }
            }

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
                    'إدارة الرقم السري: $employeeName',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    describeAttendancePinStatus(pinStatus),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: pinController,
                    enabled: !busy,
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'الرقم السري (4 إلى 8 أرقام)',
                      border: OutlineInputBorder(),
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
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () {
                            final pin = pinController.text;
                            if (!RegExp(r'^[0-9]{4,8}$').hasMatch(pin)) {
                              setSheetState(() {
                                localError = 'أدخل 4 إلى 8 أرقام فقط.';
                              });
                              return;
                            }
                            unawaited(runAction(() => onProvision(pin)));
                          },
                    icon: const Icon(Icons.phonelink_lock_outlined),
                    label: const Text('تفعيل PIN على هذا الجهاز (Online)'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () {
                            final pin = pinController.text;
                            if (!RegExp(r'^[0-9]{4,8}$').hasMatch(pin)) {
                              setSheetState(() {
                                localError = 'أدخل 4 إلى 8 أرقام فقط.';
                              });
                              return;
                            }
                            unawaited(runAction(() => onSet(pin)));
                          },
                    icon: const Icon(Icons.password_outlined),
                    label: const Text('تعيين / تغيير PIN في الخادم'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: busy ? null : () => unawaited(runAction(onRevoke)),
                    icon: const Icon(Icons.lock_reset_outlined),
                    label: const Text('إلغاء PIN الحالي'),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
  pinController.dispose();
}
