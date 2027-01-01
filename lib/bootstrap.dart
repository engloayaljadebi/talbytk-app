// محتوى الملف:
// - تهيئة Flutter قبل استخدام الخدمات.
// - تحديد بيئة تشغيل التطبيق.
// - تسجيل الاعتمادات والخدمات.
// - تغليف التطبيق بـ Riverpod.
// - تشغيل TalbytkApp.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/app_initializer.dart';
import 'core/config/flavors.dart';
import 'core/network/api_environment.dart';

/// يجهز الخدمات والإعدادات المطلوبة ثم يشغّل التطبيق.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // معالجة أخطاء الواجهة والأخطاء غير الملتقطة دون تسريب بيانات حساسة أو تعطيل التطبيق.
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('Unhandled Flutter error: ${details.exception.runtimeType}');
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint('Unhandled async error: ${error.runtimeType}\n$stackTrace');
    } else {
      debugPrint('Unhandled async error: ${error.runtimeType}');
    }
    return true;
  };

  if (!kDebugMode) {
    ErrorWidget.builder = (FlutterErrorDetails _) => const Material(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'حدث خطأ غير متوقع في عرض هذه الصفحة. أعد المحاولة.',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  // نحدد البيئة أولًا عبر APP_ENV ووضع البناء (Debug/Release) وINTERNAL_TEST_API.
  const String configuredAppEnv = String.fromEnvironment('APP_ENV');
  AppConfig.initialize(
    FlavorConfig.resolve(
      rawEnv: configuredAppEnv,
      isRelease: kReleaseMode,
      allowInternalTest: ApiEnvironment.isInternalTest,
    ),
  );

  // تسجيل الخدمات والاعتمادات العامة للتطبيق.
  await AppInitializer.initialize();

  runApp(const ProviderScope(child: TalbytkApp()));
}
