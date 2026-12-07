import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// A sanitized transport failure. Never include request headers or response bodies.
final class AttendanceReadFailure implements Exception {
  const AttendanceReadFailure(this.statusCode);
  final int? statusCode;

  @override
  String toString() => 'Attendance read failed (HTTP ${statusCode ?? "unknown"}).';
}

/// Read-only transport using the existing authenticated Dio and generated SDK.
/// No persistence, retry, PIN storage or background scheduling in this layer.
final class AttendanceRemoteDataSource {
  AttendanceRemoteDataSource(this._client);

  final GeneratedApiClient _client;

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  void _checkBusiness(String businessId) {
    if (businessId.length != 36 || !_uuid.hasMatch(businessId)) {
      throw ArgumentError('Invalid business identifier.');
    }
  }

  DateTime _date(String value) {
    final parsed = DateTime.tryParse('${value}T00:00:00Z');
    if (value.length != 10 ||
        !RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(value) ||
        parsed == null ||
        parsed.year == 0 ||
        parsed.toIso8601String().substring(0, 10) != value) {
      throw ArgumentError('Invalid work date.');
    }
    return parsed;
  }

  Future<T> _read<T>(
    AccountSessionLease lease,
    Map<String, dynamic> auth,
    Future<Response<T>> Function(Map<String, dynamic> auth) request,
  ) async {
    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    try {
      final response = await request(auth);
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      final data = response.data;
      if (response.statusCode != 200 || data == null) {
        throw AttendanceReadFailure(response.statusCode);
      }
      return data;
    } on DioException catch (error) {
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      throw AttendanceReadFailure(error.response?.statusCode);
    }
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
    _checkBusiness(businessId);
    lease.ensureCurrent();
    final auth = _client.captureProtectedRequestAuthExtra();
    final result = await _read<AttendanceSnapshot>(
      lease,
      auth,
      (auth) => _client.client.getAttendanceReadApi().attendanceSnapshot(
        business: businessId,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _client.ensureProtectedRequestAuthCurrent(auth);
    _scope(lease, businessId, result.ownerUserId, result.businessId, result.complete);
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
            !member.roleCodes.any((role) => role == 'owner' || role == 'manager')) {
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
    _client.ensureProtectedRequestAuthCurrent(auth);
    return result;
  }

  Future<AttendanceHistory> fetchHistory({
    required AccountSessionLease lease,
    required String businessId,
    required String fromWorkDate,
    required String toWorkDate,
  }) async {
    _checkBusiness(businessId);
    final from = _date(fromWorkDate);
    final to = _date(toWorkDate);
    if (to.isBefore(from) || to.difference(from).inDays > 30) {
      throw ArgumentError('History range must contain 1 to 31 days.');
    }
    lease.ensureCurrent();
    final auth = _client.captureProtectedRequestAuthExtra();
    final result = await _read<AttendanceHistory>(
      lease,
      auth,
      (auth) => _client.client.getAttendanceReadApi().attendanceHistory(
        business: businessId,
        fromWorkDate: fromWorkDate,
        toWorkDate: toWorkDate,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _client.ensureProtectedRequestAuthCurrent(auth);
    _scope(lease, businessId, result.ownerUserId, result.businessId, result.complete);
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
      final day = _date(row.workDate);
      if (day.isBefore(from) ||
          day.isAfter(to) ||
          row.version < 1 ||
          !ids.add(row.serverAttendanceId) ||
          !memberDates.add('${row.businessMembershipId}:${row.workDate}')) {
        throw StateError('Invalid attendance history row.');
      }
    }
    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    return result;
  }
}
