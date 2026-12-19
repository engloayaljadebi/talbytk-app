import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

enum AttendancePinCredentialState { active, missing, locked, clockRollback }

final class AttendancePinLocalStatus {
  const AttendancePinLocalStatus({
    required this.state,
    this.pinVersion,
    this.lockedUntil,
  });

  final AttendancePinCredentialState state;
  final int? pinVersion;
  final DateTime? lockedUntil;

  bool get canVerifyOffline => state == AttendancePinCredentialState.active;
}

/// Stores a local PIN verifier and its lockout metadata in secure storage.
/// Plaintext PINs and server credentials are never persisted.
final class AttendancePinCredentialManager {
  AttendancePinCredentialManager(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SecureKeyValueStore _store;
  final DateTime Function() _clock;

  static final _pinPattern = RegExp(r'^[0-9]{4,8}$');
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  Future<int> setPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    lease.ensureCurrent();
    if (!_pinPattern.hasMatch(pin)) {
      throw ArgumentError('PIN must contain 4 to 8 ASCII digits.');
    }
    if (!_uuid.hasMatch(businessId) || !_uuid.hasMatch(membershipId)) {
      throw ArgumentError('Invalid attendance PIN scope.');
    }

    final key = AttendancePinVerifier.storageKey(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      membershipId: membershipId,
    );
    final previous = await _store.read(key: key);
    lease.ensureCurrent();
    final previousVersion = _storedVersion(previous);
    final version = previousVersion == null ? 1 : previousVersion + 1;
    final salt = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    final verifier = await compute(deriveAttendancePinVerifier, (
      pin: pin,
      salt: salt,
    ));
    lease.ensureCurrent();

    final nowMs = _clock().toUtc().millisecondsSinceEpoch;
    final payload = <String, Object?>{
      'schema': 2,
      'owner_user_id': lease.ownerUserId,
      'business_id': businessId,
      'membership_id': membershipId,
      'iterations': attendancePinIterations,
      'pin_version': version,
      'last_set_ms': nowMs,
      'last_seen_ms': nowMs,
      'failed_attempts': 0,
      'locked_until_ms': 0,
      'salt': base64Encode(salt),
      'verifier': base64Encode(verifier),
    };

    lease.ensureCurrent();
    await _store.write(key: key, value: jsonEncode(payload));
    lease.ensureCurrent();
    return version;
  }

  int? _storedVersion(String? raw) {
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> &&
          decoded['pin_version'] is int &&
          decoded['pin_version'] > 0) {
        return decoded['pin_version'] as int;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<AttendancePinLocalStatus> inspectStatus({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) async {
    lease.ensureCurrent();
    final key = AttendancePinVerifier.storageKey(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      membershipId: membershipId,
    );
    final raw = await _store.read(key: key);
    lease.ensureCurrent();
    if (raw == null) {
      return const AttendancePinLocalStatus(
        state: AttendancePinCredentialState.missing,
      );
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }
      final schema = decoded['schema'];
      if ((schema != 1 && schema != 2) ||
          decoded['owner_user_id'] != lease.ownerUserId ||
          decoded['business_id'] != businessId ||
          decoded['membership_id'] != membershipId ||
          decoded['iterations'] != attendancePinIterations) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }

      final version = decoded['pin_version'];
      final lastSeenMs = decoded['last_seen_ms'];
      final attempts = decoded['failed_attempts'];
      final lockedMs = decoded['locked_until_ms'];
      final saltText = decoded['salt'];
      final verifierText = decoded['verifier'];
      if (version is! int ||
          version < 1 ||
          lastSeenMs is! int ||
          lastSeenMs < 0 ||
          attempts is! int ||
          attempts < 0 ||
          attempts > AttendancePinVerifier.maxAttempts ||
          lockedMs is! int ||
          lockedMs < 0 ||
          (attempts == AttendancePinVerifier.maxAttempts) != (lockedMs > 0) ||
          saltText is! String ||
          verifierText is! String) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }

      final salt = base64Decode(saltText);
      final verifier = base64Decode(verifierText);
      if (salt.length < 16 || salt.length > 32 || verifier.length != 32) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }

      if (schema == 1) {
        final upgraded = Map<String, Object?>.from(decoded)
          ..['schema'] = 2
          ..putIfAbsent('last_set_ms', () => lastSeenMs)
          ..remove('expires_at_ms');
        lease.ensureCurrent();
        await _store.write(key: key, value: jsonEncode(upgraded));
        lease.ensureCurrent();
      }

      final nowMs = _clock().toUtc().millisecondsSinceEpoch;
      if (nowMs < lastSeenMs) {
        return AttendancePinLocalStatus(
          state: AttendancePinCredentialState.clockRollback,
          pinVersion: version,
        );
      }
      if (lockedMs > 0 && nowMs < lockedMs) {
        return AttendancePinLocalStatus(
          state: AttendancePinCredentialState.locked,
          pinVersion: version,
          lockedUntil: DateTime.fromMillisecondsSinceEpoch(
            lockedMs,
            isUtc: true,
          ),
        );
      }
      return AttendancePinLocalStatus(
        state: AttendancePinCredentialState.active,
        pinVersion: version,
      );
    } on FormatException {
      return const AttendancePinLocalStatus(
        state: AttendancePinCredentialState.missing,
      );
    }
  }

  Future<void> invalidate({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) async {
    lease.ensureCurrent();
    final key = AttendancePinVerifier.storageKey(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      membershipId: membershipId,
    );
    await _store.delete(key: key);
    lease.ensureCurrent();
  }
}
