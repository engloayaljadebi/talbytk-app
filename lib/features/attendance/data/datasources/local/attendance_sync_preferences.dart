import 'package:shared_preferences/shared_preferences.dart';

final class AttendanceSyncPreferences {
  const AttendanceSyncPreferences(this._preferences);

  static const dailyMidnightSyncInterval = Duration(hours: 24);
  static const defaultSyncInterval = dailyMidnightSyncInterval;
  static const supportedIntervals = <Duration>[
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(hours: 1),
    dailyMidnightSyncInterval,
  ];

  /// Computes the delay until the next local 12:00 AM (+2s grace) so daily
  /// backups trigger cleanly after midnight without drifting across restarts.
  static Duration durationUntilNextMidnight(DateTime now) {
    final local = now.toLocal();
    final nextMidnight = DateTime(local.year, local.month, local.day + 1, 0, 0, 2);
    final delay = nextMidnight.difference(local);
    return delay.inSeconds >= 1 ? delay : const Duration(seconds: 1);
  }

  /// Returns true when no backup has succeeded yet or when the last success
  /// occurred on an earlier local calendar date (i.e. a 12:00 AM boundary has passed).
  static bool isDailyBackupDue({
    required DateTime now,
    required DateTime? lastSuccessAt,
  }) {
    if (lastSuccessAt == null) return true;
    final todayLocal = now.toLocal();
    final lastLocal = lastSuccessAt.toLocal();
    final todayDate = DateTime(todayLocal.year, todayLocal.month, todayLocal.day);
    final lastDate = DateTime(lastLocal.year, lastLocal.month, lastLocal.day);
    return lastDate.isBefore(todayDate);
  }

  static const _syncIntervalKey = 'attendance.sync.interval_minutes';
  static const _lastSuccessKeyPrefix = 'attendance.sync.last_success.';

  final Future<SharedPreferences> _preferences;

  factory AttendanceSyncPreferences.platform() {
    return AttendanceSyncPreferences(SharedPreferences.getInstance());
  }

  Future<Duration> loadSyncInterval() async {
    final storedMinutes = (await _preferences).getInt(_syncIntervalKey);
    if (storedMinutes == null) return defaultSyncInterval;

    for (final interval in supportedIntervals) {
      if (interval.inMinutes == storedMinutes) return interval;
    }

    throw const FormatException('Invalid attendance sync interval.');
  }

  Future<void> saveSyncInterval(Duration interval) async {
    if (!supportedIntervals.contains(interval)) {
      throw ArgumentError.value(interval, 'interval');
    }
    final saved = await (await _preferences).setInt(
      _syncIntervalKey,
      interval.inMinutes,
    );
    if (!saved) {
      throw const AttendanceSyncPreferenceWriteException();
    }
  }

  Future<DateTime?> loadLastSuccessAt(String ownerUserId) async {
    final value = (await _preferences).getString(_lastSuccessKey(ownerUserId));
    if (value == null) return null;

    final timestamp = DateTime.tryParse(value);
    if (timestamp == null) {
      throw const FormatException('Invalid attendance sync timestamp.');
    }
    return timestamp.toUtc();
  }

  Future<void> saveLastSuccessAt(String ownerUserId, DateTime timestamp) async {
    final saved = await (await _preferences).setString(
      _lastSuccessKey(ownerUserId),
      timestamp.toUtc().toIso8601String(),
    );
    if (!saved) {
      throw const AttendanceSyncPreferenceWriteException();
    }
  }

  String _lastSuccessKey(String ownerUserId) {
    if (ownerUserId.trim().isEmpty) {
      throw ArgumentError.value(ownerUserId, 'ownerUserId');
    }
    return '$_lastSuccessKeyPrefix${ownerUserId.trim()}';
  }
}

final class AttendanceSyncPreferenceWriteException implements Exception {
  const AttendanceSyncPreferenceWriteException();
}
