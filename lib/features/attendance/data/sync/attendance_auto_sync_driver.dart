import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_retry_policy.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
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
    this.lastSentCount = 0,
    this.lastReconciledCount = 0,
    this.unresolvedReceiptsCount = 0,
    this.lastFailureReason,
  });

  final AttendanceAutoSyncStatus status;
  final bool isSyncing;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final int lastSentCount;
  final int lastReconciledCount;
  final int unresolvedReceiptsCount;
  final String? lastFailureReason;

  AttendanceAutoSyncState copyWith({
    AttendanceAutoSyncStatus? status,
    bool? isSyncing,
    DateTime? lastAttemptAt,
    DateTime? lastSuccessAt,
    int? lastSentCount,
    int? lastReconciledCount,
    int? unresolvedReceiptsCount,
    String? lastFailureReason,
    bool clearFailureReason = false,
  }) {
    return AttendanceAutoSyncState(
      status: status ?? this.status,
      isSyncing: isSyncing ?? this.isSyncing,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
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

/// Coordinates automatic, debounced, single-flight attendance synchronization
/// across session lifecycle, local punches, app foregrounding, and network
/// recovery signals without mutating Outbox rows during inspection.
final class AttendanceAutoSyncDriver extends ChangeNotifier {
  AttendanceAutoSyncDriver({
    required AppDatabase database,
    required this._sessionFence,
    required this._coordinator,
    DateTime Function()? clock,
    this._debounceDelay = const Duration(milliseconds: 300),
    this._connectivityProbeCooldown = const Duration(seconds: 5),
    this._batchLimit = 25,
  }) : _db = database,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final AccountSessionFence _sessionFence;
  final AttendanceSyncCoordinator _coordinator;
  final DateTime Function() _clock;
  final Duration _debounceDelay;
  final Duration _connectivityProbeCooldown;
  final int _batchLimit;

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  AttendanceAutoSyncState _state = const AttendanceAutoSyncState();
  AttendanceAutoSyncState get state => _state;

  Timer? _debounceTimer;
  _PendingSyncRequest? _debouncedRequest;
  _PendingSyncRequest? _queuedRequest;
  Future<void>? _activeRun;
  int _generation = 0;
  bool _disposed = false;
  bool _sawTransportFailure = false;
  DateTime? _lastConnectivityProbeAt;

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

  void onSessionRestored() => scheduleDebounced(onlyIfDue: true);

  void onLoginSucceeded() => scheduleDebounced(onlyIfDue: true);

  void onShellOpened() => scheduleDebounced(onlyIfDue: true);

  void onLocalAttendanceRecorded({required String businessId}) =>
      scheduleDebounced(onlyIfDue: true, businessId: businessId);

  void onAppResumed() => scheduleDebounced(onlyIfDue: true);

  void onConnectivityRestored() {
    if (_disposed || _activeRun != null) return;
    final now = _clock().toUtc();
    final recentProbe =
        _lastConnectivityProbeAt != null &&
        now.difference(_lastConnectivityProbeAt!) < _connectivityProbeCooldown;
    if (!_sawTransportFailure && recentProbe) {
      return;
    }
    _lastConnectivityProbeAt = now;
    scheduleDebounced(onlyIfDue: true);
  }

  Future<void> onPeriodicTick() => triggerNow(onlyIfDue: true);

  /// Cancels pending debounced syncs and invalidates any in-flight generation
  /// when the user signs out or switches accounts.
  void onAccountChangedOrSignedOut() {
    _generation++;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _debouncedRequest = null;
    _queuedRequest = null;
    _sawTransportFailure = false;
    _lastConnectivityProbeAt = null;
    if (!_disposed) {
      _emit(const AttendanceAutoSyncState());
    }
  }

  void scheduleDebounced({
    bool refreshSnapshot = false,
    bool onlyIfDue = true,
    String? businessId,
  }) {
    if (_disposed) return;
    try {
      _sessionFence.capture();
    } on StateError {
      return;
    }

    final next = _PendingSyncRequest(
      onlyIfDue: onlyIfDue,
      refreshSnapshot: refreshSnapshot,
      businessId: businessId,
    );
    _debouncedRequest = _debouncedRequest == null
        ? next
        : _debouncedRequest!.merge(next);

    final scheduledGeneration = _generation;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () {
      _debounceTimer = null;
      final request = _debouncedRequest;
      _debouncedRequest = null;
      if (_disposed || scheduledGeneration != _generation || request == null) {
        return;
      }
      unawaited(
        triggerNow(
          onlyIfDue: request.onlyIfDue,
          refreshSnapshot: request.refreshSnapshot,
          businessId: request.businessId,
        ),
      );
    });
  }

  /// Runs a bounded single-flight sync cycle (or coalesces into the active
  /// cycle if one is already running).
  Future<void> triggerNow({
    bool onlyIfDue = true,
    bool refreshSnapshot = false,
    String? businessId,
  }) {
    if (_disposed) return Future<void>.value();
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
              _sawTransportFailure = true;
              break;
            case AttendanceRetryDisposition.blocked:
              break;
          }
          if (sawAuthFailure) break;
        }

        if (result.batchLimitReached) {
          // Reschedule remaining due items on the next cycle rather than
          // starving the UI or exceeding bounded batch limits.
          scheduleDebounced(onlyIfDue: true, businessId: target.businessId);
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
        _sawTransportFailure = true;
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
      _sawTransportFailure = true;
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

    _sawTransportFailure = false;
    _emit(
      _state.copyWith(
        status: AttendanceAutoSyncStatus.succeeded,
        isSyncing: false,
        lastSuccessAt: _clock().toUtc(),
        lastSentCount: totalSent,
        lastReconciledCount: totalReconciled,
        unresolvedReceiptsCount: totalUnresolved,
        clearFailureReason: true,
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _debouncedRequest = null;
    _queuedRequest = null;
    super.dispose();
  }
}
