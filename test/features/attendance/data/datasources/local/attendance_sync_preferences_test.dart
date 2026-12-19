import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('uses the hourly default and persists supported intervals', () async {
    final preferences = AttendanceSyncPreferences.platform();

    expect(await preferences.loadSyncInterval(), const Duration(hours: 1));

    await preferences.saveSyncInterval(const Duration(minutes: 30));

    expect(await preferences.loadSyncInterval(), const Duration(minutes: 30));
  });

  test('stores last-success timestamps separately for each owner', () async {
    final preferences = AttendanceSyncPreferences.platform();
    final timestamp = DateTime.utc(2026, 12, 19, 7, 5);

    await preferences.saveLastSuccessAt('owner-a', timestamp);

    expect(await preferences.loadLastSuccessAt('owner-a'), timestamp);
    expect(await preferences.loadLastSuccessAt('owner-b'), isNull);
  });

  test('rejects unsupported persisted intervals', () async {
    SharedPreferences.setMockInitialValues({
      'attendance.sync.interval_minutes': 45,
    });
    final preferences = AttendanceSyncPreferences.platform();

    await expectLater(preferences.loadSyncInterval(), throwsFormatException);
  });
}
