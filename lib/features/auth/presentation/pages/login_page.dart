/*
|--------------------------------------------------------------------------
| Login Page
|--------------------------------------------------------------------------
|
| محتويات الملف:
| - إدخال اسم المستخدم أو وسيلة تسجيل الدخول.
| - إدخال كلمة المرور.
| - تنفيذ تسجيل الدخول عبر AuthController.
| - عرض حالة التحميل ورسالة الخطأ.
|
| ملاحظة:
| لا تقوم الصفحة بالتنقل يدويًا بعد نجاح تسجيل الدخول.
| GoRouter يراقب AuthController وينتقل تلقائيًا إلى MainPage.
|
*/

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';

import '../providers/auth_providers.dart';
import '../states/auth_state.dart';
import '../widgets/auth_surface.dart';

final class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends ConsumerState<LoginPage> {
  static const String _deviceName = 'talbytk-flutter-app';

  final _formKey = GlobalKey<FormState>();

  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    FocusScope.of(context).unfocus();

    await ref
        .read(authProvider)
        .login(
          login: _loginController.text,
          password: _passwordController.text,
          deviceName: _deviceName,
        );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(authProvider);
    final state = controller.state;

    final isLoading = state.status == AuthStatus.authenticating;

    return AuthSurface(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.tab),
                        child: Image.asset(
                          'assets/icon/logo.png',
                          width: 64,
                          height: 64,
                          semanticLabel: 'طلبيتك',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'أهلًا بك في طلبيتك',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: AppFontWeights.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'سجّل الدخول إلى حسابك',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    AppTextField(
                      controller: _loginController,
                      enabled: !isLoading,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      labelText: 'اسم المستخدم أو البريد أو الهاتف',
                      prefixIcon: const Icon(Icons.person_outline),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'أدخل بيانات تسجيل الدخول';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _passwordController,
                      enabled: !isLoading,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) {
                        if (!isLoading) {
                          _submit();
                        }
                      },
                      labelText: 'كلمة المرور',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'إظهار كلمة المرور'
                            : 'إخفاء كلمة المرور',
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        // Spaces may be part of a valid password.
                        if (value == null || value.isEmpty) {
                          return 'أدخل كلمة المرور';
                        }
                        return null;
                      },
                    ),
                    if (state.status == AuthStatus.failure &&
                        state.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      AuthErrorMessage(state.errorMessage!),
                    ],
                    const SizedBox(height: 24),
                    AuthPrimaryButton(
                      label: 'تسجيل الدخول',
                      busy: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: isLoading
                          ? null
                          : () => context.push(RouteNames.register),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('إنشاء حساب جديد'),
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
