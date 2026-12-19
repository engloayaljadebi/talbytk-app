import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_support.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// A sanitized transport failure. Never include request headers or response bodies.
final class AttendanceReadFailure implements Exception {
  const AttendanceReadFailure(this.statusCode);
  final int? statusCode;

  @override
  String toString() =>
      'Attendance read failed (HTTP ${statusCode ?? "unknown"}).';
}

/// Read-only transport using the existing authenticated Dio and generated SDK.
/// No persistence, retry, PIN storage or background scheduling in this layer.
final class AttendanceRemoteDataSource {
  AttendanceRemoteDataSource(this._client);

  final GeneratedApiClient _client;

  Future<T> _read<T>(
    AccountSessionLease lease,
    Future<Response<T>> Function(Map<String, dynamic> auth) request,
  ) {
    return AttendanceRemoteSupport.executeSessionFenced<T>(
      client: _client,
      lease: lease,
      request: request,
      onFailure: (statusCode, _) => throw AttendanceReadFailure(statusCode),
    );
  }

  void _scope(
    AccountSessionLease lease,
    String businessId,
    String responseOwner,
    String responseBusiness,
    bool complete,
  ) {
    lease.ensureCurrent();
    if (!complete ||
        responseOwner != lease.ownerUserId ||
        responseBusiness != businessId) {
      throw StateError('Invalid attendance response scope or completeness.');
    }
  }

  Future<AttendanceSnapshot> fetchSnapshot({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    AttendanceRemoteSupport.requireUuid(
      businessId,
      label: 'business identifier',
    );
    final result = await _read<AttendanceSnapshot>(
      lease,
      (auth) => _client.client.getAttendanceReadApi().attendanceSnapshot(
        business: businessId,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _scope(
      lease,
      businessId,
      result.ownerUserId,
      result.businessId,
      result.complete,
    );
    if (result.schemaVersion != AttendanceSnapshotSchemaVersionEnum.number1 ||
        result.location.businessId != businessId) {
      throw StateError('Invalid attendance snapshot contract.');
    }
    final members = <String>{};
    var actorCount = 0;
    for (final member in result.memberships) {
      if (member.businessId != businessId ||
          !members.add(member.businessMembershipId)) {
        throw StateError('Invalid snapshot membership scope.');
      }
      if (member.userId == lease.ownerUserId) {
        actorCount++;
        if (member.businessMembershipId != result.actorMembershipId ||
            !member.roleCodes.any(
              (role) => role == 'owner' || role == 'manager',
            )) {
          throw StateError('Invalid snapshot actor.');
        }
      }
    }
    if (actorCount != 1) {
      throw StateError('Missing or ambiguous snapshot actor.');
    }
    final schedules = <String>{};
    for (final row in result.schedules) {
      if (!members.contains(row.businessMembershipId) ||
          row.businessLocationId != result.location.id ||
          !schedules.add(row.id)) {
        throw StateError('Invalid snapshot schedule scope.');
      }
    }
    final leaves = <String>{};
    for (final row in result.leaves) {
      if (!members.contains(row.businessMembershipId) || !leaves.add(row.id)) {
        throw StateError('Invalid snapshot leave scope.');
      }
    }
    lease.ensureCurrent();
    return result;
  }

  Future<AttendanceHistory> fetchHistory({
    required AccountSessionLease lease,
    required String businessId,
    required String fromWorkDate,
    required String toWorkDate,
  }) async {
    AttendanceRemoteSupport.requireUuid(
      businessId,
      label: 'business identifier',
    );
    final from = AttendanceRemoteSupport.parseWorkDate(fromWorkDate);
    final to = AttendanceRemoteSupport.parseWorkDate(toWorkDate);
    AttendanceRemoteSupport.requireDateRangeWithin31Days(
      fromWorkDate,
      toWorkDate,
    );
    final result = await _read<AttendanceHistory>(
      lease,
      (auth) => _client.client.getAttendanceReadApi().attendanceHistory(
        business: businessId,
        fromWorkDate: fromWorkDate,
        toWorkDate: toWorkDate,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _scope(
      lease,
      businessId,
      result.ownerUserId,
      result.businessId,
      result.complete,
    );
    if (result.schemaVersion != AttendanceHistorySchemaVersionEnum.number1 ||
        result.fromWorkDate != fromWorkDate ||
        result.toWorkDate != toWorkDate ||
        result.recordCount != result.records.length ||
        result.recordCount > 5000) {
      throw StateError('Invalid attendance history contract.');
    }
    final ids = <String>{};
    final memberDates = <String>{};
    for (final row in result.records) {
      final day = AttendanceRemoteSupport.parseWorkDate(row.workDate);
      if (day.isBefore(from) ||
          day.isAfter(to) ||
          row.version < 1 ||
          !ids.add(row.serverAttendanceId) ||
          !memberDates.add('${row.businessMembershipId}:${row.workDate}')) {
        throw StateError('Invalid attendance history row.');
      }
    }
    lease.ensureCurrent();
    return result;
  }

  Future<AttendanceRestorePage> fetchRestorePage({
    required AccountSessionLease lease,
    required String businessId,
    String? fromWorkDate,
    String? toWorkDate,
    String? cursor,
  }) async {
    AttendanceRemoteSupport.requireUuid(
      businessId,
      label: 'business identifier',
    );
    if ((fromWorkDate == null) != (toWorkDate == null)) {
      throw ArgumentError('Restore date filters must be supplied together.');
    }
    if (fromWorkDate != null) {
      final from = AttendanceRemoteSupport.parseWorkDate(fromWorkDate);
      final to = AttendanceRemoteSupport.parseWorkDate(toWorkDate!);
      if (to.isBefore(from)) {
        throw ArgumentError('Invalid restore date range.');
      }
    }
    if (cursor != null && (cursor.isEmpty || cursor.length > 2048)) {
      throw ArgumentError.value(
        cursor,
        'cursor',
        'Invalid attendance restore cursor.',
      );
    }
    final result = await _read<AttendanceRestorePage>(
      lease,
      (auth) => _client.client.getAttendanceReadApi().attendanceRestore(
        business: businessId,
        fromWorkDate: fromWorkDate,
        toWorkDate: toWorkDate,
        cursor: cursor,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _scope(
      lease,
      businessId,
      result.ownerUserId,
      result.businessId,
      result.complete,
    );
    if (result.schemaVersion !=
            AttendanceRestorePageSchemaVersionEnum.number1 ||
        result.fromWorkDate != fromWorkDate ||
        result.toWorkDate != toWorkDate ||
        result.pageSize < 1 ||
        result.pageSize > 100 ||
        result.events.length > result.pageSize ||
        result.hasMore != (result.nextCursor != null) ||
        (result.nextCursor != null && result.nextCursor!.isEmpty)) {
      throw StateError('Invalid attendance restore page contract.');
    }
    final eventIds = <String>{};
    var previousSequence = 0;
    for (final event in result.events) {
      if (event.sequence <= previousSequence ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(event.serverEventId) ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(
            event.clientAttendanceId,
          ) ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(
            event.businessMembershipId,
          ) ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(
            event.businessLocationId,
          ) ||
          event.timezoneAtEvent.isEmpty ||
          event.timezoneAtEvent.length > 64 ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(event.payloadSha256) ||
          !eventIds.add(event.serverEventId)) {
        throw StateError('Invalid attendance restore event.');
      }
      AttendanceRemoteSupport.parseWorkDate(event.workDate);
      AttendanceRemoteSupport.requireUtcIsoInstant(event.reportedAt);
      AttendanceRemoteSupport.requireUtcIsoInstant(event.acceptedAt);
      if (event.serverAttendanceIdAtAccept != null) {
        AttendanceRemoteSupport.requireUuid(event.serverAttendanceIdAtAccept!);
      }
      if (event.attendanceRecordId != null) {
        AttendanceRemoteSupport.requireUuid(event.attendanceRecordId!);
      }
      previousSequence = event.sequence;
    }
    final recordIds = <String>{};
    final memberDates = <String>{};
    for (final record in result.records) {
      if (!AttendanceRemoteSupport.uuidPattern.hasMatch(
            record.serverAttendanceId,
          ) ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(
            record.businessMembershipId,
          ) ||
          !AttendanceRemoteSupport.uuidPattern.hasMatch(
            record.businessLocationId,
          ) ||
          record.version < 1 ||
          !recordIds.add(record.serverAttendanceId) ||
          !memberDates.add(
            '${record.businessMembershipId}:${record.workDate}',
          )) {
        throw StateError('Invalid attendance restore record.');
      }
      AttendanceRemoteSupport.parseWorkDate(record.workDate);
    }
    final recordsById = {
      for (final record in result.records) record.serverAttendanceId,
    };
    for (final event in result.events) {
      final linkedRecord = event.attendanceRecordId;
      if (linkedRecord != null && !recordsById.contains(linkedRecord)) {
        throw StateError('Restore event references a missing record.');
      }
    }
    lease.ensureCurrent();
    return result;
  }
}
