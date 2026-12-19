import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Deferred rows are not acknowledgements. The caller must surface them and
/// reconcile again; a complete server response is not a complete local import.
final class AttendanceHistoryImportResult {
  const AttendanceHistoryImportResult({
    required this.inserted,
    required this.updated,
    required this.unchanged,
    required this.pending,
    required this.collisions,
    required this.unsupportedLegacy,
  });
  final int inserted;
  final int updated;
  final int unchanged;
  final int pending;
  final int collisions;
  final int unsupportedLegacy;
  bool get hasDeferred => pending + collisions + unsupportedLegacy > 0;
}

/// Import server history without acknowledging, deleting or rewriting Outbox.
/// Lost-response receipts are reconciled separately in a later phase.
final class AttendanceHistoryLocalDataSource {
  AttendanceHistoryLocalDataSource(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
  }
  final AppDatabase _db;
  final DateTime Function() _clock;
  static bool _tzReady = false;

  void _require(bool condition) {
    if (!condition) throw StateError('Invalid attendance history.');
  }

  void _id(String? value) {
    _require(
      value != null &&
          RegExp(
                r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
              ).firstMatch(value)?.group(0) ==
              value,
    );
  }

  DateTime? _instant(String? value) {
    if (value == null) return null;
    _require(
      RegExp(
            r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$',
          ).firstMatch(value)?.group(0) ==
          value,
    );
    AttendanceWorkCalendar.parseDate(value.substring(0, 10));
    AttendanceWorkCalendar.parseTime(value.substring(11, 19));
    return DateTime.parse(value).toUtc();
  }

  AttendanceRecordsCompanion _row(
    api.AttendanceHistoryRecord r,
    String owner,
    String localId,
  ) {
    final created = _instant(r.createdAt)!;
    final updated = _instant(r.updatedAt)!;
    _require(!updated.isBefore(created));
    for (final user in [
      r.recordedByUserId,
      r.checkInApprovedByUserId,
      r.checkOutApprovedByUserId,
      r.correctedByUserId,
    ]) {
      if (user != null) _id(user);
    }
    return AttendanceRecordsCompanion.insert(
      id: localId,
      ownerUserId: owner,
      serverAttendanceId: Value(r.serverAttendanceId),
      businessMembershipId: r.businessMembershipId,
      businessLocationId: r.businessLocationId,
      timezoneAtEvent: r.timezoneAtEvent!,
      workDate: r.workDate,
      checkInReportedAt: Value(_instant(r.checkInReportedAt)),
      checkInReceivedAt: Value(_instant(r.checkInReceivedAt)),
      checkInAt: Value(_instant(r.checkInAt)),
      checkInSource: r.checkInSource.name,
      checkInTimeTrusted: Value(r.checkInTimeTrusted),
      checkInApprovalStatus: Value(r.checkInApprovalStatus.name),
      checkInApprovedByUserId: Value(r.checkInApprovedByUserId),
      checkInApprovedAt: Value(_instant(r.checkInApprovedAt)),
      checkInApprovalReason: Value(r.checkInApprovalReason),
      checkOutReportedAt: Value(_instant(r.checkOutReportedAt)),
      checkOutReceivedAt: Value(_instant(r.checkOutReceivedAt)),
      checkOutAt: Value(_instant(r.checkOutAt)),
      checkOutSource: Value(r.checkOutSource?.name),
      checkOutTimeTrusted: Value(r.checkOutTimeTrusted),
      checkOutApprovalStatus: Value(r.checkOutApprovalStatus.name),
      checkOutApprovedByUserId: Value(r.checkOutApprovedByUserId),
      checkOutApprovedAt: Value(_instant(r.checkOutApprovedAt)),
      checkOutApprovalReason: Value(r.checkOutApprovalReason),
      recordedByUserId: Value(r.recordedByUserId),
      notes: Value(r.notes),
      correctedByUserId: Value(r.correctedByUserId),
      correctionReason: Value(r.correctionReason),
      correctedAt: Value(_instant(r.correctedAt)),
      requiresReview: Value(r.requiresReview),
      version: Value(r.version),
      createdAt: created,
      updatedAt: updated,
    );
  }

  AttendanceRecordsCompanion _preserveLocalApprovals({
    required AttendanceRecordsCompanion incoming,
    required AttendanceRecord local,
  }) {
    final preserveCheckIn =
        local.checkInApprovalStatus == AttendanceApprovalStatuses.approved;
    final preserveCheckOut =
        local.checkOutSource != null &&
        local.checkOutApprovalStatus == AttendanceApprovalStatuses.approved;
    if (!preserveCheckIn && !preserveCheckOut) return incoming;

    return incoming.copyWith(
      checkInAt: preserveCheckIn ? Value(local.checkInAt) : incoming.checkInAt,
      checkInTimeTrusted: preserveCheckIn
          ? Value(local.checkInTimeTrusted)
          : incoming.checkInTimeTrusted,
      checkInApprovalStatus: preserveCheckIn
          ? Value(local.checkInApprovalStatus)
          : incoming.checkInApprovalStatus,
      checkInApprovedByUserId: preserveCheckIn
          ? Value(local.checkInApprovedByUserId)
          : incoming.checkInApprovedByUserId,
      checkInApprovedAt: preserveCheckIn
          ? Value(local.checkInApprovedAt)
          : incoming.checkInApprovedAt,
      checkInApprovalReason: preserveCheckIn
          ? Value(local.checkInApprovalReason)
          : incoming.checkInApprovalReason,
      checkOutAt: preserveCheckOut
          ? Value(local.checkOutAt)
          : incoming.checkOutAt,
      checkOutTimeTrusted: preserveCheckOut
          ? Value(local.checkOutTimeTrusted)
          : incoming.checkOutTimeTrusted,
      checkOutApprovalStatus: preserveCheckOut
          ? Value(local.checkOutApprovalStatus)
          : incoming.checkOutApprovalStatus,
      checkOutApprovedByUserId: preserveCheckOut
          ? Value(local.checkOutApprovedByUserId)
          : incoming.checkOutApprovedByUserId,
      checkOutApprovedAt: preserveCheckOut
          ? Value(local.checkOutApprovedAt)
          : incoming.checkOutApprovedAt,
      checkOutApprovalReason: preserveCheckOut
          ? Value(local.checkOutApprovalReason)
          : incoming.checkOutApprovalReason,
      requiresReview: local.requiresReview
          ? incoming.requiresReview
          : const Value(false),
    );
  }

  Future<AttendanceHistoryImportResult> importHistory({
    required AccountSessionLease lease,
    required String businessId,
    required String fromWorkDate,
    required String toWorkDate,
    required api.AttendanceHistory history,
  }) async {
    lease.ensureCurrent();
    final owner = lease.ownerUserId;
    _id(owner);
    _id(businessId);
    final from = AttendanceWorkCalendar.parseDate(fromWorkDate);
    final to = AttendanceWorkCalendar.parseDate(toWorkDate);
    _require(!to.isBefore(from) && to.difference(from).inDays <= 30);
    _require(
      history.schemaVersion == api.AttendanceHistorySchemaVersionEnum.number1 &&
          history.complete &&
          history.ownerUserId == owner &&
          history.businessId == businessId &&
          history.fromWorkDate == fromWorkDate &&
          history.toWorkDate == toWorkDate &&
          history.recordCount == history.records.length &&
          history.recordCount <= 5000,
    );
    final generated = _instant(history.generatedAt)!;
    _require(!generated.isAfter(_clock().toUtc()));
    final ids = <String>{};
    final days = <String>{};
    for (final r in history.records) {
      _id(r.serverAttendanceId);
      _id(r.businessMembershipId);
      _id(r.businessLocationId);
      final day = AttendanceWorkCalendar.parseDate(r.workDate);
      _require(
        !day.isBefore(from) &&
            !day.isAfter(to) &&
            r.version >= 1 &&
            ids.add(r.serverAttendanceId) &&
            days.add('${r.businessMembershipId}/${r.workDate}'),
      );
      if (r.timezoneAtEvent != null) {
        _require(
          r.timezoneAtEvent!.length <= 64 &&
              tz.timeZoneDatabase.locations.containsKey(r.timezoneAtEvent),
        );
      }
    }
    final result = await _db.transaction(() async {
      lease.ensureCurrent();
      var inserted = 0,
          updated = 0,
          unchanged = 0,
          pending = 0,
          collisions = 0,
          legacy = 0;
      for (final r in history.records) {
        lease.ensureCurrent();
        // Former employees and historical locations may be absent from current cache.
        // But never accept a record contradicting a known business scope.
        final known =
            await (_db.select(_db.businessMembershipCacheRecords)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessMembershipId.equals(r.businessMembershipId),
                ))
                .get();
        lease.ensureCurrent();
        _require(known.every((m) => m.businessId == businessId));
        final locations =
            await (_db.select(_db.businessLocationCacheRecords)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.locationId.equals(r.businessLocationId),
                ))
                .get();
        lease.ensureCurrent();
        _require(locations.every((l) => l.businessId == businessId));
        final matches =
            await (_db.select(_db.attendanceRecords)..where(
                  (t) =>
                      t.id.equals(r.serverAttendanceId) |
                      t.serverAttendanceId.equals(r.serverAttendanceId) |
                      (t.businessMembershipId.equals(r.businessMembershipId) &
                          t.workDate.equals(r.workDate)),
                ))
                .get();
        lease.ensureCurrent();
        if (matches.length > 1 || matches.any((m) => m.ownerUserId != owner)) {
          collisions++;
          continue;
        }
        final old = matches.isEmpty ? null : matches.single;
        if (old != null &&
            (old.businessMembershipId != r.businessMembershipId ||
                old.workDate != r.workDate ||
                old.businessLocationId != r.businessLocationId)) {
          collisions++;
          continue;
        }
        if (old != null && old.serverAttendanceId == null) {
          pending++;
          continue;
        }
        if (old != null && old.serverAttendanceId != r.serverAttendanceId) {
          collisions++;
          continue;
        }
        final localId = old?.id ?? r.serverAttendanceId;
        final operations =
            await (_db.select(_db.syncOperations)..where(
                  (t) =>
                      t.entityType.equals('attendance') &
                      t.entityId.equals(localId),
                ))
                .get();
        lease.ensureCurrent();
        // Even permanent failures must be preserved for explicit reconciliation.
        if (operations.isNotEmpty) {
          pending++;
          continue;
        }
        if (r.timezoneAtEvent == null ||
            r.createdAt == null ||
            r.updatedAt == null) {
          legacy++;
          continue;
        }
        if (old != null && old.version >= r.version) {
          unchanged++;
          continue;
        }
        var row = _row(r, owner, localId);
        if (old != null) {
          row = _preserveLocalApprovals(incoming: row, local: old);
        }
        lease.ensureCurrent();
        if (old == null) {
          await _db.into(_db.attendanceRecords).insert(row);
          inserted++;
        } else {
          // Normal UPDATE preserves database evidence/correction triggers.
          final changed =
              await (_db.update(_db.attendanceRecords)..where(
                    (t) =>
                        t.id.equals(localId) &
                        t.ownerUserId.equals(owner) &
                        t.version.equals(old.version),
                  ))
                  .write(row);
          _require(changed == 1);
          updated++;
        }
        lease.ensureCurrent();
      }
      lease.ensureCurrent();
      return AttendanceHistoryImportResult(
        inserted: inserted,
        updated: updated,
        unchanged: unchanged,
        pending: pending,
        collisions: collisions,
        unsupportedLegacy: legacy,
      );
    });
    lease.ensureCurrent();
    return result;
  }
}
