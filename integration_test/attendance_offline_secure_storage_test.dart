import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';

import '../test/features/attendance/support/attendance_real_pin_scenario.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android secure storage and disk attendance with real PIN', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final parent = await getTemporaryDirectory();
      final directory = await parent.createTemp('talbytk-attendance-test-');
      try {
        await runRealPinAttendanceScenario(
          directory: directory,
          store: FlutterSecureKeyValueStore(),
        );
      } finally {
        await directory.delete(recursive: true);
      }
    });
  });
}
