import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// Sanitized transport failure. Never retain a DioException, token or body.
final class AttendancePushFailure implements Exception {
  const AttendancePushFailure(this.statusCode, {this.code});
  final int? statusCode;
  final String? code;

  @override
  String toString() =>
      'Attendance push failed (HTTP ${statusCode ?? "unknown"}).';
}

/// Sends one previously persisted offline event. The caller must verify its
/// local owner, business and checkout dependency. No local writes or retries.
final class AttendancePushRemoteDataSource {
  AttendancePushRemoteDataSource(this._client);
  final GeneratedApiClient _client;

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
  static const _conflicts = <String>{
    'check_in_dependency_required',
    'idempotency_conflict',
    'attendance_already_exists',
    'attendance_period_open',
    'stale_attendance_version',
    'attendance_conflict',
  };

  bool _isUuid(Object? value) =>
      value is String && value.length == 36 && _uuid.hasMatch(value);

  DateTime? _utc(Object? value) {
    if (value is! String ||
        !RegExp(
          r'^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(?:\.000(?:000)?)?Z$',
        ).hasMatch(value)) {
      return null;
    }
    final time = DateTime.tryParse(value);
    if (time == null ||
        !time.isUtc ||
        time.toIso8601String().substring(0, 19) != value.substring(0, 19)) {
      return null;
    }
    return time;
  }

  bool _validDate(Object? value) {
    if (value is! String ||
        !RegExp(r'^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}$').hasMatch(value)) {
      return false;
    }
    final date = DateTime.tryParse('${value}T00:00:00Z');
    return date != null && date.toIso8601String().substring(0, 10) == value;
  }

  AttendancePushFailure _failure(int? status, Object? data) {
    final code = data is Map ? data['code'] : null;
    return AttendancePushFailure(
      status,
      code: status == 409 && code is String && _conflicts.contains(code)
          ? code
          : null,
    );
  }

  Future<AttendanceEventReceipt> sendEvent({
    required AccountSessionLease lease,
    required String businessId,
    required Map<String, Object?> payload,
    String? expectedServerAttendanceId,
  }) async {
    lease.ensureCurrent();
    // Freeze caller-owned data synchronously before any asynchronous boundary.
    final event = Map<String, Object?>.of(payload);
    final id = event['client_attendance_id'];
    final operation = event['operation'];
    final timezone = event['timezone_at_event'];
    final reported = _utc(event['reported_at']);
    if (!_isUuid(businessId) ||
        !_isUuid(id) ||
        !_isUuid(event['business_membership_id']) ||
        !_isUuid(event['business_location_id']) ||
        (expectedServerAttendanceId != null &&
            !_isUuid(expectedServerAttendanceId)) ||
        event.length != _keys.length ||
        !event.keys.every(_keys.contains) ||
        event['schema_version'] is! int ||
        event['schema_version'] != 1 ||
        event['source'] != 'kiosk' ||
        (operation != 'check_in' && operation != 'check_out') ||
        event['idempotency_key'] != 'attendance:$operation:$id' ||
        !_validDate(event['work_date']) ||
        reported == null ||
        timezone is! String ||
        timezone.isEmpty ||
        timezone.length > 64 ||
        timezone.trim() != timezone) {
      throw ArgumentError('Invalid attendance event envelope.');
    }
    final auth = _client.captureProtectedRequestAuthExtra();
    final AttendanceEventRequest request;
    try {
      final parsed = _client.client.serializers.deserializeWith(
        AttendanceEventRequest.serializer,
        event,
      );
      if (parsed == null) throw StateError('Missing event.');
      request = parsed;
    } catch (_) {
      throw ArgumentError('Invalid attendance event serialization.');
    }
    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    final Response<AttendanceEventReceipt> response;
    try {
      response = await _client.client
          .getAttendanceEventApi()
          .attendanceEventsSync(
            business: businessId,
            attendanceEventRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
            validateStatus: (status) => status == 200,
          );
    } on DioException catch (error) {
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      throw _failure(error.response?.statusCode, error.response?.data);
    }
    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    final receipt = response.data;
    if (response.statusCode != 200 || receipt == null) {
      throw AttendancePushFailure(response.statusCode);
    }
    final expectedOperation = operation == 'check_in'
        ? AttendanceEventReceiptOperationEnum.checkIn
        : AttendanceEventReceiptOperationEnum.checkOut;
    final accepted = _utc(receipt.acceptedAt);
    if (receipt.idempotencyKey != event['idempotency_key'] ||
        receipt.clientAttendanceId != id ||
        receipt.operation != expectedOperation ||
        !_isUuid(receipt.serverEventId) ||
        (receipt.serverAttendanceId != null &&
            !_isUuid(receipt.serverAttendanceId)) ||
        (expectedServerAttendanceId != null &&
            receipt.serverAttendanceId != expectedServerAttendanceId) ||
        receipt.sequence < 1 ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(receipt.payloadSha256) ||
        receipt.acceptedVersion < 1 ||
        accepted == null) {
      throw const AttendancePushFailure(200, code: 'invalid_receipt');
    }
    return receipt;
  }
}
