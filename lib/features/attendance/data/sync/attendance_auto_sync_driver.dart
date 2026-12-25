import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_retry_policy.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_auto_check_out_service.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// Bounded sync target discovered strictly from local owned Outbox rows.
final class AttendanceDueSyncTarget {
  const AttendanceDueSyncTarget({
    required this.businessId,
    required this.fromWorkDate,
    required this.toWorkDate,
    required this.dueOperationCount,
  });

  final String businessId;
  final String fromWorkDate;
  final String toWorkDate;
  final int dueOperationCount;
}

enum AttendanceAutoSyncStatus {
  idle,
  syncing,
  succeeded,
  retryScheduled,
  authenticationRequired,
  conflictNeedsReview,
  failed,
}

/// Sanitized sync status for UI observation. Never contains tokens, PINs,
/// raw payloads, or unredacted transport errors.
final class AttendanceAutoSyncState {
  const AttendanceAutoSyncState({
    this.status = AttendanceAutoSyncStatus.idle,
    this.isSyncing = false,
    this.lastAttemptAt,
    this.lastSuccessAt,
    this.settingsError,
    this.lastSentCount = 0,
    this.lastReconciledCount = 0,
    this.unresolvedReceiptsCount = 0,
    this.lastFailureReason,
  });

  final AttendanceAutoSyncStatus status;
  final bool isSyncing;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String? settingsError;
  final int lastSentCount;
  final int lastReconciledCount;
  final int unresolvedReceiptsCount;
  final String? lastFailureReason;

  AttendanceAutoSyncState copyWith({
    AttendanceAutoSyncStatus? status,
    bool? isSyncing,
    DateTime? lastAttemptAt,
    DateTime? lastSuccessAt,
    String? settingsError,
    int? lastSentCount,
    int? lastReconciledCount,
    int? unresolvedReceiptsCount,
    String? lastFailureReason,
    bool clearFailureReason = false,
    bool clearSettingsError = false,
  }) {
    return AttendanceAutoSyncState(
      status: status ?? this.status,
      isSyncing: isSyncing ?? this.isSyncing,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      settingsError: clearSettingsError
          ? null
          : (settingsError ?? this.settingsError),
      lastSentCount: lastSentCount ?? this.lastSentCount,
      lastReconciledCount: lastReconciledCount ?? this.lastReconciledCount,
      unresolvedReceiptsCount:
          unresolvedReceiptsCount ?? this.unresolvedReceiptsCount,
      lastFailureReason: clearFailureReason
          ? null
          : (lastFailureReason ?? this.lastFailureReason),
    );
  }
}

final class _PendingSyncRequest {
  const _PendingSyncRequest({
    required this.onlyIfDue,
    required this.refreshSnapshot,
    this.businessId,
  });

  final bool onlyIfDue;
  final bool refreshSnapshot;
  final String? businessId;

  _PendingSyncRequest merge(_PendingSyncRequest next) {
    return _PendingSyncRequest(
      onlyIfDue: onlyIfDue && next.onlyIfDue,
      refreshSnapshot: refreshSnapshot || next.refreshSnapshot,
      businessId: businessId == next.businessId ? businessId : null,
    );
  }
}

/// Coordinates interval-based, single-flight attendance synchronization.
/// Lifecycle events can trigger an explicit best-effort cycle.
final class AttendanceAutoSyncDriver extends ChangeNotifier {
  AttendanceAutoSyncDriver({
    required AppDatabase database,
    required this._sessionFence,
    required this._coordinator,
    this.preferences,
    AttendanceAutoCheckOutService? autoCheckOutService,
    DateTime Function()? clock,
    this._batchLimit = 25,
  }) : _db = database,
       _autoCheckOut = autoCheckOutService,
       _clock = clock ?? DateTime.now {
    _settingsReady = _restorePreferences();
  }

  static const defaultSyncInterval =
      AttendanceSyncPreferences.defaultSyncInterval;

  final AppDatabase _db;
  final AccountSessionFence _sessionFence;
  final AttendanceSyncCoordinator _coordinator;
  final AttendanceSyncPreferences? preferences;
  final AttendanceAutoCheckOutService? _autoCheckOut;
  final DateTime Function() _clock;
  Duration _syncInterval = defaultSyncInterval;
  final int _batchLimit;
  late final Future<void> _settingsReady;
  final Map<String, AttendanceAutoCheckOutSettings>
  _autoCheckOutSettingsByBusiness = {};

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  AttendanceAutoSyncState _state = const AttendanceAutoSyncState();
  AttendanceAutoSyncState get state => _state;
  Duration get syncInterval => _syncInterval;
  bool get isDailyMidnightSchedule =>
      _syncInterval == AttendanceSyncPreferences.dailyMidnightSyncInterval;

  /// Delay until the next scheduled automatic sync tick.
  /// For the daily 12:00 AM mode this targets the next local midnight.
  Duration nextScheduledDelay() {
    if (isDailyMidnightSchedule) {
      return AttendanceSyncPreferences.durationUntilNextMidnight(_clock());
    }
    return _syncInterval;
  }

  _PendingSyncRequest? _queuedRequest;
  Future<void>? _activeRun;
  int _generation = 0;
  bool _disposed = false;

  Future<void> _restorePreferences() async {
    final store = preferences;
    if (store == null) return;

    try {
      _syncInterval = await store.loadSyncInterval();
      await _loadLastSuccessAt(store);
    } on Exception {
      if (!_disposed) {
        _emit(
          _state.copyWith(
            settingsError: 'تعذر تحميل إعدادات المزامنة المحلية.',
          ),
        );
      }
    }
  }

  Future<void> _loadLastSuccessAt(AttendanceSyncPreferences store) async {
    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }

    final lastSuccessAt = await store.loadLastSuccessAt(lease.ownerUserId);
    if (_disposed || !lease.isCurrent) return;
    _emit(
      _state.copyWith(lastSuccessAt: lastSuccessAt, clearSettingsError: true),
    );
  }

  Future<void> setSyncInterval(Duration interval) async {
    if (!AttendanceSyncPreferences.supportedIntervals.contains(interval)) {
      throw ArgumentError.value(interval, 'interval');
    }

    await _settingsReady;
    await preferences?.saveSyncInterval(interval);
    if (_disposed) return;

    _syncInterval = interval;
    _emit(_state.copyWith(clearSettingsError: true));
  }

  AttendanceAutoCheckOutSettings autoCheckOutSettingsFor(String businessId) {
    return _autoCheckOutSettingsByBusiness[businessId] ??
        const AttendanceAutoCheckOutSettings();
  }

  Future<void> loadAutoCheckOutSettings(String businessId) async {
    final store = preferences;
    if (store == null) return;
    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }
    try {
      final loaded = await store.loadAutoCheckOutSettings(
        lease.ownerUserId,
        businessId,
      );
      if (_disposed || !lease.isCurrent) return;
      _autoCheckOutSettingsByBusiness[businessId] = loaded;
      notifyListeners();
    } on Exception {
      if (!_disposed && lease.isCurrent) {
        _emit(
          _state.copyWith(
            settingsError: 'تعذر تحميل إعدادات الانصراف التلقائي المحلية.',
          ),
        );
      }
    }
  }

  Future<void> setAutoCheckOutEnabled({
    required String businessId,
    required bool enabled,
  }) async {
    final store = preferences;
    if (store == null) return;
    await _settingsReady;
    final lease = _sessionFence.capture();
    final updated = await store.setAutoCheckOutEnabled(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      enabled: enabled,
      now: _clock(),
    );
    if (_disposed || !lease.isCurrent) return;
    _autoCheckOutSettingsByBusiness[businessId] = updated;
    _emit(_state.copyWith(clearSettingsError: true));
  }

  Future<void> setAutoCheckOutGracePeriod({
    required String businessId,
    required Duration gracePeriod,
  }) async {
    final store = preferences;
    if (store == null) return;
    await _settingsReady;
    final lease = _sessionFence.capture();
    final updated = await store.saveAutoCheckOutGracePeriod(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      gracePeriod: gracePeriod,
    );
    if (_disposed || !lease.isCurrent) return;
    _autoCheckOutSettingsByBusiness[businessId] = updated;
    _emit(_state.copyWith(clearSettingsError: true));
  }

  Future<void> setAutoCheckOutExcludedMembershipIds({
    required String businessId,
    required Iterable<String> excludedMembershipIds,
  }) async {
    final store = preferences;
    if (store == null) return;
    await _settingsReady;
    final lease = _sessionFence.capture();
    final updated = await store.saveAutoCheckOutExcludedMembershipIds(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      excludedMembershipIds: excludedMembershipIds,
    );
    if (_disposed || !lease.isCurrent) return;
    _autoCheckOutSettingsByBusiness[businessId] = updated;
    _emit(_state.copyWith(clearSettingsError: true));
  }

  Future<void> _runAutoCheckOutBestEffort({String? businessId}) async {
    final service = _autoCheckOut;
    if (service == null || _disposed) return;

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }

    try {
      if (businessId != null) {
        await service.runForBusiness(lease: lease, businessId: businessId);
      } else {
        await service.runForAllCachedBusinesses(lease: lease);
      }
    } on StateError {
      // Account switched or cache unavailable; never block sync cycle.
    } catch (_) {
      // Auto check-out is best-effort and must not fail pushing.
    }
  }

  void _emit(AttendanceAutoSyncState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  /// Read-only check for any due attendance Outbox operations belonging to the
  /// current authenticated session. Never performs network I/O or mutates rows.
  Future<bool> hasDuePendingOperations({String? businessId}) async {
    final targets = await inspectDueTargets(businessId: businessId);
    return targets.isNotEmpty;
  }

  /// Inspects SyncOperations (read-only) and resolves authoritative businessId
  /// and bounded <=31-day work-date windows for due attendance operations.
  Future<List<AttendanceDueSyncTarget>> inspectDueTargets({
    String? businessId,
  }) async {
    if (_disposed) return const [];
    if (businessId != null && !_uuid.hasMatch(businessId)) {
      return const [];
    }

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return const [];
    }

    final now = _clock().toUtc();
    final rows =
        await (_db.select(_db.syncOperations)
              ..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.entityType.equals('attendance') &
                    (t.operation.equals('check_in') |
                        t.operation.equals('check_out')) &
                    (t.status.equals(SyncOperationStatuses.pending) |
                        t.status.equals(SyncOperationStatuses.retrying)) &
                    (t.nextAttemptAt.isNull() |
                        t.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();

    lease.ensureCurrent();
    if (rows.isEmpty) return const [];

    final candidateIds = <String>{for (final row in rows) row.id};
    final dueCheckInRecordIds = <String>{};
    final datesByBusiness = <String, Map<String, int>>{};

    for (final row in rows) {
      lease.ensureCurrent();
      if (row.attempts < 0 ||
          row.id != 'attendance:${row.operation}:${row.entityId}') {
        continue;
      }

      final record =
          await (_db.select(_db.attendanceRecords)..where(
                (t) =>
                    t.id.equals(row.entityId) &
                    t.ownerUserId.equals(lease.ownerUserId),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (record == null || record.recordedByUserId != lease.ownerUserId) {
        continue;
      }

      final member =
          await (_db.select(_db.businessMembershipCacheRecords)..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.businessMembershipId.equals(record.businessMembershipId),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (member == null || !_uuid.hasMatch(member.businessId)) {
        // Unknown or missing membership cache: defer without guessing.
        continue;
      }
      if (businessId != null && member.businessId != businessId) {
        continue;
      }

      if (row.operation == 'check_in') {
        dueCheckInRecordIds.add(record.id);
      } else {
        // Checkout is eligible now only if check-in is already acknowledged on
        // the server (and its queue row removed), or if its check-in is due in
        // this exact cycle so the coordinator can advance both sequentially.
        final checkInAlreadyDone =
            record.serverAttendanceId != null &&
            record.checkInReceivedAt != null;
        if (checkInAlreadyDone) {
          final blockingCheckIn =
              await (_db.select(_db.syncOperations)..where(
                    (t) => t.id.equals('attendance:check_in:${record.id}'),
                  ))
                  .getSingleOrNull();
          lease.ensureCurrent();
          if (blockingCheckIn != null) continue;
        } else if (!dueCheckInRecordIds.contains(record.id) &&
            !candidateIds.contains('attendance:check_in:${record.id}')) {
          continue;
        } else if (!dueCheckInRecordIds.contains(record.id)) {
          // Verify whether the check-in row in candidateIds belongs to the
          // same owner and is actually eligible; if check_in wasn't accepted
          // above yet, skip triggering solely for a blocked checkout.
          continue;
        }
      }

      final businessDates = datesByBusiness.putIfAbsent(
        member.businessId,
        () => <String, int>{},
      );
      businessDates.update(
        record.workDate,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    lease.ensureCurrent();
    if (datesByBusiness.isEmpty) return const [];

    final targets = <AttendanceDueSyncTarget>[];
    final sortedBusinesses = datesByBusiness.keys.toList()..sort();
    for (final bId in sortedBusinesses) {
      final dateCounts = datesByBusiness[bId]!;
      final sortedDates = dateCounts.keys.toList()..sort();

      var index = 0;
      while (index < sortedDates.length) {
        final anchorStr = sortedDates[index];
        final anchor = AttendanceWorkCalendar.parseDate(anchorStr);
        var endStr = anchorStr;
        var count = 0;

        while (index < sortedDates.length) {
          final currentStr = sortedDates[index];
          final current = AttendanceWorkCalendar.parseDate(currentStr);
          if (current.difference(anchor).inDays > 30) {
            break;
          }
          endStr = currentStr;
          count += dateCounts[currentStr]!;
          index++;
        }

        targets.add(
          AttendanceDueSyncTarget(
            businessId: bId,
            fromWorkDate: anchorStr,
            toWorkDate: endStr,
            dueOperationCount: count,
          ),
        );
      }
    }

    return List<AttendanceDueSyncTarget>.unmodifiable(targets);
  }

  void onSessionRestored() {
    unawaited(_onSessionReadyForAutoSync());
  }

  void onLoginSucceeded() {
    unawaited(_onSessionReadyForAutoSync());
  }

  void onShellOpened() => unawaited(_triggerAutomaticSync());

  void onAppBackgrounded() => unawaited(_triggerAutomaticSync());

  void onAppResumed() => unawaited(_triggerAutomaticSync());

  Future<void> _onSessionReadyForAutoSync() async {
    await _reloadLastSuccessAt();
    await _triggerAutomaticSync();
  }

  Future<void> _triggerAutomaticSync() async {
    await _settingsReady;
    if (_disposed) return;
    if (isDailyMidnightSchedule &&
        !AttendanceSyncPreferences.isDailyBackupDue(
          now: _clock(),
          lastSuccessAt: _state.lastSuccessAt,
        )) {
      await _runAutoCheckOutBestEffort();
      return;
    }
    await triggerNow(onlyIfDue: true);
  }

  Future<void> _reloadLastSuccessAt() async {
    await _settingsReady;
    final store = preferences;
    if (store == null) return;
    try {
      await _loadLastSuccessAt(store);
    } on Exception {
      if (!_disposed) {
        _emit(
          _state.copyWith(settingsError: 'تعذر تحميل وقت آخر مزامنة ناجحة.'),
        );
      }
    }
  }

  Future<void> onPeriodicTick() => _triggerAutomaticSync();

  /// Cancels pending debounced syncs and invalidates any in-flight generation
  /// when the user signs out or switches accounts.
  void onAccountChangedOrSignedOut() {
    _generation++;
    _queuedRequest = null;
    _autoCheckOutSettingsByBusiness.clear();
    if (!_disposed) {
      _emit(const AttendanceAutoSyncState());
    }
  }

  /// Runs a bounded single-flight sync cycle (or coalesces into the active
  /// cycle if one is already running).
  Future<void> triggerNow({
    bool onlyIfDue = true,
    bool refreshSnapshot = false,
    String? businessId,
  }) async {
    await _settingsReady;
    if (_disposed) return;
    final request = _PendingSyncRequest(
      onlyIfDue: onlyIfDue,
      refreshSnapshot: refreshSnapshot,
      businessId: businessId,
    );
    _queuedRequest = _queuedRequest == null
        ? request
        : _queuedRequest!.merge(request);

    if (_activeRun != null) {
      return _activeRun!;
    }

    final runFuture = _drainRequests();
    _activeRun = runFuture;
    return runFuture;
  }

  Future<void> _drainRequests() async {
    try {
      while (_queuedRequest != null && !_disposed) {
        final request = _queuedRequest!;
        _queuedRequest = null;
        await _executeCycle(request);
      }
    } finally {
      _activeRun = null;
    }
  }

  Future<void> _executeCycle(_PendingSyncRequest request) async {
    final runGeneration = _generation;

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }

    if (_disposed || runGeneration != _generation || !lease.isCurrent) {
      return;
    }

    // Run auto check-out before inspecting due outbox rows so newly closed
    // records are pushed in this same cycle, even if no push was due yet.
    await _runAutoCheckOutBestEffort(businessId: request.businessId);
    if (_disposed || runGeneration != _generation || !lease.isCurrent) {
      return;
    }

    List<AttendanceDueSyncTarget> targets;
    try {
      targets = await inspectDueTargets(businessId: request.businessId);
    } on StateError {
      return;
    }

    if (_disposed || runGeneration != _generation || !lease.isCurrent) {
      return;
    }

    if (request.onlyIfDue && targets.isEmpty) {
      return;
    }

    // Explicit non-due refresh for a known business (e.g. Kiosk opened).
    if (targets.isEmpty && !request.onlyIfDue && request.businessId != null) {
      if (!_uuid.hasMatch(request.businessId!)) return;
      final todayUtc = _clock().toUtc();
      final fromUtc = todayUtc.subtract(const Duration(days: 7));
      targets = [
        AttendanceDueSyncTarget(
          businessId: request.businessId!,
          fromWorkDate: AttendanceWorkCalendar.formatDate(fromUtc),
          toWorkDate: AttendanceWorkCalendar.formatDate(todayUtc),
          dueOperationCount: 0,
        ),
      ];
    }

    if (targets.isEmpty) {
      return;
    }

    final startedAt = _clock().toUtc();
    _emit(
      _state.copyWith(
        status: AttendanceAutoSyncStatus.syncing,
        isSyncing: true,
        lastAttemptAt: startedAt,
        clearFailureReason: true,
      ),
    );

    var totalSent = 0;
    var totalReconciled = 0;
    var totalUnresolved = 0;
    AttendanceRetryDecision? latestFailure;
    var sawAuthFailure = false;
    var sawConflict = false;
    String? fallbackFailureReason;

    try {
      for (var i = 0; i < targets.length; i++) {
        if (_disposed || runGeneration != _generation || !lease.isCurrent) {
          return;
        }
        final target = targets[i];
        final isLastWindowForBusiness =
            i == targets.length - 1 ||
            targets[i + 1].businessId != target.businessId;

        final result = await _coordinator.run(
          lease: lease,
          businessId: target.businessId,
          fromWorkDate: target.fromWorkDate,
          toWorkDate: target.toWorkDate,
          limit: _batchLimit,
          refreshSnapshot: request.refreshSnapshot && isLastWindowForBusiness,
        );

        if (_disposed || runGeneration != _generation || !lease.isCurrent) {
          return;
        }

        totalSent += result.sent;
        totalReconciled += result.reconciled;
        totalUnresolved += result.unresolvedReceipts;

        if (result.failure != null) {
          latestFailure = result.failure;
          switch (result.failure!.disposition) {
            case AttendanceRetryDisposition.authenticationRequired:
              sawAuthFailure = true;
              break;
            case AttendanceRetryDisposition.reconcile:
            case AttendanceRetryDisposition.rejected:
              sawConflict = true;
              break;
            case AttendanceRetryDisposition.retryLater:
              break;
            case AttendanceRetryDisposition.blocked:
              break;
          }
          if (sawAuthFailure) break;
        }
      }
    } on AttendanceReadFailure catch (error) {
      if (error.statusCode == 401) {
        sawAuthFailure = true;
        fallbackFailureReason = 'authentication_required';
      } else if (error.statusCode == null ||
          error.statusCode == 408 ||
          error.statusCode == 429 ||
          (error.statusCode! >= 500 && error.statusCode! <= 599)) {
        fallbackFailureReason = 'history_unavailable';
      } else {
        fallbackFailureReason = 'history_rejected';
      }
    } on StateError {
      // Session switched, auth revision changed, or local fence tripped.
      if (!_disposed && runGeneration == _generation && lease.isCurrent) {
        _emit(
          _state.copyWith(
            status: AttendanceAutoSyncStatus.failed,
            isSyncing: false,
            lastFailureReason: 'sync_state_blocked',
          ),
        );
      } else if (!_disposed) {
        _emit(_state.copyWith(isSyncing: false));
      }
      return;
    } catch (_) {
      fallbackFailureReason = 'sync_error';
    }

    if (_disposed || runGeneration != _generation || !lease.isCurrent) {
      return;
    }

    if (sawAuthFailure) {
      _emit(
        _state.copyWith(
          status: AttendanceAutoSyncStatus.authenticationRequired,
          isSyncing: false,
          lastSentCount: totalSent,
          lastReconciledCount: totalReconciled,
          unresolvedReceiptsCount: totalUnresolved,
          lastFailureReason: latestFailure?.reason ?? fallbackFailureReason,
        ),
      );
      return;
    }

    if (sawConflict || totalUnresolved > 0) {
      _emit(
        _state.copyWith(
          status: AttendanceAutoSyncStatus.conflictNeedsReview,
          isSyncing: false,
          lastSentCount: totalSent,
          lastReconciledCount: totalReconciled,
          unresolvedReceiptsCount: totalUnresolved,
          lastFailureReason:
              latestFailure?.reason ??
              fallbackFailureReason ??
              'conflict_needs_review',
        ),
      );
      return;
    }

    if (latestFailure != null) {
      final status =
          latestFailure.disposition == AttendanceRetryDisposition.retryLater
          ? AttendanceAutoSyncStatus.retryScheduled
          : AttendanceAutoSyncStatus.failed;
      _emit(
        _state.copyWith(
          status: status,
          isSyncing: false,
          lastSentCount: totalSent,
          lastReconciledCount: totalReconciled,
          unresolvedReceiptsCount: totalUnresolved,
          lastFailureReason: latestFailure.reason,
        ),
      );
      return;
    }

    if (fallbackFailureReason != null) {
      _emit(
        _state.copyWith(
          status: AttendanceAutoSyncStatus.retryScheduled,
          isSyncing: false,
          lastSentCount: totalSent,
          lastReconciledCount: totalReconciled,
          unresolvedReceiptsCount: totalUnresolved,
          lastFailureReason: fallbackFailureReason,
        ),
      );
      return;
    }

    final succeededAt = _clock().toUtc();
    _emit(
      _state.copyWith(
        status: AttendanceAutoSyncStatus.succeeded,
        isSyncing: false,
        lastSuccessAt: succeededAt,
        lastSentCount: totalSent,
        lastReconciledCount: totalReconciled,
        unresolvedReceiptsCount: totalUnresolved,
        clearFailureReason: true,
        clearSettingsError: true,
      ),
    );
    final store = preferences;
    if (store != null) {
      try {
        await store.saveLastSuccessAt(lease.ownerUserId, succeededAt);
      } on Exception {
        if (!_disposed && runGeneration == _generation && lease.isCurrent) {
          _emit(
            _state.copyWith(
              settingsError: 'تمت المزامنة لكن تعذر حفظ وقتها على الجهاز.',
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _queuedRequest = null;
    super.dispose();
  }
}
