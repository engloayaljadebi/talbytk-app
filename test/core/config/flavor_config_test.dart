import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/config/env.dart';
import 'package:talbytk/core/config/flavors.dart';
import 'package:talbytk/core/network/api_environment.dart';

void main() {
  group('FlavorConfig.resolve', () {
    test('defaults to development in debug mode when APP_ENV is empty', () {
      final flavor = FlavorConfig.resolve(rawEnv: '', isRelease: false);

      expect(flavor.environment, Environment.development);
      expect(flavor.apiUrl, isEmpty);
    });

    test('defaults to production in release mode when APP_ENV is empty', () {
      final flavor = FlavorConfig.resolve(rawEnv: '', isRelease: true);

      expect(flavor.environment, Environment.production);
      expect(flavor.apiUrl, ApiEnvironment.productionBaseUrl);
    });

    test('explicit APP_ENV=production selects production even in debug', () {
      final flavor = FlavorConfig.resolve(
        rawEnv: '  PRODUCTION ',
        isRelease: false,
      );

      expect(flavor.environment, Environment.production);
      expect(flavor.apiUrl, ApiEnvironment.productionBaseUrl);
    });

    test('rejects APP_ENV=development in release without internal test', () {
      expect(
        () => FlavorConfig.resolve(rawEnv: 'development', isRelease: true),
        throwsStateError,
      );
    });

    test('allows APP_ENV=development in release with internal test flag', () {
      final flavor = FlavorConfig.resolve(
        rawEnv: 'development',
        isRelease: true,
        allowInternalTest: true,
      );

      expect(flavor.environment, Environment.development);
    });

    test('defaults to development when internal test flag is enabled', () {
      final flavor = FlavorConfig.resolve(
        rawEnv: '',
        isRelease: true,
        allowInternalTest: true,
      );

      expect(flavor.environment, Environment.development);
    });

    test('rejects APP_ENV=production with internal test flag', () {
      expect(
        () => FlavorConfig.resolve(
          rawEnv: 'production',
          isRelease: true,
          allowInternalTest: true,
        ),
        throwsStateError,
      );
    });

    test('throws StateError for unsupported APP_ENV values', () {
      expect(
        () => FlavorConfig.resolve(rawEnv: 'invalid_env', isRelease: false),
        throwsStateError,
      );
    });
  });
}
