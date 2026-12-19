import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

final class _ValidatedRestorePage {
  const _ValidatedRestorePage(this.events);

  final List<(api.AttendanceRestoreEvent event, String operation)> events;
}

abstract final class AttendanceRestoreStatuses {
  static const inProgress = 'in_progress';
  static const pausedOutbox = 'paused_outbox';
  static const completed = 'completed';
}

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
    this.unlinkedEvents = 0,
    this.deferredForOutbox = false,
  });
  final int inserted;
  final int updated;
  final int unchanged;
  final int pending;
  final int collisions;
  final int unsupportedLegacy;
  final int unlinkedEvents;
  final bool deferredForOutbox;
  bool get hasDeferred =>
      pending + collisions + unsupportedLegacy + unlinkedEvents > 0 ||
      deferredForOutbox;
}

/// Import server history without acknowledging, deleting or rewriting Outbox.
/// Lost-response receipts are reconciled separately in a later phase.
final class AttendanceHistoryLocalDataSource {
  AttendanceHistoryLocalDataSource(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;
  final AppDatabase _db;
  final DateTime Function() _clock;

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

  _ValidatedRestorePage _validateRestorePage({
    required AccountSessionLease lease,
    required String owner,
    required String businessId,
    required api.AttendanceRestorePage page,
    required String? requestedFromWorkDate,
    required String? requestedToWorkDate,
  }) {
    _require(
      page.schemaVersion ==
              api.AttendanceRestorePageSchemaVersionEnum.number1 &&
          page.complete &&
          page.ownerUserId == owner &&
          page.businessId == businessId &&
          page.pageSize >= 1 &&
          page.pageSize <= 100 &&
          page.events.length <= page.pageSize &&
          page.hasMore == (page.nextCursor != null) &&
          page.records.length <= page.pageSize &&
          ((requestedFromWorkDate == null) == (requestedToWorkDate == null)) &&
          page.fromWorkDate == requestedFromWorkDate &&
          page.toWorkDate == requestedToWorkDate,
    );
    final generated = _instant(page.generatedAt)!;
    _require(!generated.isAfter(_clock().toUtc()));
    DateTime? from;
    DateTime? to;
    if (requestedFromWorkDate != null) {
      from = AttendanceWorkCalendar.parseDate(requestedFromWorkDate);
      to = AttendanceWorkCalendar.parseDate(requestedToWorkDate!);
      _require(!to.isBefore(from));
    }

    final eventIds = <String>{};
    final idempotencyKeys = <String>{};
    var previousSequence = 0;
    final linkedRecordIds = <String>{};
    final events = <(api.AttendanceRestoreEvent event, String operation)>[];
    for (final event in page.events) {
      final operation = switch (event.operation) {
        api.AttendanceRestoreEventOperationEnum.checkIn => 'check_in',
        api.AttendanceRestoreEventOperationEnum.checkOut => 'check_out',
        _ => throw StateError('Invalid attendance restore operation.'),
      };
      final day = AttendanceWorkCalendar.parseDate(event.workDate);
      final reported = _instant(event.reportedAt);
      final accepted = _instant(event.acceptedAt);
      _require(
        event.sequence > previousSequence &&
            event.sequence >= 1 &&
            event.acceptedVersion >= 1 &&
            event.serverEventId.length == 36 &&
            event.clientAttendanceId.length == 36 &&
            event.businessMembershipId.length == 36 &&
            event.businessLocationId.length == 36 &&
            (event.serverAttendanceIdAtAccept == null ||
                event.serverAttendanceIdAtAccept!.length == 36) &&
            (event.attendanceRecordId == null ||
                event.attendanceRecordId!.length == 36) &&
            event.idempotencyKey ==
                'attendance:$operation:${event.clientAttendanceId}' &&
            event.source_ == api.AttendanceRestoreEventSource_Enum.kiosk &&
            event.timezoneAtEvent.isNotEmpty &&
            event.timezoneAtEvent.trim() == event.timezoneAtEvent &&
            event.timezoneAtEvent.length <= 64 &&
            RegExp(r'^[0-9a-f]{64}$').hasMatch(event.payloadSha256) &&
            reported != null &&
            accepted != null &&
            (from == null || (!day.isBefore(from) && !day.isAfter(to!))) &&
            eventIds.add(event.serverEventId) &&
            idempotencyKeys.add(event.idempotencyKey),
      );
      if (event.attendanceRecordId != null) {
        linkedRecordIds.add(event.attendanceRecordId!);
      }
      if (event.serverAttendanceIdAtAccept != null &&
          event.attendanceRecordId != null) {
        _require(event.serverAttendanceIdAtAccept == event.attendanceRecordId);
      }
      previousSequence = event.sequence;
      events.add((event, operation));
    }

    final recordIds = <String>{};
    for (final record in page.records) {
      _id(record.serverAttendanceId);
      _id(record.businessMembershipId);
      _id(record.businessLocationId);
      final day = AttendanceWorkCalendar.parseDate(record.workDate);
      _require(
        record.version >= 1 &&
            recordIds.add(record.serverAttendanceId) &&
            (from == null || (!day.isBefore(from) && !day.isAfter(to!))),
      );
    }
    _require(linkedRecordIds.every(recordIds.contains));
    lease.ensureCurrent();

    return _ValidatedRestorePage(events);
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

  Future<List<AttendanceRecord>> _findLocalRecordMatches({
    required AccountSessionLease lease,
    required Set<String> identifiers,
    required String membershipId,
    required String locationId,
    required String workDate,
    required DateTime? checkInReportedAt,
  }) async {
    lease.ensureCurrent();
    final identified =
        await (_db.select(_db.attendanceRecords)..where(
              (row) =>
                  row.id.isIn(identifiers) |
                  row.serverAttendanceId.isIn(identifiers),
            ))
            .get();
    lease.ensureCurrent();
    if (identified.isNotEmpty || checkInReportedAt == null) {
      return identified;
    }

    final legacyEvidence =
        await (_db.select(_db.attendanceRecords)..where(
              (row) =>
                  row.businessMembershipId.equals(membershipId) &
                  row.businessLocationId.equals(locationId) &
                  row.workDate.equals(workDate) &
                  row.checkInReportedAt.equals(checkInReportedAt),
            ))
            .get();
    lease.ensureCurrent();
    return legacyEvidence;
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
    for (final r in history.records) {
      _id(r.serverAttendanceId);
      _id(r.businessMembershipId);
      _id(r.businessLocationId);
      final day = AttendanceWorkCalendar.parseDate(r.workDate);
      _require(
        !day.isBefore(from) &&
            !day.isAfter(to) &&
            r.version >= 1 &&
            ids.add(r.serverAttendanceId),
      );
      if (r.timezoneAtEvent != null) {
        _require(
          r.timezoneAtEvent!.length <= 64 &&
              r.timezoneAtEvent!.isNotEmpty &&
              r.timezoneAtEvent!.trim() == r.timezoneAtEvent,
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
        final matchingClientIds = r.receipts
            .map((receipt) => receipt.clientAttendanceId)
            .toSet();
        final localIdentifiers = {r.serverAttendanceId, ...matchingClientIds};
        final matches = await _findLocalRecordMatches(
          lease: lease,
          identifiers: localIdentifiers,
          membershipId: r.businessMembershipId,
          locationId: r.businessLocationId,
          workDate: r.workDate,
          checkInReportedAt: _instant(r.checkInReportedAt),
        );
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

  Future<AttendanceRestoreProgressRecord?> fullRestoreProgress({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    lease.ensureCurrent();
    _id(businessId);
    final progress =
        await (_db.select(_db.attendanceRestoreProgressRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();
    return progress;
  }

  Future<bool> hasLocalAttendanceForBusiness({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    lease.ensureCurrent();
    _id(businessId);
    final result = await _db
        .customSelect(
          '''
          SELECT COUNT(*) AS count
          FROM attendance_records record
          WHERE record.owner_user_id = ?
            AND (
              EXISTS (
                SELECT 1
                FROM business_membership_cache_records membership
                WHERE membership.owner_user_id = record.owner_user_id
                  AND membership.business_id = ?
                  AND membership.business_membership_id = record.business_membership_id
              )
              OR EXISTS (
                SELECT 1
                FROM business_location_cache_records location
                WHERE location.owner_user_id = record.owner_user_id
                  AND location.business_id = ?
                  AND location.location_id = record.business_location_id
              )
              OR EXISTS (
                SELECT 1
                FROM attendance_restore_events event
                WHERE event.owner_user_id = record.owner_user_id
                  AND event.business_id = ?
                  AND (
                    event.attendance_record_id = record.id
                    OR event.server_attendance_id_at_accept = record.server_attendance_id
                  )
              )
            )
          ''',
          variables: [
            Variable.withString(lease.ownerUserId),
            Variable.withString(businessId),
            Variable.withString(businessId),
            Variable.withString(businessId),
          ],
          readsFrom: {
            _db.attendanceRecords,
            _db.businessMembershipCacheRecords,
            _db.businessLocationCacheRecords,
            _db.attendanceRestoreEvents,
          },
        )
        .getSingle();
    lease.ensureCurrent();
    if (result.read<int>('count') > 0) return true;
    final restoredEvents = await _db
        .customSelect(
          '''
          SELECT COUNT(*) AS count
          FROM attendance_restore_events
          WHERE owner_user_id = ? AND business_id = ?
          ''',
          variables: [
            Variable.withString(lease.ownerUserId),
            Variable.withString(businessId),
          ],
          readsFrom: {_db.attendanceRestoreEvents},
        )
        .getSingle();
    lease.ensureCurrent();
    return restoredEvents.read<int>('count') > 0;
  }

  Future<bool> hasPendingAttendanceOutbox({
    required AccountSessionLease lease,
  }) async {
    lease.ensureCurrent();
    final result = await _db
        .customSelect(
          '''
          SELECT COUNT(*) AS count
          FROM sync_operations operation
          WHERE operation.owner_user_id = ?
            AND operation.entity_type = 'attendance'
          ''',
          variables: [Variable.withString(lease.ownerUserId)],
          readsFrom: {_db.syncOperations},
        )
        .getSingle();
    lease.ensureCurrent();
    return result.read<int>('count') > 0;
  }

  Future<AttendanceRestoreProgressRecord> beginFullRestore({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    lease.ensureCurrent();
    _id(businessId);
    await _db.transaction(() async {
      lease.ensureCurrent();
      await _db
          .into(_db.attendanceRestoreProgressRecords)
          .insertOnConflictUpdate(
            AttendanceRestoreProgressRecordsCompanion.insert(
              ownerUserId: lease.ownerUserId,
              businessId: businessId,
              status: AttendanceRestoreStatuses.inProgress,
              nextCursor: const Value(null),
              pagesImported: const Value(0),
              eventsImported: const Value(0),
              pendingRecords: const Value(0),
              collisions: const Value(0),
              unsupportedLegacy: const Value(0),
              unlinkedEvents: const Value(0),
              updatedAt: _clock().toUtc(),
            ),
          );
      lease.ensureCurrent();
    });
    final progress = await fullRestoreProgress(
      lease: lease,
      businessId: businessId,
    );
    if (progress == null) {
      throw StateError('Attendance restore progress was not persisted.');
    }
    return progress;
  }

  Future<AttendanceRestoreProgressRecord?> pauseFullRestoreForOutbox({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    lease.ensureCurrent();
    await _db.transaction(() async {
      lease.ensureCurrent();
      final current =
          await (_db.select(_db.attendanceRestoreProgressRecords)..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.businessId.equals(businessId) &
                    (t.status.equals(AttendanceRestoreStatuses.inProgress) |
                        t.status.equals(
                          AttendanceRestoreStatuses.pausedOutbox,
                        )),
              ))
              .getSingleOrNull();
      if (current != null) {
        await (_db.update(_db.attendanceRestoreProgressRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .write(
              AttendanceRestoreProgressRecordsCompanion(
                status: const Value(AttendanceRestoreStatuses.pausedOutbox),
                updatedAt: Value(_clock().toUtc()),
              ),
            );
      }
      lease.ensureCurrent();
    });
    return fullRestoreProgress(lease: lease, businessId: businessId);
  }

  Future<AttendanceHistoryImportResult> importFullRestorePage({
    required AccountSessionLease lease,
    required String businessId,
    required api.AttendanceRestorePage page,
    required String? expectedCursor,
  }) async {
    lease.ensureCurrent();
    final owner = lease.ownerUserId;
    _id(owner);
    _id(businessId);
    final validated = _validateRestorePage(
      lease: lease,
      owner: owner,
      businessId: businessId,
      page: page,
      requestedFromWorkDate: null,
      requestedToWorkDate: null,
    );

    return _db.transaction(() async {
      lease.ensureCurrent();
      final progress =
          await (_db.select(_db.attendanceRestoreProgressRecords)..where(
                (t) =>
                    t.ownerUserId.equals(owner) &
                    t.businessId.equals(businessId),
              ))
              .getSingleOrNull();
      lease.ensureCurrent();
      _require(
        progress != null &&
            progress.status != AttendanceRestoreStatuses.completed &&
            progress.nextCursor == expectedCursor,
      );

      final pendingOutbox = await hasPendingAttendanceOutbox(lease: lease);
      lease.ensureCurrent();
      if (pendingOutbox) {
        await (_db.update(_db.attendanceRestoreProgressRecords)..where(
              (t) =>
                  t.ownerUserId.equals(owner) & t.businessId.equals(businessId),
            ))
            .write(
              AttendanceRestoreProgressRecordsCompanion(
                status: const Value(AttendanceRestoreStatuses.pausedOutbox),
                updatedAt: Value(_clock().toUtc()),
              ),
            );
        return const AttendanceHistoryImportResult(
          inserted: 0,
          updated: 0,
          unchanged: 0,
          pending: 0,
          collisions: 0,
          unsupportedLegacy: 0,
          deferredForOutbox: true,
        );
      }

      var inserted = 0;
      var unchanged = 0;
      var pending = 0;
      var collisions = 0;
      var legacy = 0;
      for (final (event, operation) in validated.events) {
        lease.ensureCurrent();
        final existing =
            await (_db.select(_db.attendanceRestoreEvents)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessId.equals(businessId) &
                      t.serverEventId.equals(event.serverEventId),
                ))
                .getSingleOrNull();
        lease.ensureCurrent();
        if (existing != null) {
          _require(
            existing.sequence == event.sequence &&
                existing.idempotencyKey == event.idempotencyKey &&
                existing.clientAttendanceId == event.clientAttendanceId &&
                existing.businessMembershipId == event.businessMembershipId &&
                existing.businessLocationId == event.businessLocationId &&
                existing.timezoneAtEvent == event.timezoneAtEvent &&
                existing.workDate == event.workDate &&
                existing.operation == operation &&
                existing.reportedAt.toUtc() ==
                    _instant(event.reportedAt)!.toUtc() &&
                existing.source == 'kiosk' &&
                existing.payloadSha256 == event.payloadSha256 &&
                existing.acceptedVersion == event.acceptedVersion &&
                existing.acceptedAt.toUtc() ==
                    _instant(event.acceptedAt)!.toUtc() &&
                existing.serverAttendanceIdAtAccept ==
                    event.serverAttendanceIdAtAccept &&
                (existing.attendanceRecordId == null ||
                    event.attendanceRecordId == null ||
                    existing.attendanceRecordId == event.attendanceRecordId),
          );
          if (existing.attendanceRecordId == null &&
              event.attendanceRecordId != null) {
            await (_db.update(_db.attendanceRestoreEvents)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessId.equals(businessId) &
                      t.serverEventId.equals(event.serverEventId),
                ))
                .write(
                  AttendanceRestoreEventsCompanion(
                    attendanceRecordId: Value(event.attendanceRecordId),
                  ),
                );
          }
          unchanged++;
          continue;
        }

        await _db
            .into(_db.attendanceRestoreEvents)
            .insert(
              AttendanceRestoreEventsCompanion.insert(
                ownerUserId: owner,
                businessId: businessId,
                serverEventId: event.serverEventId,
                sequence: event.sequence,
                idempotencyKey: event.idempotencyKey,
                clientAttendanceId: event.clientAttendanceId,
                businessMembershipId: event.businessMembershipId,
                businessLocationId: event.businessLocationId,
                timezoneAtEvent: event.timezoneAtEvent,
                workDate: event.workDate,
                operation: operation,
                reportedAt: _instant(event.reportedAt)!,
                source: 'kiosk',
                payloadSha256: event.payloadSha256,
                acceptedVersion: event.acceptedVersion,
                acceptedAt: _instant(event.acceptedAt)!,
                serverAttendanceIdAtAccept: Value(
                  event.serverAttendanceIdAtAccept,
                ),
                attendanceRecordId: Value(event.attendanceRecordId),
              ),
            );
        inserted++;
      }

      for (final record in page.records) {
        lease.ensureCurrent();
        final knownMemberships =
            await (_db.select(_db.businessMembershipCacheRecords)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessMembershipId.equals(
                        record.businessMembershipId,
                      ),
                ))
                .get();
        lease.ensureCurrent();
        _require(knownMemberships.every((m) => m.businessId == businessId));
        final knownLocations =
            await (_db.select(_db.businessLocationCacheRecords)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.locationId.equals(record.businessLocationId),
                ))
                .get();
        lease.ensureCurrent();
        _require(knownLocations.every((l) => l.businessId == businessId));

        final matchingClientIds = record.receipts
            .map((receipt) => receipt.clientAttendanceId)
            .toSet();
        final localIdentifiers = {
          record.serverAttendanceId,
          ...matchingClientIds,
        };
        final matches = await _findLocalRecordMatches(
          lease: lease,
          identifiers: localIdentifiers,
          membershipId: record.businessMembershipId,
          locationId: record.businessLocationId,
          workDate: record.workDate,
          checkInReportedAt: _instant(record.checkInReportedAt),
        );
        if (matches.length > 1 ||
            matches.any((row) => row.ownerUserId != owner)) {
          collisions++;
          continue;
        }
        if (matches.isNotEmpty) {
          final existing = matches.single;
          if (existing.businessMembershipId != record.businessMembershipId ||
              existing.workDate != record.workDate ||
              existing.businessLocationId != record.businessLocationId) {
            collisions++;
            continue;
          }
          if (existing.serverAttendanceId == record.serverAttendanceId) {
            unchanged++;
          } else if (existing.serverAttendanceId == null) {
            pending++;
          } else {
            collisions++;
          }
          continue;
        }

        if (record.timezoneAtEvent == null ||
            record.createdAt == null ||
            record.updatedAt == null) {
          legacy++;
          continue;
        }
        final operations =
            await (_db.select(_db.syncOperations)..where(
                  (t) =>
                      t.entityType.equals('attendance') &
                      t.entityId.equals(record.serverAttendanceId),
                ))
                .get();
        lease.ensureCurrent();
        if (operations.isNotEmpty) {
          pending++;
          continue;
        }
        await _db
            .into(_db.attendanceRecords)
            .insert(_row(record, owner, record.serverAttendanceId));
        inserted++;
      }

      final unlinkedEvents = validated.events
          .where((row) => row.$1.attendanceRecordId == null)
          .length;
      lease.ensureCurrent();
      await (_db.update(_db.attendanceRestoreProgressRecords)..where(
            (t) =>
                t.ownerUserId.equals(owner) & t.businessId.equals(businessId),
          ))
          .write(
            AttendanceRestoreProgressRecordsCompanion(
              status: Value(
                page.hasMore
                    ? AttendanceRestoreStatuses.inProgress
                    : AttendanceRestoreStatuses.completed,
              ),
              nextCursor: Value(page.nextCursor),
              pagesImported: Value(progress!.pagesImported + 1),
              eventsImported: Value(
                progress.eventsImported + page.events.length,
              ),
              pendingRecords: Value(progress.pendingRecords + pending),
              collisions: Value(progress.collisions + collisions),
              unsupportedLegacy: Value(progress.unsupportedLegacy + legacy),
              unlinkedEvents: Value(progress.unlinkedEvents + unlinkedEvents),
              updatedAt: Value(_clock().toUtc()),
            ),
          );
      lease.ensureCurrent();

      return AttendanceHistoryImportResult(
        inserted: inserted,
        updated: 0,
        unchanged: unchanged,
        pending: pending,
        collisions: collisions,
        unsupportedLegacy: legacy,
        unlinkedEvents: unlinkedEvents,
      );
    });
  }

  Future<AttendanceHistoryImportResult> importRestorePage({
    required AccountSessionLease lease,
    required String businessId,
    required api.AttendanceRestorePage page,
    String? requestedFromWorkDate,
    String? requestedToWorkDate,
  }) async {
    lease.ensureCurrent();
    final owner = lease.ownerUserId;
    _id(owner);
    _id(businessId);
    final validated = _validateRestorePage(
      lease: lease,
      owner: owner,
      businessId: businessId,
      page: page,
      requestedFromWorkDate: requestedFromWorkDate,
      requestedToWorkDate: requestedToWorkDate,
    );
    final localEvents = validated.events;

    await _db.transaction(() async {
      lease.ensureCurrent();
      for (final (event, operation) in localEvents) {
        final existing =
            await (_db.select(_db.attendanceRestoreEvents)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessId.equals(businessId) &
                      t.serverEventId.equals(event.serverEventId),
                ))
                .getSingleOrNull();
        lease.ensureCurrent();
        if (existing != null) {
          _require(
            existing.sequence == event.sequence &&
                existing.idempotencyKey == event.idempotencyKey &&
                existing.clientAttendanceId == event.clientAttendanceId &&
                existing.businessMembershipId == event.businessMembershipId &&
                existing.businessLocationId == event.businessLocationId &&
                existing.timezoneAtEvent == event.timezoneAtEvent &&
                existing.workDate == event.workDate &&
                existing.operation == operation &&
                existing.reportedAt.toUtc() ==
                    _instant(event.reportedAt)!.toUtc() &&
                existing.source == 'kiosk' &&
                existing.payloadSha256 == event.payloadSha256 &&
                existing.acceptedVersion == event.acceptedVersion &&
                existing.acceptedAt.toUtc() ==
                    _instant(event.acceptedAt)!.toUtc() &&
                existing.serverAttendanceIdAtAccept ==
                    event.serverAttendanceIdAtAccept &&
                (existing.attendanceRecordId == null ||
                    existing.attendanceRecordId == event.attendanceRecordId),
          );
          if (existing.attendanceRecordId == null &&
              event.attendanceRecordId != null) {
            await (_db.update(_db.attendanceRestoreEvents)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.businessId.equals(businessId) &
                      t.serverEventId.equals(event.serverEventId),
                ))
                .write(
                  AttendanceRestoreEventsCompanion(
                    attendanceRecordId: Value(event.attendanceRecordId),
                  ),
                );
          }
          continue;
        }
        await _db
            .into(_db.attendanceRestoreEvents)
            .insert(
              AttendanceRestoreEventsCompanion.insert(
                ownerUserId: owner,
                businessId: businessId,
                serverEventId: event.serverEventId,
                sequence: event.sequence,
                idempotencyKey: event.idempotencyKey,
                clientAttendanceId: event.clientAttendanceId,
                businessMembershipId: event.businessMembershipId,
                businessLocationId: event.businessLocationId,
                timezoneAtEvent: event.timezoneAtEvent,
                workDate: event.workDate,
                operation: operation,
                reportedAt: _instant(event.reportedAt)!,
                source: 'kiosk',
                payloadSha256: event.payloadSha256,
                acceptedVersion: event.acceptedVersion,
                acceptedAt: _instant(event.acceptedAt)!,
                serverAttendanceIdAtAccept: Value(
                  event.serverAttendanceIdAtAccept,
                ),
                attendanceRecordId: Value(event.attendanceRecordId),
              ),
            );
        lease.ensureCurrent();
      }
    });
    lease.ensureCurrent();

    var inserted = 0;
    var updated = 0;
    var unchanged = 0;
    var pending = 0;
    var collisions = 0;
    var unsupportedLegacy = 0;
    final sortedRecords = page.records.toList()
      ..sort((a, b) => a.workDate.compareTo(b.workDate));
    var start = 0;
    while (start < sortedRecords.length) {
      var end = start + 1;
      final rangeStart = AttendanceWorkCalendar.parseDate(
        sortedRecords[start].workDate,
      );
      while (end < sortedRecords.length &&
          AttendanceWorkCalendar.parseDate(
                sortedRecords[end].workDate,
              ).difference(rangeStart).inDays <=
              30) {
        end++;
      }
      final chunk = sortedRecords.sublist(start, end);
      final history = api.AttendanceHistory(
        (b) => b
          ..schemaVersion = api.AttendanceHistorySchemaVersionEnum.number1
          ..complete = true
          ..businessId = businessId
          ..ownerUserId = owner
          ..generatedAt = page.generatedAt
          ..recordCount = chunk.length
          ..records.replace(chunk)
          ..fromWorkDate = chunk.first.workDate
          ..toWorkDate = chunk.last.workDate,
      );
      final result = await importHistory(
        lease: lease,
        businessId: businessId,
        fromWorkDate: chunk.first.workDate,
        toWorkDate: chunk.last.workDate,
        history: history,
      );
      inserted += result.inserted;
      updated += result.updated;
      unchanged += result.unchanged;
      pending += result.pending;
      collisions += result.collisions;
      unsupportedLegacy += result.unsupportedLegacy;
      start = end;
      lease.ensureCurrent();
    }

    return AttendanceHistoryImportResult(
      inserted: inserted,
      updated: updated,
      unchanged: unchanged,
      pending: pending,
      collisions: collisions,
      unsupportedLegacy: unsupportedLegacy,
      unlinkedEvents: localEvents
          .where((row) => row.$1.attendanceRecordId == null)
          .length,
    );
  }
}
