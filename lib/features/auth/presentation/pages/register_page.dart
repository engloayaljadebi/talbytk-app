import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_surface.dart';

/// Simplified mobile registration: name, 9-digit phone number, password & confirmation.
/// Users enter the home screen directly and complete their business profile later.
final class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

final class _RegisterPageState extends ConsumerState<RegisterPage> {
  static const String _deviceName = 'talbytk-flutter-app';

  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmation = true;

  /// Server errors are hidden for a field as soon as that field is edited.
  final Set<String> _editedServerFields = <String>{};

  @override
  void dispose() {
    _displayName.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  String? _serverError(String field, Map<String, String> fieldErrors) {
    if (_editedServerFields.contains(field)) {
      return null;
    }
    return fieldErrors[field];
  }

  void _markServerFieldEdited(String field) {
    if (!_editedServerFields.contains(field)) {
      setState(() => _editedServerFields.add(field));
    }
  }

  Map<String, Object?> _payload() {
    return <String, Object?>{
      'display_name': _displayName.text.trim(),
      'contact_type': 'phone',
      'contact_value': _phone.text.trim(),
      'password': _password.text,
      'password_confirmation': _confirmation.text,
      'device_name': _deviceName,
    };
  }

  Future<void> _submit() async {
    if (ref.read(authProvider).state.isRegistering) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    final success = await ref.read(authProvider).registerFromMobile(_payload());
    if (!mounted || success) {
      return;
    }

    final fieldErrors = ref.read(authProvider).state.registrationFieldErrors;
    if (fieldErrors.isNotEmpty) {
      setState(_editedServerFields.clear);
    }
    // Authentication state drives GoRouter to RouteNames.main on success.
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider).state;
    final busy = state.isRegistering;
    final fieldErrors = state.registrationFieldErrors;
    const visibleFields = <String>{
      'display_name',
      'contact_value',
      'password',
      'password_confirmation',
    };
    final otherServerErrors = fieldErrors.entries
        .where(
          (entry) =>
              !visibleFields.contains(entry.key) &&
              entry.value.trim().isNotEmpty,
        )
        .map((entry) => '${entry.key}: ${entry.value}')
        .toList(growable: false);

    return AuthSurface(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            key: const ValueKey('register-scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.section,
              AppSpacing.lg,
              AppSpacing.section,
              AppSpacing.section,
            ),
            child: Form(
              key: _formKey,
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'ابدأ في ثوانٍ',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'أنشئ حسابك الآن وتصفح التطبيق مباشرة. يمكنك إضافة بيانات نشاطك التجاري لاحقًا.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lgPlus),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
                      child: AppTextField(
                        key: const ValueKey('register-display_name'),
                        controller: _displayName,
                        enabled: !busy,
                        autofillHints: const [AutofillHints.name],
                        onChanged: (_) =>
                            _markServerFieldEdited('display_name'),
                        labelText: 'الاسم الكامل',
                        errorText: _serverError('display_name', fieldErrors),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'هذا الحقل مطلوب';
                          }
                          if (trimmed.length < 2 || trimmed.length > 160) {
                            return 'يجب أن يكون بين 2 و160 حرفًا';
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
                      child: AppTextField(
                        key: const ValueKey('register-contact_value'),
                        controller: _phone,
                        enabled: !busy,
                        keyboardType: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                        onChanged: (_) =>
                            _markServerFieldEdited('contact_value'),
                        labelText: 'رقم الهاتف (9 أرقام)',
                        errorText: _serverError('contact_value', fieldErrors),
                        validator: (value) {
                          final trimmed = (value ?? '').trim();
                          if (!RegExp(r'^[0-9]{9}$').hasMatch(trimmed)) {
                            return 'يجب إدخال 9 أرقام بالضبط';
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
                      child: AppTextField(
                        key: const ValueKey('register-password'),
                        controller: _password,
                        enabled: !busy,
                        obscureText: _hidePassword,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: (_) => _markServerFieldEdited('password'),
                        labelText: 'كلمة المرور',
                        errorText: _serverError('password', fieldErrors),
                        suffixIcon: IconButton(
                          tooltip: _hidePassword
                              ? 'إظهار كلمة المرور'
                              : 'إخفاء كلمة المرور',
                          onPressed: busy
                              ? null
                              : () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (value) {
                          final text = value ?? '';
                          if (text.length < 8) {
                            return 'كلمة المرور لا تقل عن 8 أحرف';
                          }
                          if (utf8.encode(text).length > 72) {
                            return 'كلمة المرور لا تزيد عن 72 بايت';
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: AppTextField(
                        key: const ValueKey('register-password-confirmation'),
                        controller: _confirmation,
                        enabled: !busy,
                        obscureText: _hideConfirmation,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: (_) =>
                            _markServerFieldEdited('password_confirmation'),
                        labelText: 'تأكيد كلمة المرور',
                        errorText: _serverError(
                          'password_confirmation',
                          fieldErrors,
                        ),
                        suffixIcon: IconButton(
                          tooltip: _hideConfirmation
                              ? 'إظهار التأكيد'
                              : 'إخفاء التأكيد',
                          onPressed: busy
                              ? null
                              : () => setState(
                                    () => _hideConfirmation =
                                        !_hideConfirmation,
                                  ),
                          icon: Icon(
                            _hideConfirmation
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (value) => value == _password.text
                            ? null
                            : 'كلمتا المرور غير متطابقتين',
                      ),
                    ),
                    if (state.registrationErrorMessage != null) ...[
                      AuthErrorMessage(
                        otherServerErrors.isEmpty
                            ? state.registrationErrorMessage!
                            : '${state.registrationErrorMessage!}\n${otherServerErrors.join('\n')}',
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AuthPrimaryButton(
                      key: const ValueKey('register-submit'),
                      busy: busy,
                      onPressed: _submit,
                      label: 'إنشاء الحساب',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RouteNames.login);
                              }
                            },
                      child: const Text('لديك حساب؟ تسجيل الدخول'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
