import 'dart:convert';

import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

enum AttendancePinCredentialState {
  active,
  missing,
  expired,
  locked,
  versionMismatch,
}

final class AttendancePinLocalStatus {
  const AttendancePinLocalStatus({
    required this.state,
    this.pinVersion,
    this.expiresAt,
    this.lockedUntil,
  });

  final AttendancePinCredentialState state;
  final int? pinVersion;
  final DateTime? expiresAt;
  final DateTime? lockedUntil;

  bool get canVerifyOffline => state == AttendancePinCredentialState.active;
}

/// Manages secure-storage persistence, snapshot version reconciliation,
/// and status inspection of provisioned offline PIN verifiers.
/// Never stores plaintext PINs or server Argon2id hashes.
final class AttendancePinCredentialManager {
  AttendancePinCredentialManager(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SecureKeyValueStore _store;
  final DateTime Function() _clock;

  Future<void> saveProvisionedMaterial({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required AttendancePinMaterial material,
  }) async {
    lease.ensureCurrent();
    if (material.schema != AttendancePinMaterialSchemaEnum.number1 ||
        material.iterations != AttendancePinMaterialIterationsEnum.number600000 ||
        material.ownerUserId != lease.ownerUserId ||
        material.businessId != businessId ||
        material.membershipId != membershipId ||
        material.pinVersion < 1) {
      throw StateError('Invalid provisioned PIN credential scope.');
    }

    final salt = base64Decode(material.salt);
    final verifier = base64Decode(material.verifier);
    if (salt.length < 16 || salt.length > 32 || verifier.length != 32) {
      throw StateError('Invalid provisioned PIN cryptographic material.');
    }

    final nowMs = _clock().toUtc().millisecondsSinceEpoch;
    if (nowMs >= material.expiresAtMs ||
        material.expiresAtMs <= material.issuedAtMs) {
      throw StateError('Provisioned PIN credential is already expired.');
    }

    final key = AttendancePinVerifier.storageKey(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      membershipId: membershipId,
    );

    final payload = <String, Object?>{
      'schema': 1,
      'owner_user_id': lease.ownerUserId,
      'business_id': businessId,
      'membership_id': membershipId,
      'iterations': attendancePinIterations,
      'pin_version': material.pinVersion,
      'expires_at_ms': material.expiresAtMs,
      'last_seen_ms': nowMs >= material.issuedAtMs ? nowMs : material.issuedAtMs,
      'failed_attempts': 0,
      'locked_until_ms': 0,
      'salt': material.salt,
      'verifier': material.verifier,
    };

    lease.ensureCurrent();
    await _store.write(key: key, value: jsonEncode(payload));
    lease.ensureCurrent();
  }

  Future<AttendancePinLocalStatus> inspectStatus({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    int? expectedPinVersion,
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
      if (decoded['schema'] != 1 ||
          decoded['owner_user_id'] != lease.ownerUserId ||
          decoded['business_id'] != businessId ||
          decoded['membership_id'] != membershipId ||
          decoded['iterations'] != attendancePinIterations) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }

      final version = decoded['pin_version'];
      final expiresMs = decoded['expires_at_ms'];
      final lastSeenMs = decoded['last_seen_ms'];
      final lockedMs = decoded['locked_until_ms'];
      if (version is! int ||
          version < 1 ||
          expiresMs is! int ||
          lastSeenMs is! int ||
          lockedMs is! int) {
        return const AttendancePinLocalStatus(
          state: AttendancePinCredentialState.missing,
        );
      }

      if (expectedPinVersion != null && version != expectedPinVersion) {
        return AttendancePinLocalStatus(
          state: AttendancePinCredentialState.versionMismatch,
          pinVersion: version,
        );
      }

      final nowMs = _clock().toUtc().millisecondsSinceEpoch;
      if (nowMs < lastSeenMs || nowMs >= expiresMs) {
        return AttendancePinLocalStatus(
          state: AttendancePinCredentialState.expired,
          pinVersion: version,
          expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresMs, isUtc: true),
        );
      }

      if (lockedMs > 0 && nowMs < lockedMs) {
        return AttendancePinLocalStatus(
          state: AttendancePinCredentialState.locked,
          pinVersion: version,
          expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresMs, isUtc: true),
          lockedUntil: DateTime.fromMillisecondsSinceEpoch(
            lockedMs,
            isUtc: true,
          ),
        );
      }

      return AttendancePinLocalStatus(
        state: AttendancePinCredentialState.active,
        pinVersion: version,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresMs, isUtc: true),
      );
    } on FormatException {
      return const AttendancePinLocalStatus(
        state: AttendancePinCredentialState.missing,
      );
    }
  }

  /// Removes any locally cached PIN credential whose server PIN was revoked
  /// or rotated to a newer pin_version.
  Future<void> reconcileWithSnapshot({
    required AccountSessionLease lease,
    required String businessId,
    required Iterable<({String membershipId, bool pinEnrolled, int pinVersion})>
    memberships,
  }) async {
    lease.ensureCurrent();
    for (final member in memberships) {
      lease.ensureCurrent();
      final key = AttendancePinVerifier.storageKey(
        ownerUserId: lease.ownerUserId,
        businessId: businessId,
        membershipId: member.membershipId,
      );
      if (!member.pinEnrolled || member.pinVersion < 1) {
        await _store.delete(key: key);
        continue;
      }
      final status = await inspectStatus(
        lease: lease,
        businessId: businessId,
        membershipId: member.membershipId,
        expectedPinVersion: member.pinVersion,
      );
      if (status.state == AttendancePinCredentialState.versionMismatch) {
        await _store.delete(key: key);
      }
    }
    lease.ensureCurrent();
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
