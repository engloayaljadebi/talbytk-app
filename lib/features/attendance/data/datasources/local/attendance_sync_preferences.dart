import 'package:shared_preferences/shared_preferences.dart';

final class AttendanceSyncPreferences {
  const AttendanceSyncPreferences(this._preferences);

  static const defaultSyncInterval = Duration(hours: 1);
  static const supportedIntervals = <Duration>[
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(hours: 1),
  ];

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
