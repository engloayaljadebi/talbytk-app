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
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setSheetState) {
            return SingleChildScrollView(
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'إضافة موظف جديد',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'إغلاق',
                        onPressed: busy
                            ? null
                            : () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('attendance-create-employee-name'),
                    controller: displayNameController,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'اسم الموظف',
                      hintText: 'مثال: أحمد محمد',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('attendance-create-employee-username'),
                    controller: usernameController,
                    enabled: !busy,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستخدم',
                      hintText: 'أحرف إنجليزية وأرقام فقط',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('attendance-create-employee-password'),
                    controller: passwordController,
                    enabled: !busy,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور',
                      hintText: '8 أحرف على الأقل',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                  if (allowManagerRole) ...[
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<
                      StoreBusinessEmployeeRequestRoleCodeEnum
                    >(
                      key: const ValueKey('attendance-create-employee-role'),
                      initialValue: roleCode,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'الدور',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: StoreBusinessEmployeeRequestRoleCodeEnum.staff,
                          child: Text('موظف'),
                        ),
                        const DropdownMenuItem(
                          value:
                              StoreBusinessEmployeeRequestRoleCodeEnum.manager,
                          child: Text('مدير'),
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
                  ],
                  if (localError != null) ...[
                    const SizedBox(height: AppSpacing.xs),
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
                            if (!RegExp(
                              r'^[a-z0-9]{3,50}$',
                            ).hasMatch(username)) {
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
                        : const Text('إضافة الموظف'),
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
