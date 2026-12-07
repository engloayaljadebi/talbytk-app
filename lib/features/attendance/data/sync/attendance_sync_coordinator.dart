import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import '../datasources/local/attendance_history_local_datasource.dart';
import '../datasources/local/attendance_outbox_local_datasource.dart';
import '../datasources/local/attendance_snapshot_local_datasource.dart';
import '../datasources/remote/attendance_remote_datasource.dart';
import 'attendance_push_dispatcher.dart';
import 'attendance_queue_scheduler.dart';
import 'attendance_receipt_reconciler.dart';
import 'attendance_retry_policy.dart';

final class AttendanceSyncCycleResult {
  const AttendanceSyncCycleResult({required this.sent, required this.reconciled,
    required this.unresolvedReceipts, required this.history, required this.failure,
    required this.batchLimitReached});
  final int sent;
  final int reconciled;
  final int unresolvedReceipts;
  final AttendanceHistoryImportResult history;
  final AttendanceRetryDecision? failure;
  final bool batchLimitReached;
}

/// One bounded, explicit cycle. Use a single instance for all attendance
/// triggers. Lifecycle wiring and multi-range recovery are separate steps.
final class AttendanceSyncCoordinator {
  AttendanceSyncCoordinator(this._db, this._client,
      {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _reader = AttendanceRemoteDataSource(_client),
      _snapshot = AttendanceSnapshotLocalDataSource(_db, clock: clock),
      _history = AttendanceHistoryLocalDataSource(_db, clock: clock),
      _scheduler = AttendanceQueueScheduler(_db),
      _reconciler = AttendanceReceiptReconciler(_db),
      _dispatcher = AttendancePushDispatcher(
        outbox: AttendanceOutboxLocalDataSource(_db), client: _client);
  final AppDatabase _db;
  final GeneratedApiClient _client;
  final DateTime Function() _clock;
  final AttendanceRemoteDataSource _reader;
  final AttendanceSnapshotLocalDataSource _snapshot;
  final AttendanceHistoryLocalDataSource _history;
  final AttendanceQueueScheduler _scheduler;
  final AttendanceReceiptReconciler _reconciler;
  final AttendancePushDispatcher _dispatcher;
  bool _busy = false;

  Future<AttendanceSyncCycleResult> run({required AccountSessionLease lease,
    required String businessId, required String fromWorkDate,
    required String toWorkDate, int limit = 25, bool refreshSnapshot = false}) async {
    lease.ensureCurrent();
    if (_busy) throw StateError('Attendance sync cycle already running.');
    final from = AttendanceWorkCalendar.parseDate(fromWorkDate);
    final to = AttendanceWorkCalendar.parseDate(toWorkDate);
    if (limit < 1 || limit > 100 || to.isBefore(from) || to.difference(from).inDays > 30) {
      throw ArgumentError('Invalid attendance sync cycle.');
    }
    _busy = true;
    try {
      final auth = _client.captureProtectedRequestAuthExtra();
      void guard() {
        lease.ensureCurrent();
        _client.ensureProtectedRequestAuthCurrent(auth);
      }
      Future<api.AttendanceHistory> read() async {
        guard();
        final h = await _reader.fetchHistory(lease: lease, businessId: businessId,
          fromWorkDate: fromWorkDate, toWorkDate: toWorkDate);
        guard();
        return h;
      }
      var reconciled = 0, unresolved = 0, sent = 0;
      Future<void> settle(api.AttendanceHistory h) async {
        guard();
        final queued = await (_db.select(_db.syncOperations)..where((t) =>
          t.ownerUserId.equals(lease.ownerUserId) & t.entityType.equals('attendance'))).get();
        guard();
        final pendingKeys = queued.map((q) => q.id).toSet();
        var attempted = 0;
        // Settle check-in receipts before checkout, regardless of wire order.
        for (final operation in [api.AttendanceHistoryReceiptOperationEnum.checkIn,
            api.AttendanceHistoryReceiptOperationEnum.checkOut]) {
          for (final record in h.records) {
            for (final proof in record.receipts.where((p) => p.operation == operation)) {
              if (!pendingKeys.contains(proof.idempotencyKey)) continue;
              if (attempted >= 100) {
                unresolved++;
                continue;
              }
              attempted++;
              guard();
              try {
                final accepted = await _reconciler.reconcile(lease: lease,
                  businessId: businessId, operationId: proof.idempotencyKey,
                  history: h, now: _clock());
                guard();
                if (accepted) reconciled++;
              } on StateError {
                guard();
                unresolved++;
              }
            }
          }
        }
      }
      var history = await read();
      await settle(history);
      guard();
      AttendanceRetryDecision? failure;
      while (sent < limit) {
        guard();
        final due = await _scheduler.due(lease: lease, businessId: businessId,
          now: _clock(), limit: 1);
        guard();
        if (due.isEmpty) break;
        final event = due.single;
        try {
          await _dispatcher.dispatch(lease: lease, businessId: businessId,
            operationId: event.operationId);
          guard();
          sent++;
        } catch (error) {
          // A changed auth/session never records failure on an old queue.
          guard();
          failure = await _scheduler.recordFailure(lease: lease, event: event,
            failure: error, now: _clock());
          guard();
          // Stop the batch on any failure (including 429), rather than flood
          // the service or immediately retry a held dependent checkout.
          break;
        }
      }
      if (sent > 0 && failure == null) {
        history = await read();
        await settle(history);
        guard();
      }
      final imported = await _history.importHistory(lease: lease, businessId: businessId,
        fromWorkDate: fromWorkDate, toWorkDate: toWorkDate, history: history);
      guard();
      // Preserve current membership context for pending events before refresh.
      // Do not issue more HTTP requests after an unsuccessful push.
      if (refreshSnapshot && failure == null && sent < limit) {
        final snapshot = await _reader.fetchSnapshot(lease: lease, businessId: businessId);
        guard();
        await _snapshot.replaceSnapshot(lease: lease, businessId: businessId, snapshot: snapshot);
        guard();
      }
      return AttendanceSyncCycleResult(sent: sent, reconciled: reconciled,
        unresolvedReceipts: unresolved, history: imported, failure: failure,
        batchLimitReached: sent == limit);
    } finally {
      _busy = false;
    }
  }
}
