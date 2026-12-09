import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// Simple modal sheet to create a new business employee account and link it
/// directly to the active business without duplicating tables or records.
Future<void> showAttendanceCreateEmployeeSheet({
  required BuildContext context,
  required AttendanceManagementController controller,
  required bool allowManagerRole,
}) async {
  final displayNameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  var roleCode = StoreBusinessEmployeeRequestRoleCodeEnum.staff;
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
            return SingleChildScrollView(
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
                    'إضافة موظف جديد',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const ValueKey('attendance-create-employee-name'),
                    controller: displayNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الظاهر',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    key: const ValueKey('attendance-create-employee-username'),
                    controller: usernameController,
                    enabled: !busy,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستخدم (أحرف إنجليزية وأرقام فقط)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    key: const ValueKey('attendance-create-employee-password'),
                    controller: passwordController,
                    enabled: !busy,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور (8 أحرف على الأقل)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<StoreBusinessEmployeeRequestRoleCodeEnum>(
                    key: const ValueKey('attendance-create-employee-role'),
                    initialValue: roleCode,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'الدور',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: StoreBusinessEmployeeRequestRoleCodeEnum.staff,
                        child: Text('موظف (Staff)'),
                      ),
                      if (allowManagerRole)
                        const DropdownMenuItem(
                          value: StoreBusinessEmployeeRequestRoleCodeEnum.manager,
                          child: Text('مدير (Manager)'),
                        ),
                    ],
                    onChanged: busy
                        ? null
                        : (val) {
                            if (val != null) {
                              setSheetState(() => roleCode = val);
                            }
                          },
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
                    key: const ValueKey('attendance-create-employee-submit'),
                    onPressed: busy
                        ? null
                        : () {
                            final name = displayNameController.text.trim();
                            final username = usernameController.text
                                .trim()
                                .toLowerCase();
                            final password = passwordController.text;
                            if (name.length < 2) {
                              setSheetState(() {
                                localError = 'أدخل اسماً لا يقل عن حرفين.';
                              });
                              return;
                            }
                            if (!RegExp(r'^[a-z0-9]{3,50}$').hasMatch(username)) {
                              setSheetState(() {
                                localError =
                                    'اسم المستخدم يجب أن يحتوي 3 إلى 50 حرفاً إنجليزياً أو رقماً فقط.';
                              });
                              return;
                            }
                            if (password.length < 8) {
                              setSheetState(() {
                                localError =
                                    'كلمة المرور يجب ألا تقل عن 8 أحرف.';
                              });
                              return;
                            }

                            setSheetState(() {
                              busy = true;
                              localError = null;
                            });
                            unawaited(() async {
                              try {
                                await controller.createEmployee(
                                  displayName: name,
                                  username: username,
                                  password: password,
                                  roleCode: roleCode,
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
                                        'تعذر إضافة الموظف.';
                                  });
                                }
                              }
                            }());
                          },
                    child: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('حفظ وإضافة الموظف'),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );

  displayNameController.dispose();
  usernameController.dispose();
  passwordController.dispose();
}
