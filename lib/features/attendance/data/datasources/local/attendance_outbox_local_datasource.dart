import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// Immutable dispatch ticket; never contains a PIN or an access token.
final class AttendanceQueuedEvent {
  AttendanceQueuedEvent._(
    this._lease,
    this._row,
    this.businessId,
    this.expectedServerAttendanceId,
    Map<String, Object?> payload,
  ) : payload = Map.unmodifiable(payload);
  final AccountSessionLease _lease;
  final SyncOperation _row;
  final String businessId;
  final String? expectedServerAttendanceId;
  final Map<String, Object?> payload;
  String get operationId => _row.id;
}

/// Local half of push sync. No network calls inside SQLite transactions.
final class AttendanceOutboxLocalDataSource {
  AttendanceOutboxLocalDataSource(this._db);
  final AppDatabase _db;
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );
  static const _keys = <String>{
    'schema_version',
    'idempotency_key',
    'client_attendance_id',
    'business_membership_id',
    'business_location_id',
    'timezone_at_event',
    'work_date',
    'operation',
    'reported_at',
    'source',
  };
  static const _legacyKeys = <String>{..._keys, 'requires_review'};

  void _require(bool condition) {
    if (!condition) {
      throw StateError(
        'Attendance outbox scope, dependency or evidence mismatch.',
      );
    }
  }

  bool _validId(String value) => value.length == 36 && _uuid.hasMatch(value);
  DateTime? _time(Object? value) {
    if (value is! String ||
        !RegExp(
          r'^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(?:\.000(?:000)?)?Z$',
        ).hasMatch(value)) {
      return null;
    }
    final t = DateTime.tryParse(value);
    return t != null &&
            t.isUtc &&
            t.toIso8601String().substring(0, 19) == value.substring(0, 19)
        ? t
        : null;
  }

  Future<AttendanceQueuedEvent> prepare({
    required AccountSessionLease lease,
    required String businessId,
    required String operationId,
  }) async {
    lease.ensureCurrent();
    final ticket = await _db.transaction(
      () => _load(lease, businessId, operationId),
    );
    lease.ensureCurrent();
    return ticket;
  }

  Future<AttendanceQueuedEvent> _load(
    AccountSessionLease lease,
    String businessId,
    String operationId,
  ) async {
    lease.ensureCurrent();
    _require(_validId(businessId));
    final owner = lease.ownerUserId;
    final queued =
        await (_db.select(_db.syncOperations)..where(
              (t) =>
                  t.id.equals(operationId) &
                  t.ownerUserId.equals(owner) &
                  t.entityType.equals('attendance'),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();
    if (queued == null) throw StateError('Owned attendance event not found.');
    _require(
      queued.status == SyncOperationStatuses.pending ||
          queued.status == SyncOperationStatuses.retrying,
    );
    final record =
        await (_db.select(_db.attendanceRecords)..where(
              (t) => t.id.equals(queued.entityId) & t.ownerUserId.equals(owner),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();
    if (record == null) throw StateError('Owned attendance record not found.');
    _require(
      _validId(record.id) &&
          _validId(record.businessMembershipId) &&
          _validId(record.businessLocationId),
    );
    _require(
      record.recordedByUserId == owner &&
          record.id != record.serverAttendanceId,
    );
    // A pending payload has no business_id. Resolve only through owned membership
    // cache; if it was removed, defer rather than guess the destination.
    final membership =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(owner) &
                  t.businessMembershipId.equals(record.businessMembershipId),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();
    _require(membership != null && membership.businessId == businessId);
    final locations =
        await (_db.select(_db.businessLocationCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(owner) &
                  t.locationId.equals(record.businessLocationId),
            ))
            .get();
    lease.ensureCurrent();
    _require(locations.every((l) => l.businessId == businessId));
    final Map<String, Object?> payload;
    try {
      payload = Map<String, Object?>.from(
        jsonDecode(queued.payloadJson) as Map,
      );
    } catch (_) {
      throw StateError('Invalid attendance outbox envelope.');
    }
    final checkIn = queued.operation == 'check_in';
    final reported = checkIn
        ? record.checkInReportedAt
        : record.checkOutReportedAt;
    final legacyPayload = payload.containsKey('requires_review');
    _require(
      (checkIn || queued.operation == 'check_out') &&
          queued.id == 'attendance:${queued.operation}:${record.id}' &&
          (legacyPayload
              ? payload.length == _legacyKeys.length &&
                    payload.keys.every(_legacyKeys.contains) &&
                    payload['requires_review'] == true
              : payload.length == _keys.length &&
                    payload.keys.every(_keys.contains)) &&
          payload['schema_version'] is int &&
          payload['schema_version'] == 1 &&
          payload['source'] == 'kiosk' &&
          payload['operation'] == queued.operation &&
          payload['idempotency_key'] == queued.id &&
          payload['client_attendance_id'] == record.id &&
          payload['business_membership_id'] == record.businessMembershipId &&
          payload['business_location_id'] == record.businessLocationId &&
          payload['timezone_at_event'] == record.timezoneAtEvent &&
          payload['work_date'] == record.workDate &&
          reported != null &&
          _time(payload['reported_at']) == reported.toUtc() &&
          (checkIn
              ? record.checkInSource == 'kiosk' &&
                    record.checkInTimeTrusted &&
                    record.checkInApprovalStatus ==
                        AttendanceApprovalStatuses.approved &&
                    record.checkInAt?.toUtc() == reported.toUtc()
              : record.checkOutSource == 'kiosk' &&
                    record.checkOutTimeTrusted &&
                    record.checkOutApprovalStatus ==
                        AttendanceApprovalStatuses.approved &&
                    record.checkOutAt?.toUtc() == reported.toUtc()),
    );
    payload.remove('requires_review');
    final server = record.serverAttendanceId;
    _require(server == null || _validId(server));
    if (!checkIn) {
      final first =
          await (_db.select(_db.syncOperations)
                ..where((t) => t.id.equals('attendance:check_in:${record.id}')))
              .getSingleOrNull();
      lease.ensureCurrent();
      _require(first == null && record.checkInReceivedAt != null);
    }
    return AttendanceQueuedEvent._(lease, queued, businessId, server, payload);
  }

  /// Persist only receipt evidence, then remove exactly that accepted queue row.
  /// Do not advance the full record version: a receipt is not a history snapshot.
  /// A failed transaction leaves the original event available for idempotent replay.
  Future<void> acknowledge({
    required AccountSessionLease lease,
    required AttendanceQueuedEvent ticket,
    required AttendanceEventReceipt receipt,
  }) async {
    lease.ensureCurrent();
    ticket._lease.ensureCurrent();
    _require(ticket._row.ownerUserId == lease.ownerUserId);
    await _db.transaction(() async {
      ticket._lease.ensureCurrent();
      final fresh = await _load(lease, ticket.businessId, ticket.operationId);
      lease.ensureCurrent();
      _require(
        fresh._row.payloadJson == ticket._row.payloadJson &&
            fresh._row.entityId == ticket._row.entityId &&
            fresh.expectedServerAttendanceId ==
                ticket.expectedServerAttendanceId,
      );
      final checkIn = fresh._row.operation == 'check_in';
      final accepted = _time(receipt.acceptedAt);
      final reported = _time(fresh.payload['reported_at']);
      _require(
        receipt.idempotencyKey == fresh.operationId &&
            receipt.clientAttendanceId == fresh._row.entityId &&
            _validId(receipt.serverEventId) &&
            receipt.operation ==
                (checkIn
                    ? AttendanceEventReceiptOperationEnum.checkIn
                    : AttendanceEventReceiptOperationEnum.checkOut) &&
            (receipt.serverAttendanceId == null ||
                (_validId(receipt.serverAttendanceId!) &&
                    receipt.serverAttendanceId != fresh._row.entityId)) &&
            (fresh.expectedServerAttendanceId == null ||
                receipt.serverAttendanceId ==
                    fresh.expectedServerAttendanceId) &&
            receipt.acceptedVersion >= 1 &&
            accepted != null &&
            reported != null,
      );
      final record =
          await (_db.select(_db.attendanceRecords)..where(
                (t) =>
                    t.id.equals(fresh._row.entityId) &
                    t.ownerUserId.equals(lease.ownerUserId),
              ))
              .getSingle();
      lease.ensureCurrent();
      final previous = checkIn
          ? record.checkInReceivedAt
          : record.checkOutReceivedAt;
      _require(previous == null || previous.toUtc() == accepted);
      // A server identifier cannot be reassigned from a different local row,
      // even if that row belongs to another account.
      final serverId = receipt.serverAttendanceId;
      final matches = serverId == null
          ? <AttendanceRecord>[]
          : await (_db.select(_db.attendanceRecords)..where(
                  (t) =>
                      t.id.equals(serverId) |
                      t.serverAttendanceId.equals(serverId),
                ))
                .get();
      lease.ensureCurrent();
      _require(
        matches.every(
          (r) => r.id == record.id && r.ownerUserId == lease.ownerUserId,
        ),
      );
      _require(
        checkIn ||
            receipt.serverAttendanceId == null ||
            receipt.acceptedVersion > record.version,
      );
      final affected =
          await (_db.update(_db.attendanceRecords)..where(
                (t) =>
                    t.id.equals(record.id) &
                    t.ownerUserId.equals(lease.ownerUserId),
              ))
              .write(
                AttendanceRecordsCompanion(
                  serverAttendanceId: serverId == null
                      ? const Value.absent()
                      : Value(serverId),
                  checkInReceivedAt: checkIn
                      ? Value(accepted!)
                      : const Value.absent(),
                  checkOutReceivedAt: checkIn
                      ? const Value.absent()
                      : Value(accepted!),
                ),
              );
      lease.ensureCurrent();
      _require(affected == 1);
      _require(
        receipt.sequence >= 1 &&
            RegExp(r'^[0-9a-f]{64}$').hasMatch(receipt.payloadSha256),
      );
      final restored =
          await (_db.select(_db.attendanceRestoreEvents)..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.businessId.equals(fresh.businessId) &
                    t.serverEventId.equals(receipt.serverEventId),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      if (restored == null) {
        await _db
            .into(_db.attendanceRestoreEvents)
            .insert(
              AttendanceRestoreEventsCompanion.insert(
                ownerUserId: lease.ownerUserId,
                businessId: fresh.businessId,
                serverEventId: receipt.serverEventId,
                sequence: receipt.sequence,
                idempotencyKey: fresh.operationId,
                clientAttendanceId: fresh._row.entityId,
                businessMembershipId:
                    fresh.payload['business_membership_id']! as String,
                businessLocationId:
                    fresh.payload['business_location_id']! as String,
                timezoneAtEvent: fresh.payload['timezone_at_event']! as String,
                workDate: fresh.payload['work_date']! as String,
                operation: fresh._row.operation,
                reportedAt: reported!,
                source: fresh.payload['source']! as String,
                payloadSha256: receipt.payloadSha256,
                acceptedVersion: receipt.acceptedVersion,
                acceptedAt: accepted!,
                serverAttendanceIdAtAccept: Value(serverId),
                attendanceRecordId: Value(serverId),
              ),
            );
      } else {
        _require(
          restored.sequence == receipt.sequence &&
              restored.idempotencyKey == fresh.operationId &&
              restored.clientAttendanceId == fresh._row.entityId &&
              restored.businessMembershipId ==
                  fresh.payload['business_membership_id'] &&
              restored.businessLocationId ==
                  fresh.payload['business_location_id'] &&
              restored.workDate == fresh.payload['work_date'] &&
              restored.operation == fresh._row.operation &&
              restored.payloadSha256 == receipt.payloadSha256 &&
              restored.acceptedVersion == receipt.acceptedVersion &&
              restored.acceptedAt.toUtc() == accepted!.toUtc() &&
              restored.serverAttendanceIdAtAccept == serverId &&
              (restored.attendanceRecordId == null ||
                  restored.attendanceRecordId == serverId),
        );
      }
      lease.ensureCurrent();
      final removed =
          await (_db.delete(_db.syncOperations)..where(
                (t) =>
                    t.id.equals(fresh.operationId) &
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.entityType.equals('attendance') &
                    t.entityId.equals(record.id) &
                    t.payloadJson.equals(ticket._row.payloadJson),
              ))
              .go();
      lease.ensureCurrent();
      _require(removed == 1);
    });
    lease.ensureCurrent();
  }
}
