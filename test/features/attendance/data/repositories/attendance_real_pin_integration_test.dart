import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';

import '../../support/attendance_real_pin_scenario.dart';

final class _TestStore implements SecureKeyValueStore {
  final _values = <String, String>{};

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }

  @override
  Future<bool> containsKey({required String key}) async =>
      _values.containsKey(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'real PIN and repository persist offline punches across database reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'talbytk-pin-test-',
      );
      try {
        await runRealPinAttendanceScenario(
          directory: directory,
          store: _TestStore(),
        );
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );
}
