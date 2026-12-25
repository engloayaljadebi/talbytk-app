import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('uses the daily midnight default and persists supported intervals', () async {
    final preferences = AttendanceSyncPreferences.platform();

    expect(
      await preferences.loadSyncInterval(),
      AttendanceSyncPreferences.dailyMidnightSyncInterval,
    );

    await preferences.saveSyncInterval(const Duration(minutes: 30));

    expect(await preferences.loadSyncInterval(), const Duration(minutes: 30));
  });

  test('computes delay until next local midnight', () {
    final now = DateTime(2026, 12, 24, 23, 30, 0);
    final delay = AttendanceSyncPreferences.durationUntilNextMidnight(now);
    expect(delay, const Duration(minutes: 30, seconds: 2));
  });

  test('checks whether daily midnight backup is due', () {
    final now = DateTime(2026, 12, 24, 14, 0);

    expect(
      AttendanceSyncPreferences.isDailyBackupDue(now: now, lastSuccessAt: null),
      isTrue,
    );
    expect(
      AttendanceSyncPreferences.isDailyBackupDue(
        now: now,
        lastSuccessAt: DateTime(2026, 12, 24, 0, 5),
      ),
      isFalse,
    );
    expect(
      AttendanceSyncPreferences.isDailyBackupDue(
        now: now,
        lastSuccessAt: DateTime(2026, 12, 23, 23, 59),
      ),
      isTrue,
    );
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
