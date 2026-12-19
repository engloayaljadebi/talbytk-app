import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import 'attendance_retry_policy.dart';

/// An immutable selection tied to the originating session and queue revision.
final class AttendanceScheduledEvent {
  const AttendanceScheduledEvent._(this._lease, this._row, this.businessId);
  final AccountSessionLease _lease;
  final SyncOperation _row;
  final String businessId;
  String get operationId => _row.id;
  int get previousFailures => _row.attempts;
}

/// Uses existing SyncOperations statuses. Holds are retained, not deleted.
/// The coordinator must serialize dispatch and failure recording per instance.
final class AttendanceQueueScheduler {
  AttendanceQueueScheduler(this._db);
  final AppDatabase _db;
  static const _policy = AttendanceRetryPolicy();
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  bool _eligible(SyncOperation row, DateTime now) =>
      (row.status == SyncOperationStatuses.pending ||
          row.status == SyncOperationStatuses.retrying) &&
      row.attempts >= 0 &&
      (row.nextAttemptAt == null || !row.nextAttemptAt!.isAfter(now));

  /// The queue payload has no business ID. Resolve scope from owned records
  /// and membership cache. Unknown membership is deferred, never guessed.
  /// Returns the membership ID when in scope, or null otherwise.
  Future<String?> _membershipIdInScope(
    AccountSessionLease lease,
    String businessId,
    SyncOperation row,
  ) async {
    lease.ensureCurrent();
    if (row.ownerUserId != lease.ownerUserId ||
        row.entityType != 'attendance' ||
        (row.operation != 'check_in' && row.operation != 'check_out') ||
        row.id != 'attendance:${row.operation}:${row.entityId}') {
      return null;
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
      return null;
    }
    final member =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessMembershipId.equals(record.businessMembershipId),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();
    if (member == null || member.businessId != businessId) return null;
    if (row.operation == 'check_out') {
      if (record.checkInReceivedAt == null) return null;
      final dependency =
          await (_db.select(_db.syncOperations)
                ..where((t) => t.id.equals('attendance:check_in:${record.id}')))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (dependency != null) return null;
    }
    return record.businessMembershipId;
  }

  Future<bool> _inScope(
    AccountSessionLease lease,
    String businessId,
    SyncOperation row,
  ) async => (await _membershipIdInScope(lease, businessId, row)) != null;

  /// Returns a bounded batch in deterministic order. Re-select after a check-in
  /// is accepted to make its dependent checkout eligible in the same cycle.
  Future<List<AttendanceScheduledEvent>> due({
    required AccountSessionLease lease,
    required String businessId,
    required DateTime now,
    int limit = 25,
  }) async {
    lease.ensureCurrent();
    if (!_uuid.hasMatch(businessId) || limit < 1 || limit > 100) {
      throw ArgumentError('Invalid attendance queue selection.');
    }
    final selected = await _db.transaction(() async {
      lease.ensureCurrent();
      final rows =
          await (_db.select(_db.syncOperations)
                ..where(
                  (t) =>
                      t.ownerUserId.equals(lease.ownerUserId) &
                      t.entityType.equals('attendance') &
                      (t.status.equals(SyncOperationStatuses.pending) |
                          t.status.equals(SyncOperationStatuses.retrying)),
                )
                ..orderBy([
                  (t) => OrderingTerm.asc(t.createdAt),
                  (t) => OrderingTerm.asc(t.id),
                ]))
              .get();
      lease.ensureCurrent();
      final blockedMemberships = <String>{};
      final result = <AttendanceScheduledEvent>[];
      for (final row in rows) {
        final membershipId = await _membershipIdInScope(lease, businessId, row);
        if (membershipId == null) continue;
        if (blockedMemberships.contains(membershipId)) continue;
        if (!_eligible(row, now)) {
          blockedMemberships.add(membershipId);
          continue;
        }
        result.add(AttendanceScheduledEvent._(lease, row, businessId));
        blockedMemberships.add(membershipId);
        if (result.length == limit) break;
      }
      lease.ensureCurrent();
      return List<AttendanceScheduledEvent>.unmodifiable(result);
    });
    lease.ensureCurrent();
    return selected;
  }

  /// Only a still-current selection can be updated. No raw exceptions or
  /// payloads are written to lastError. A consumed/changed row is never recreated.
  Future<AttendanceRetryDecision> recordFailure({
    required AccountSessionLease lease,
    required AttendanceScheduledEvent event,
    required Object failure,
    required DateTime now,
  }) async {
    lease.ensureCurrent();
    event._lease.ensureCurrent();
    if (event._lease.ownerUserId != lease.ownerUserId) {
      throw StateError('Attendance queue account mismatch.');
    }
    final decision = await _db.transaction(() async {
      lease.ensureCurrent();
      event._lease.ensureCurrent();
      final row =
          await (_db.select(_db.syncOperations)..where(
                (t) =>
                    t.id.equals(event.operationId) &
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.entityType.equals('attendance'),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (row == null ||
          row != event._row ||
          !_eligible(row, now) ||
          !(await _inScope(lease, event.businessId, row))) {
        throw StateError('Attendance queue selection changed.');
      }
      final next = _policy.decide(
        failure: failure,
        previousFailures: row.attempts,
        now: now,
      );
      final retry = next.disposition == AttendanceRetryDisposition.retryLater;
      // Drift's default SQLite timestamp precision is seconds; round up, never
      // schedule earlier than the policy. All other dispositions are durable holds.
      final at = next.nextAttemptAt;
      final rounded = at == null
          ? null
          : DateTime.fromMicrosecondsSinceEpoch(
              ((at.microsecondsSinceEpoch + 999999) ~/ 1000000) * 1000000,
              isUtc: true,
            );
      event._lease.ensureCurrent();
      lease.ensureCurrent();
      final count =
          await (_db.update(_db.syncOperations)..where(
                (t) =>
                    t.id.equals(row.id) &
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.entityType.equals('attendance') &
                    t.payloadJson.equals(row.payloadJson) &
                    t.status.equals(row.status) &
                    t.attempts.equals(row.attempts),
              ))
              .write(
                SyncOperationsCompanion(
                  status: Value(
                    retry
                        ? SyncOperationStatuses.retrying
                        : SyncOperationStatuses.permanentFailure,
                  ),
                  attempts: Value(
                    row.attempts < 2147483647 ? row.attempts + 1 : row.attempts,
                  ),
                  lastError: Value(next.reason),
                  nextAttemptAt: Value(rounded),
                ),
              );
      lease.ensureCurrent();
      event._lease.ensureCurrent();
      if (count != 1) throw StateError('Attendance queue update lost.');
      return next;
    });
    lease.ensureCurrent();
    return decision;
  }
}
