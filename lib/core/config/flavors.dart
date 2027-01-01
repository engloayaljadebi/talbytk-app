import '../network/api_environment.dart';
import 'env.dart';

class FlavorConfig {
  final Environment environment;

  final String appName;

  final String apiUrl;

  const FlavorConfig({
    required this.environment,
    required this.appName,
    required this.apiUrl,
  });

  /// لا يُفترض عنوان محلي تلقائيًا في التطوير؛ يُمرَّر عبر `API_BASE_URL`.
  static const FlavorConfig development = FlavorConfig(
    environment: Environment.development,
    appName: 'Talbytk Dev',
    apiUrl: '',
  );

  /// مصدر عنوان الإنتاج الوحيد هو [ApiEnvironment.productionBaseUrl].
  static const FlavorConfig production = FlavorConfig(
    environment: Environment.production,
    appName: 'Talbytk',
    apiUrl: ApiEnvironment.productionBaseUrl,
  );

  /// يحدد إعداد البيئة بالاعتماد على `APP_ENV` ووضع البناء (`isRelease`)
  /// وراية الاختبار الداخلي (`allowInternalTest`).
  static FlavorConfig resolve({
    String rawEnv = '',
    required bool isRelease,
    bool allowInternalTest = false,
  }) {
    final normalized = rawEnv.trim().toLowerCase();

    if (normalized.isEmpty) {
      if (allowInternalTest) {
        return development;
      }
      return isRelease ? production : development;
    }

    return switch (normalized) {
      'production' || 'prod' =>
        allowInternalTest
            ? throw StateError(
                'لا يمكن الجمع بين APP_ENV=production وINTERNAL_TEST_API=true.',
              )
            : production,
      'development' || 'dev' =>
        isRelease && !allowInternalTest
            ? throw StateError(
                'لا يمكن تشغيل نسخة Release بإعداد APP_ENV=development دون INTERNAL_TEST_API=true.',
              )
            : development,
      _ => throw StateError(
        'APP_ENV غير مدعوم: "$rawEnv". القيم المسموحة: development أو production.',
      ),
    };
  }
}
