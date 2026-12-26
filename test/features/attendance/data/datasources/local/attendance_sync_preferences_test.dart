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

  test('auto check-out defaults off with 1 hour grace and scopes per owner+business', () async {
    final preferences = AttendanceSyncPreferences.platform();

    final defaults = await preferences.loadAutoCheckOutSettings('owner-a', 'biz-1');
    expect(defaults.enabled, isFalse);
    expect(defaults.enabledAt, isNull);
    expect(defaults.gracePeriod, const Duration(hours: 1));

    final enabledAt = DateTime.utc(2026, 12, 20, 8, 0, 0);
    final enabled = await preferences.setAutoCheckOutEnabled(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      enabled: true,
      now: enabledAt,
    );
    expect(enabled.enabled, isTrue);
    expect(enabled.enabledAt, enabledAt);
    expect(enabled.gracePeriod, const Duration(hours: 1));

    // Changing grace period must NOT change enabledAt.
    final updatedGrace = await preferences.saveAutoCheckOutGracePeriod(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      gracePeriod: const Duration(minutes: 15),
    );
    expect(updatedGrace.enabled, isTrue);
    expect(updatedGrace.enabledAt, enabledAt);
    expect(updatedGrace.gracePeriod, const Duration(minutes: 15));

    // Other business/owner remains isolated and off.
    final otherBiz = await preferences.loadAutoCheckOutSettings('owner-a', 'biz-2');
    expect(otherBiz.enabled, isFalse);
    expect(otherBiz.enabledAt, isNull);
    expect(otherBiz.gracePeriod, const Duration(hours: 1));
  });

  test('disabling auto check-out clears enabledAt while keeping grace period', () async {
    final preferences = AttendanceSyncPreferences.platform();
    await preferences.saveAutoCheckOutGracePeriod(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      gracePeriod: const Duration(hours: 2),
    );
    await preferences.setAutoCheckOutEnabled(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      enabled: true,
      now: DateTime.utc(2026, 12, 20, 9),
    );
    final disabled = await preferences.setAutoCheckOutEnabled(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      enabled: false,
      now: DateTime.utc(2026, 12, 20, 10),
    );
    expect(disabled.enabled, isFalse);
    expect(disabled.enabledAt, isNull);
    expect(disabled.gracePeriod, const Duration(hours: 2));
  });

  test('persists excluded membership IDs without altering enabledAt', () async {
    final preferences = AttendanceSyncPreferences.platform();
    final enabledAt = DateTime.utc(2026, 12, 20, 8, 0, 0);

    await preferences.setAutoCheckOutEnabled(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      enabled: true,
      now: enabledAt,
    );

    final updated = await preferences.saveAutoCheckOutExcludedMembershipIds(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      excludedMembershipIds: ['emp-b', 'emp-a', 'emp-a', ' '],
    );
    expect(updated.enabledAt, enabledAt);
    expect(updated.excludedMembershipIds, {'emp-a', 'emp-b'});
    expect(updated.isExcluded('emp-a'), isTrue);
    expect(updated.isExcluded('emp-c'), isFalse);

    // Other business remains unaffected.
    final otherBiz = await preferences.loadAutoCheckOutSettings('owner-a', 'biz-2');
    expect(otherBiz.excludedMembershipIds, isEmpty);

    // Disabling keeps excluded list intact.
    final disabled = await preferences.setAutoCheckOutEnabled(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      enabled: false,
      now: DateTime.utc(2026, 12, 20, 12),
    );
    expect(disabled.excludedMembershipIds, {'emp-a', 'emp-b'});
  });

  test(
    'persists FlexiblePeriodMetadata isolated by owner, business, and record',
    () async {
      final preferences = AttendanceSyncPreferences.platform();
      final expected = DateTime.utc(2026, 12, 26, 17, 0, 0);

      await preferences.saveFlexiblePeriodMetadata(
        ownerUserId: 'owner-a',
        businessId: 'biz-1',
        attendanceRecordId: 'rec-1',
        metadata: FlexiblePeriodMetadata(expectedCheckOutAt: expected),
      );

      final loaded = await preferences.loadFlexiblePeriodMetadata(
        ownerUserId: 'owner-a',
        businessId: 'biz-1',
        attendanceRecordId: 'rec-1',
      );
      expect(loaded, isNotNull);
      expect(loaded!.expectedCheckOutAt, expected);
      expect(loaded.reminderSkipped, isFalse);

      // Different owner, business, or record remains isolated.
      expect(
        await preferences.loadFlexiblePeriodMetadata(
          ownerUserId: 'owner-b',
          businessId: 'biz-1',
          attendanceRecordId: 'rec-1',
        ),
        isNull,
      );
      expect(
        await preferences.loadFlexiblePeriodMetadata(
          ownerUserId: 'owner-a',
          businessId: 'biz-1',
          attendanceRecordId: 'rec-2',
        ),
        isNull,
      );

      // Extend & skip update cleanly, and remove clears it.
      final extended = expected.add(const Duration(hours: 2));
      await preferences.saveFlexiblePeriodMetadata(
        ownerUserId: 'owner-a',
        businessId: 'biz-1',
        attendanceRecordId: 'rec-1',
        metadata: loaded.copyWith(
          expectedCheckOutAt: extended,
          reminderSkipped: true,
        ),
      );
      final updated = await preferences.loadFlexiblePeriodMetadata(
        ownerUserId: 'owner-a',
        businessId: 'biz-1',
        attendanceRecordId: 'rec-1',
      );
      expect(updated!.expectedCheckOutAt, extended);
      expect(updated.reminderSkipped, isTrue);

      await preferences.removeFlexiblePeriodMetadata(
        ownerUserId: 'owner-a',
        businessId: 'biz-1',
        attendanceRecordId: 'rec-1',
      );
      expect(
        await preferences.loadFlexiblePeriodMetadata(
          ownerUserId: 'owner-a',
          businessId: 'biz-1',
          attendanceRecordId: 'rec-1',
        ),
        isNull,
      );
    },
  );

  test('corrupted FlexiblePeriodMetadata JSON returns null safely', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'attendance.flexible.period.owner-a.biz-1.rec-bad': '{invalid-json',
    });
    final preferences = AttendanceSyncPreferences.platform();

    final loaded = await preferences.loadFlexiblePeriodMetadata(
      ownerUserId: 'owner-a',
      businessId: 'biz-1',
      attendanceRecordId: 'rec-bad',
    );
    expect(loaded, isNull);
  });
}
