import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// Sanitized transport failure for PIN operations. Never includes PINs, salts,
/// verifiers, tokens, or raw response bodies.
final class AttendancePinFailure implements Exception {
  const AttendancePinFailure(this.statusCode);
  final int? statusCode;

  @override
  String toString() =>
      'Attendance PIN operation failed (HTTP ${statusCode ?? "unknown"}).';
}

final class AttendancePinRemoteDataSource {
  AttendancePinRemoteDataSource(this._client);

  final GeneratedApiClient _client;

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );
  static final _pinPattern = RegExp(r'^[0-9]{4,8}$');

  void _checkIds(String businessId, String membershipId) {
    if (businessId.length != 36 ||
        !_uuid.hasMatch(businessId) ||
        membershipId.length != 36 ||
        !_uuid.hasMatch(membershipId)) {
      throw ArgumentError('Invalid attendance PIN scope identifier.');
    }
  }

  void _checkPin(String pin) {
    if (_pinPattern.firstMatch(pin)?.group(0) != pin) {
      throw ArgumentError('Invalid attendance PIN format.');
    }
  }

  Future<AttendancePinMaterial> provisionPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    _checkIds(businessId, membershipId);
    _checkPin(pin);
    lease.ensureCurrent();

    final auth = _client.captureProtectedRequestAuthExtra();
    final request = AttendancePinRequest((b) => b.pin = pin);
    final Response<AttendancePinMaterial> response;
    try {
      response = await _client.client
          .getAttendancePinApi()
          .attendancePinProvision(
            business: businessId,
            membership: membershipId,
            attendancePinRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
            validateStatus: (status) => status == 200,
          );
    } on DioException catch (error) {
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      throw AttendancePinFailure(error.response?.statusCode);
    }

    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    final data = response.data;
    if (response.statusCode != 200 || data == null) {
      throw AttendancePinFailure(response.statusCode);
    }

    if (data.schema != AttendancePinMaterialSchemaEnum.number1 ||
        data.iterations != AttendancePinMaterialIterationsEnum.number600000 ||
        data.ownerUserId != lease.ownerUserId ||
        data.businessId != businessId ||
        data.membershipId != membershipId ||
        data.pinVersion < 1 ||
        data.expiresAtMs <= data.issuedAtMs ||
        data.salt.length > 100 ||
        data.verifier.length != 44) {
      throw const AttendancePinFailure(200);
    }

    try {
      final salt = base64Decode(data.salt);
      final verifier = base64Decode(data.verifier);
      if (salt.length < 16 || salt.length > 32 || verifier.length != 32) {
        throw const AttendancePinFailure(200);
      }
    } on FormatException {
      throw const AttendancePinFailure(200);
    }

    return data;
  }

  Future<int> setPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    _checkIds(businessId, membershipId);
    _checkPin(pin);
    lease.ensureCurrent();

    final auth = _client.captureProtectedRequestAuthExtra();
    final request = AttendancePinRequest((b) => b.pin = pin);
    final Response<AttendancePinVersion> response;
    try {
      response = await _client.client.getAttendancePinApi().attendancePinSet(
        business: businessId,
        membership: membershipId,
        attendancePinRequest: request,
        extra: auth,
        headers: const {'Accept': 'application/json'},
        validateStatus: (status) => status == 200,
      );
    } on DioException catch (error) {
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      throw AttendancePinFailure(error.response?.statusCode);
    }

    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    final data = response.data;
    if (response.statusCode != 200 || data == null || data.pinVersion < 1) {
      throw AttendancePinFailure(response.statusCode);
    }
    return data.pinVersion;
  }

  Future<int> revokePin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) async {
    _checkIds(businessId, membershipId);
    lease.ensureCurrent();

    final auth = _client.captureProtectedRequestAuthExtra();
    final Response<AttendancePinVersion> response;
    try {
      response = await _client.client
          .getAttendancePinApi()
          .attendancePinRevoke(
            business: businessId,
            membership: membershipId,
            extra: auth,
            headers: const {'Accept': 'application/json'},
            validateStatus: (status) => status == 200,
          );
    } on DioException catch (error) {
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      throw AttendancePinFailure(error.response?.statusCode);
    }

    lease.ensureCurrent();
    _client.ensureProtectedRequestAuthCurrent(auth);
    final data = response.data;
    if (response.statusCode != 200 || data == null || data.pinVersion < 1) {
      throw AttendancePinFailure(response.statusCode);
    }
    return data.pinVersion;
  }
}
