/*
|--------------------------------------------------------------------------
| Auth Session Page
|--------------------------------------------------------------------------
|
| محتويات الملف:
| - عرض حالة فحص الجلسة عند تشغيل التطبيق.
| - عرض مؤشر تحميل أثناء restoreSession.
| - عرض خطأ مع زر إعادة المحاولة عند تعذر التحقق من الجلسة.
|
| ملاحظة:
| الانتقال إلى Login أو MainPage يتم من GoRouter وليس من هذه الصفحة.
|
*/

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/branding/talbytk_brand_splash.dart';
import '../providers/auth_providers.dart';
import '../states/auth_state.dart';

final class AuthSessionPage extends ConsumerWidget {
  const AuthSessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(authProvider);
    final state = controller.state;
    final colors = Theme.of(context).colorScheme;
    final hasFailure = state.status == AuthStatus.failure;

    return Scaffold(
      backgroundColor: hasFailure
          ? Theme.of(context).scaffoldBackgroundColor
          : Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: hasFailure
                  ? AppCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 52,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            state.errorMessage ??
                                'تعذر التحقق من جلسة المستخدم.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          AppButton(
                            label: 'إعادة المحاولة',
                            leadingIcon: Icons.refresh,
                            onPressed: state.isBusy
                                ? null
                                : controller.retryRestoreSession,
                            isLoading: state.isBusy,
                            isExpanded: true,
                          ),
                        ],
                      ),
                    )
                  : const TalbytkBrandSplash(
                      statusMessage: 'جارٍ التحقق من الجلسة...',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
