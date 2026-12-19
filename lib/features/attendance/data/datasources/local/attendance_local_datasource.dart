import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// Persistence only.
///
/// The repository must validate authorization, PIN, schedule,
/// leave, timezone and work-date policy before calling mutations.
/// Do not connect this class directly to UI actions.
final class AttendanceLocalDataSource {
  AttendanceLocalDataSource(this._database);

  final AppDatabase _database;

  static const _entityType = 'attendance';

  DateTime _storageTime(DateTime value) {
    return DateTime.fromMillisecondsSinceEpoch(
      (value.millisecondsSinceEpoch ~/ 1000) * 1000,
      isUtc: true,
    );
  }

  void _validateId(String value) {
    if (value.isEmpty || value.trim() != value || value.length > 36) {
      throw ArgumentError('Invalid attendance identifier.');
    }
  }

  void _validateWorkDate(String value) {
    final parsed = DateTime.tryParse(value);

    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
        parsed == null ||
        parsed.toIso8601String().substring(0, 10) != value) {
      throw ArgumentError('Invalid attendance work date.');
    }
  }

  Future<List<AttendanceRecord>> findForWorkDate({
    required AccountSessionLease lease,
    required String membershipId,
    required String workDate,
  }) async {
    lease.ensureCurrent();

    _validateId(membershipId);
    _validateWorkDate(workDate);

    final result =
        await (_database.select(_database.attendanceRecords)..where(
              (row) =>
                  row.ownerUserId.equals(lease.ownerUserId) &
                  row.businessMembershipId.equals(membershipId) &
                  row.workDate.equals(workDate),
            ))
            .get();

    lease.ensureCurrent();

    return result;
  }

  Future<List<AttendanceRecord>> findOpenRecords({
    required AccountSessionLease lease,
    required String membershipId,
  }) async {
    lease.ensureCurrent();
    _validateId(membershipId);

    final result =
        await (_database.select(_database.attendanceRecords)
              ..where(
                (row) =>
                    row.ownerUserId.equals(lease.ownerUserId) &
                    row.businessMembershipId.equals(membershipId) &
                    row.checkInApprovalStatus.isNotValue('rejected') &
                    row.checkOutAt.isNull(),
              )
              ..orderBy([
                (row) => OrderingTerm.desc(row.checkInReportedAt),
                (row) => OrderingTerm.desc(row.checkInAt),
              ]))
            .get();

    lease.ensureCurrent();

    return result;
  }

  Future<AttendanceRecord?> findOpenRecordById({
    required AccountSessionLease lease,
    required String membershipId,
    required String id,
  }) async {
    lease.ensureCurrent();
    _validateId(membershipId);
    _validateId(id);

    final record = await _findById(lease, id);
    if (record == null ||
        record.businessMembershipId != membershipId ||
        record.checkInApprovalStatus == 'rejected' ||
        record.checkOutAt != null) {
      return null;
    }

    lease.ensureCurrent();
    return record;
  }

  Future<AttendanceRecord?> _findById(
    AccountSessionLease lease,
    String id,
  ) async {
    lease.ensureCurrent();

    final result =
        await (_database.select(_database.attendanceRecords)..where(
              (row) =>
                  row.id.equals(id) & row.ownerUserId.equals(lease.ownerUserId),
            ))
            .getSingleOrNull();

    lease.ensureCurrent();

    return result;
  }

  Future<AttendanceRecord> persistValidatedCheckIn({
    required AccountSessionLease lease,
    required String id,
    required String membershipId,
    required String locationId,
    required String timezone,
    required String workDate,
    required DateTime reportedAt,
  }) async {
    lease.ensureCurrent();

    _validateId(id);
    _validateId(membershipId);
    _validateId(locationId);
    _validateWorkDate(workDate);

    if (timezone.trim().isEmpty ||
        timezone.trim() != timezone ||
        timezone.length > 64) {
      throw ArgumentError('Invalid timezone snapshot.');
    }

    final now = _storageTime(reportedAt);

    final result = await _database.transaction(() async {
      lease.ensureCurrent();

      final openRecords = await findOpenRecords(
        lease: lease,
        membershipId: membershipId,
      );

      if (openRecords.isNotEmpty) {
        throw StateError('An attendance period is already open.');
      }

      lease.ensureCurrent();

      await _database
          .into(_database.attendanceRecords)
          .insert(
            AttendanceRecordsCompanion.insert(
              id: id,
              ownerUserId: lease.ownerUserId,
              businessMembershipId: membershipId,
              businessLocationId: locationId,
              timezoneAtEvent: timezone,
              workDate: workDate,
              checkInReportedAt: Value(now),
              checkInAt: Value(now),
              checkInSource: 'kiosk',
              checkInTimeTrusted: const Value(true),
              checkInApprovalStatus: const Value(
                AttendanceApprovalStatuses.approved,
              ),
              checkInApprovedByUserId: Value(lease.ownerUserId),
              checkInApprovedAt: Value(now),
              recordedByUserId: Value(lease.ownerUserId),
              requiresReview: const Value(false),
              createdAt: now,
              updatedAt: now,
            ),
          );

      lease.ensureCurrent();

      await _enqueue(
        lease: lease,
        id: id,
        membershipId: membershipId,
        locationId: locationId,
        timezone: timezone,
        workDate: workDate,
        operation: 'check_in',
        reportedAt: now,
      );

      lease.ensureCurrent();

      final saved = await _findById(lease, id);

      if (saved == null) {
        throw StateError('Attendance persistence failed.');
      }

      lease.ensureCurrent();

      return saved;
    });

    lease.ensureCurrent();

    return result;
  }

  Future<AttendanceRecord> persistValidatedCheckOut({
    required AccountSessionLease lease,
    required String id,
    required DateTime reportedAt,
  }) async {
    lease.ensureCurrent();
    _validateId(id);

    final now = _storageTime(reportedAt);

    final result = await _database.transaction(() async {
      lease.ensureCurrent();

      final existing = await _findById(lease, id);

      if (existing == null) {
        throw StateError('Owned attendance record not found.');
      }

      if (existing.checkOutReportedAt != null ||
          existing.checkOutReceivedAt != null ||
          existing.checkOutAt != null ||
          existing.checkOutSource != null) {
        throw StateError('Attendance already checked out.');
      }

      final checkIn = existing.checkInReportedAt ?? existing.checkInAt;

      if (checkIn == null || !now.isAfter(checkIn)) {
        throw StateError('Checkout must follow check-in.');
      }

      lease.ensureCurrent();

      final affected =
          await (_database.update(_database.attendanceRecords)..where(
                (row) =>
                    row.id.equals(id) &
                    row.ownerUserId.equals(lease.ownerUserId) &
                    row.checkOutReportedAt.isNull() &
                    row.checkOutReceivedAt.isNull() &
                    row.checkOutAt.isNull() &
                    row.checkOutSource.isNull(),
              ))
              .write(
                AttendanceRecordsCompanion(
                  checkOutReportedAt: Value(now),
                  checkOutAt: Value(now),
                  checkOutSource: const Value('kiosk'),
                  checkOutTimeTrusted: const Value(true),
                  checkOutApprovalStatus: const Value(
                    AttendanceApprovalStatuses.approved,
                  ),
                  checkOutApprovedByUserId: Value(
                    existing.recordedByUserId ?? lease.ownerUserId,
                  ),
                  checkOutApprovedAt: Value(now),
                  requiresReview: const Value(false),
                  updatedAt: Value(now),
                ),
              );

      if (affected != 1) {
        throw StateError('Checkout could not be saved.');
      }

      lease.ensureCurrent();

      await _enqueue(
        lease: lease,
        id: id,
        membershipId: existing.businessMembershipId,
        locationId: existing.businessLocationId,
        timezone: existing.timezoneAtEvent,
        workDate: existing.workDate,
        operation: 'check_out',
        reportedAt: now,
      );

      lease.ensureCurrent();

      final saved = await _findById(lease, id);

      if (saved == null) {
        throw StateError('Attendance persistence failed.');
      }

      lease.ensureCurrent();

      return saved;
    });

    lease.ensureCurrent();

    return result;
  }

  Future<void> _enqueue({
    required AccountSessionLease lease,
    required String id,
    required String membershipId,
    required String locationId,
    required String timezone,
    required String workDate,
    required String operation,
    required DateTime reportedAt,
  }) async {
    lease.ensureCurrent();

    final operationId = 'attendance:$operation:$id';

    // Internal event envelope, not a finalized Laravel API contract.
    final payload = jsonEncode(<String, Object?>{
      'schema_version': 1,
      'idempotency_key': operationId,
      'client_attendance_id': id,
      'business_membership_id': membershipId,
      'business_location_id': locationId,
      'timezone_at_event': timezone,
      'work_date': workDate,
      'operation': operation,
      'reported_at': reportedAt.toUtc().toIso8601String(),
      'source': 'kiosk',
    });

    // Plain insert prevents replacing an existing queued event.
    await _database
        .into(_database.syncOperations)
        .insert(
          SyncOperationsCompanion.insert(
            id: operationId,
            ownerUserId: Value(lease.ownerUserId),
            entityType: _entityType,
            entityId: id,
            operation: operation,
            payloadJson: payload,
            createdAt: reportedAt,
          ),
        );

    lease.ensureCurrent();
  }
}
