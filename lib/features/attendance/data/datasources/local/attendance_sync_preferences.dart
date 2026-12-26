import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local-only helper metadata for a flexible attendance period.
/// Never used to close or alter official attendance check-in/check-out records.
final class FlexiblePeriodMetadata {
  const FlexiblePeriodMetadata({
    this.expectedCheckOutAt,
    this.reminderSkipped = false,
  });

  final DateTime? expectedCheckOutAt;
  final bool reminderSkipped;

  FlexiblePeriodMetadata copyWith({
    DateTime? expectedCheckOutAt,
    bool clearExpectedCheckOutAt = false,
    bool? reminderSkipped,
  }) {
    return FlexiblePeriodMetadata(
      expectedCheckOutAt: clearExpectedCheckOutAt
          ? null
          : (expectedCheckOutAt ?? this.expectedCheckOutAt),
      reminderSkipped: reminderSkipped ?? this.reminderSkipped,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'v': 1,
      'expected_check_out_at': expectedCheckOutAt?.toUtc().toIso8601String(),
      'reminder_skipped': reminderSkipped,
    };
  }

  static FlexiblePeriodMetadata? tryFromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final rawExpected = decoded['expected_check_out_at'];
      DateTime? expected;
      if (rawExpected != null) {
        if (rawExpected is! String) return null;
        expected = DateTime.tryParse(rawExpected)?.toUtc();
        if (expected == null) return null;
      }
      final rawSkipped = decoded['reminder_skipped'];
      final skipped = rawSkipped is bool ? rawSkipped : false;
      return FlexiblePeriodMetadata(
        expectedCheckOutAt: expected,
        reminderSkipped: skipped,
      );
    } catch (_) {
      return null;
    }
  }
}

final class AttendanceAutoCheckOutSettings {
  const AttendanceAutoCheckOutSettings({
    this.enabled = false,
    this.enabledAt,
    this.gracePeriod = AttendanceSyncPreferences.defaultAutoCheckOutGracePeriod,
    this.excludedMembershipIds = const <String>{},
  });

  final bool enabled;
  final DateTime? enabledAt;
  final Duration gracePeriod;
  final Set<String> excludedMembershipIds;

  bool isExcluded(String membershipId) =>
      excludedMembershipIds.contains(membershipId);

  AttendanceAutoCheckOutSettings copyWith({
    bool? enabled,
    DateTime? enabledAt,
    bool clearEnabledAt = false,
    Duration? gracePeriod,
    Set<String>? excludedMembershipIds,
  }) {
    return AttendanceAutoCheckOutSettings(
      enabled: enabled ?? this.enabled,
      enabledAt: clearEnabledAt ? null : (enabledAt ?? this.enabledAt),
      gracePeriod: gracePeriod ?? this.gracePeriod,
      excludedMembershipIds: excludedMembershipIds != null
          ? Set<String>.unmodifiable(excludedMembershipIds)
          : this.excludedMembershipIds,
    );
  }
}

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

  static const defaultAutoCheckOutGracePeriod = Duration(hours: 1);
  static const supportedAutoCheckOutGracePeriods = <Duration>[
    Duration(minutes: 15),
    Duration(minutes: 30),
    defaultAutoCheckOutGracePeriod,
    Duration(hours: 2),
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
  static const _autoCheckOutEnabledKeyPrefix = 'attendance.auto_checkout.enabled.';
  static const _autoCheckOutEnabledAtKeyPrefix = 'attendance.auto_checkout.enabled_at.';
  static const _autoCheckOutGraceMinutesKeyPrefix = 'attendance.auto_checkout.grace_minutes.';
  static const _autoCheckOutExcludedKeyPrefix = 'attendance.auto_checkout.excluded.';
  static const _flexiblePeriodKeyPrefix = 'attendance.flexible.period.';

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

  Future<AttendanceAutoCheckOutSettings> loadAutoCheckOutSettings(
    String ownerUserId,
    String businessId,
  ) async {
    final prefs = await _preferences;
    final scope = _autoCheckOutScope(ownerUserId, businessId);
    final enabled = prefs.getBool('$_autoCheckOutEnabledKeyPrefix$scope') ?? false;
    final rawEnabledAt = prefs.getString('$_autoCheckOutEnabledAtKeyPrefix$scope');
    DateTime? enabledAt;
    if (rawEnabledAt != null) {
      final parsed = DateTime.tryParse(rawEnabledAt);
      if (parsed == null) {
        throw const FormatException('Invalid auto check-out enabledAt timestamp.');
      }
      enabledAt = parsed.toUtc();
    }

    final storedGraceMinutes = prefs.getInt('$_autoCheckOutGraceMinutesKeyPrefix$scope');
    var gracePeriod = defaultAutoCheckOutGracePeriod;
    if (storedGraceMinutes != null) {
      Duration? matched;
      for (final option in supportedAutoCheckOutGracePeriods) {
        if (option.inMinutes == storedGraceMinutes) {
          matched = option;
          break;
        }
      }
      if (matched == null) {
        throw const FormatException('Invalid auto check-out grace period.');
      }
      gracePeriod = matched;
    }

    final storedExcluded =
        prefs.getStringList('$_autoCheckOutExcludedKeyPrefix$scope') ??
        const <String>[];
    final excludedIds = Set<String>.unmodifiable(
      storedExcluded.map((id) => id.trim()).where((id) => id.isNotEmpty),
    );

    return AttendanceAutoCheckOutSettings(
      enabled: enabled,
      enabledAt: enabledAt,
      gracePeriod: gracePeriod,
      excludedMembershipIds: excludedIds,
    );
  }

  Future<AttendanceAutoCheckOutSettings> setAutoCheckOutEnabled({
    required String ownerUserId,
    required String businessId,
    required bool enabled,
    required DateTime now,
  }) async {
    final prefs = await _preferences;
    final scope = _autoCheckOutScope(ownerUserId, businessId);
    final current = await loadAutoCheckOutSettings(ownerUserId, businessId);

    final nextEnabledAt = enabled
        ? (current.enabled && current.enabledAt != null
              ? current.enabledAt!
              : now.toUtc())
        : null;

    final savedEnabled = await prefs.setBool(
      '$_autoCheckOutEnabledKeyPrefix$scope',
      enabled,
    );
    if (!savedEnabled) {
      throw const AttendanceSyncPreferenceWriteException();
    }

    if (nextEnabledAt != null) {
      final savedAt = await prefs.setString(
        '$_autoCheckOutEnabledAtKeyPrefix$scope',
        nextEnabledAt.toIso8601String(),
      );
      if (!savedAt) {
        throw const AttendanceSyncPreferenceWriteException();
      }
    } else {
      await prefs.remove('$_autoCheckOutEnabledAtKeyPrefix$scope');
    }

    return AttendanceAutoCheckOutSettings(
      enabled: enabled,
      enabledAt: nextEnabledAt,
      gracePeriod: current.gracePeriod,
      excludedMembershipIds: current.excludedMembershipIds,
    );
  }

  Future<AttendanceAutoCheckOutSettings> saveAutoCheckOutGracePeriod({
    required String ownerUserId,
    required String businessId,
    required Duration gracePeriod,
  }) async {
    if (!supportedAutoCheckOutGracePeriods.contains(gracePeriod)) {
      throw ArgumentError.value(gracePeriod, 'gracePeriod');
    }
    final prefs = await _preferences;
    final scope = _autoCheckOutScope(ownerUserId, businessId);
    final current = await loadAutoCheckOutSettings(ownerUserId, businessId);

    final saved = await prefs.setInt(
      '$_autoCheckOutGraceMinutesKeyPrefix$scope',
      gracePeriod.inMinutes,
    );
    if (!saved) {
      throw const AttendanceSyncPreferenceWriteException();
    }

    return current.copyWith(gracePeriod: gracePeriod);
  }

  Future<AttendanceAutoCheckOutSettings> saveAutoCheckOutExcludedMembershipIds({
    required String ownerUserId,
    required String businessId,
    required Iterable<String> excludedMembershipIds,
  }) async {
    final prefs = await _preferences;
    final scope = _autoCheckOutScope(ownerUserId, businessId);
    final current = await loadAutoCheckOutSettings(ownerUserId, businessId);

    final normalized =
        excludedMembershipIds
            .map((id) => id.trim())
            .where((id) => id.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    final saved = await prefs.setStringList(
      '$_autoCheckOutExcludedKeyPrefix$scope',
      normalized,
    );
    if (!saved) {
      throw const AttendanceSyncPreferenceWriteException();
    }

    return current.copyWith(excludedMembershipIds: normalized.toSet());
  }

  Future<FlexiblePeriodMetadata?> loadFlexiblePeriodMetadata({
    required String ownerUserId,
    required String businessId,
    required String attendanceRecordId,
  }) async {
    final prefs = await _preferences;
    final key = _flexiblePeriodKey(ownerUserId, businessId, attendanceRecordId);
    final raw = prefs.getString(key);
    if (raw == null) return null;
    return FlexiblePeriodMetadata.tryFromJsonString(raw);
  }

  Future<void> saveFlexiblePeriodMetadata({
    required String ownerUserId,
    required String businessId,
    required String attendanceRecordId,
    required FlexiblePeriodMetadata metadata,
  }) async {
    final prefs = await _preferences;
    final key = _flexiblePeriodKey(ownerUserId, businessId, attendanceRecordId);
    final saved = await prefs.setString(key, jsonEncode(metadata.toJson()));
    if (!saved) {
      throw const AttendanceSyncPreferenceWriteException();
    }
  }

  Future<void> removeFlexiblePeriodMetadata({
    required String ownerUserId,
    required String businessId,
    required String attendanceRecordId,
  }) async {
    final prefs = await _preferences;
    final key = _flexiblePeriodKey(ownerUserId, businessId, attendanceRecordId);
    await prefs.remove(key);
  }

  String _flexiblePeriodKey(
    String ownerUserId,
    String businessId,
    String attendanceRecordId,
  ) {
    final scope = _autoCheckOutScope(ownerUserId, businessId);
    final recordId = attendanceRecordId.trim();
    if (recordId.isEmpty) {
      throw ArgumentError.value(attendanceRecordId, 'attendanceRecordId');
    }
    return '$_flexiblePeriodKeyPrefix$scope.$recordId';
  }

  String _autoCheckOutScope(String ownerUserId, String businessId) {
    final owner = ownerUserId.trim();
    final business = businessId.trim();
    if (owner.isEmpty) {
      throw ArgumentError.value(ownerUserId, 'ownerUserId');
    }
    if (business.isEmpty) {
      throw ArgumentError.value(businessId, 'businessId');
    }
    return '$owner.$business';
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
