import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import '../datasources/local/attendance_outbox_local_datasource.dart';

/// Settles one explicitly selected operation using a scoped server history.
/// The caller must obtain history through the guarded remote reader and
/// serialize reconciliation with dispatch. No network inside the transaction.
final class AttendanceReceiptReconciler {
  AttendanceReceiptReconciler(this._db)
    : _outbox = AttendanceOutboxLocalDataSource(_db);
  final AppDatabase _db;
  final AttendanceOutboxLocalDataSource _outbox;
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  void _require(bool ok) {
    if (!ok) throw StateError('Attendance receipt reconciliation mismatch.');
  }

  DateTime _instant(String? value) {
    if (value == null ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$').hasMatch(value)) {
      throw StateError('Invalid attendance receipt time.');
    }
    AttendanceWorkCalendar.parseDate(value.substring(0, 10));
    AttendanceWorkCalendar.parseTime(value.substring(11, 19));
    return DateTime.parse(value).toUtc();
  }

  /// True only after committing a matching receipt. False means no receipt
  /// or no owned queued operation; absence is never proof of rejection.
  Future<bool> reconcile({
    required AccountSessionLease lease,
    required String businessId,
    required String operationId,
    required api.AttendanceHistory history,
    required DateTime now,
  }) async {
    lease.ensureCurrent();
    _require(
      _uuid.hasMatch(businessId) &&
          _uuid.hasMatch(lease.ownerUserId) &&
          history.schemaVersion ==
              api.AttendanceHistorySchemaVersionEnum.number1 &&
          history.complete &&
          history.businessId == businessId &&
          history.ownerUserId == lease.ownerUserId &&
          history.recordCount == history.records.length &&
          history.recordCount <= 5000,
    );
    final from = AttendanceWorkCalendar.parseDate(history.fromWorkDate);
    final to = AttendanceWorkCalendar.parseDate(history.toWorkDate);
    final generated = _instant(history.generatedAt);
    _require(
      !to.isBefore(from) &&
          to.difference(from).inDays <= 30 &&
          !generated.isAfter(now.toUtc()),
    );
    final ids = <String>{}, keys = <String>{};
    api.AttendanceHistoryRecord? match;
    api.AttendanceHistoryReceipt? proof;
    for (final r in history.records) {
      final date = AttendanceWorkCalendar.parseDate(r.workDate);
      _require(
        _uuid.hasMatch(r.serverAttendanceId) &&
            _uuid.hasMatch(r.businessMembershipId) &&
            _uuid.hasMatch(r.businessLocationId) &&
            r.version >= 1 &&
            !date.isBefore(from) &&
            !date.isAfter(to) &&
            ids.add(r.serverAttendanceId),
      );
      for (final p in r.receipts) {
        _require(keys.add(p.idempotencyKey));
        if (p.idempotencyKey == operationId) {
          match = r;
          proof = p;
        }
      }
    }
    final central = match;
    final accepted = proof;
    if (central == null || accepted == null) return false;
    final settled = await _db.transaction(() async {
      lease.ensureCurrent();
      final queued =
          await (_db.select(_db.syncOperations)..where(
                (t) =>
                    t.id.equals(operationId) &
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.entityType.equals('attendance'),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (queued == null) return false;
      final checkIn = queued.operation == 'check_in';
      _require(
        (checkIn || queued.operation == 'check_out') &&
            accepted.clientAttendanceId == queued.entityId &&
            accepted.operation ==
                (checkIn
                    ? api.AttendanceHistoryReceiptOperationEnum.checkIn
                    : api.AttendanceHistoryReceiptOperationEnum.checkOut) &&
            operationId ==
                'attendance:${queued.operation}:${queued.entityId}' &&
            accepted.acceptedVersion >= 1 &&
            accepted.acceptedVersion <= central.version,
      );
      final at = _instant(accepted.acceptedAt);
      _require(!at.isAfter(generated));
      final record =
          await (_db.select(_db.attendanceRecords)..where(
                (t) =>
                    t.id.equals(queued.entityId) &
                    t.ownerUserId.equals(lease.ownerUserId),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (record == null) throw StateError('Missing owned attendance record.');
      final reported = _instant(
        checkIn ? central.checkInReportedAt : central.checkOutReportedAt,
      );
      final received = _instant(
        checkIn ? central.checkInReceivedAt : central.checkOutReceivedAt,
      );
      _require(
        central.businessMembershipId == record.businessMembershipId &&
            central.businessLocationId == record.businessLocationId &&
            central.workDate == record.workDate &&
            central.timezoneAtEvent == record.timezoneAtEvent &&
            central.recordedByUserId == lease.ownerUserId &&
            (record.serverAttendanceId == null ||
                record.serverAttendanceId == central.serverAttendanceId) &&
            reported ==
                (checkIn ? record.checkInReportedAt : record.checkOutReportedAt)
                    ?.toUtc() &&
            received == at &&
            (checkIn
                ? central.checkInSource.name == 'kiosk' &&
                      central.checkInTimeTrusted
                : central.checkOutSource?.name == 'kiosk' &&
                      central.checkOutTimeTrusted),
      );
      // Reuse the tested outbox validator and atomic acknowledgment. A hold is
      // temporarily opened only within this outer transaction; any failure
      // rolls back both the status change and the receipt write.
      if (queued.status == SyncOperationStatuses.permanentFailure) {
        _require(queued.lastError != 'idempotency_conflict');
        final changed =
            await (_db.update(_db.syncOperations)..where(
                  (t) =>
                      t.id.equals(operationId) &
                      t.ownerUserId.equals(lease.ownerUserId) &
                      t.entityType.equals('attendance') &
                      t.status.equals(queued.status),
                ))
                .write(
                  const SyncOperationsCompanion(
                    status: Value(SyncOperationStatuses.pending),
                  ),
                );
        lease.ensureCurrent();
        _require(changed == 1);
      }
      final ticket = await _outbox.prepare(
        lease: lease,
        businessId: businessId,
        operationId: operationId,
      );
      lease.ensureCurrent();
      final receipt = api.AttendanceEventReceipt(
        (b) => b
          ..idempotencyKey = accepted.idempotencyKey
          ..clientAttendanceId = accepted.clientAttendanceId
          ..operation = checkIn
              ? api.AttendanceEventReceiptOperationEnum.checkIn
              : api.AttendanceEventReceiptOperationEnum.checkOut
          ..serverAttendanceId = central.serverAttendanceId
          ..serverEventId = accepted.serverEventId
          ..sequence = accepted.sequence
          ..payloadSha256 = accepted.payloadSha256
          ..acceptedVersion = accepted.acceptedVersion
          ..acceptedAt = accepted.acceptedAt
          ..replayed = true,
      );
      await _outbox.acknowledge(lease: lease, ticket: ticket, receipt: receipt);
      lease.ensureCurrent();
      return true;
    });
    lease.ensureCurrent();
    return settled;
  }
}
