import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

import '../../../../widget_test.dart' show FakeSecureKeyValueStore;
import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int n) =>
    '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

Future<AttendancePinMaterial> _makeMaterial({
  required String ownerId,
  required String businessId,
  required String membershipId,
  required String pin,
  required int pinVersion,
  required DateTime issuedAt,
  required DateTime expiresAt,
}) async {
  final salt = List<int>.generate(32, (i) => (i * 7 + pinVersion) & 0xff);
  final key = await Pbkdf2.hmacSha256(
    iterations: attendancePinIterations,
    bits: 256,
  ).deriveKeyFromPassword(password: pin, nonce: salt);
  final verifier = await key.extractBytes();
  return AttendancePinMaterial(
    (b) => b
      ..iterations = AttendancePinMaterialIterationsEnum.number600000
      ..salt = base64Encode(salt)
      ..verifier = base64Encode(verifier)
      ..schema = AttendancePinMaterialSchemaEnum.number1
      ..ownerUserId = ownerId
      ..businessId = businessId
      ..membershipId = membershipId
      ..pinVersion = pinVersion
      ..issuedAtMs = issuedAt.millisecondsSinceEpoch
      ..expiresAtMs = expiresAt.millisecondsSinceEpoch,
  );
}

void main() {
  final ownerId = _id(1);
  final businessId = _id(2);
  final membershipId = _id(3);

  late FakeSecureKeyValueStore store;
  late DateTime now;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendancePinCredentialManager manager;
  late AttendancePinVerifier verifier;

  setUp(() {
    store = FakeSecureKeyValueStore();
    now = DateTime.utc(2026, 12, 7, 10, 0);
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);
    manager = AttendancePinCredentialManager(store, clock: () => now);
    verifier = AttendancePinVerifier(store, clock: () => now);
  });

  test('saveProvisionedMaterial interoperates with AttendancePinVerifier', () async {
    final material = await _makeMaterial(
      ownerId: ownerId,
      businessId: businessId,
      membershipId: membershipId,
      pin: '2468',
      pinVersion: 1,
      issuedAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );

    final lease = fence.capture();
    await manager.saveProvisionedMaterial(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      material: material,
    );

    final status = await manager.inspectStatus(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      expectedPinVersion: 1,
    );
    expect(status.state, AttendancePinCredentialState.active);
    expect(status.pinVersion, 1);

    expect(
      await verifier.verify(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: '2468',
      ),
      isTrue,
    );
    expect(
      await verifier.verify(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: '9999',
      ),
      isFalse,
    );
  });

  test('reconcileWithSnapshot drops rotated or revoked local PIN credentials', () async {
    final material = await _makeMaterial(
      ownerId: ownerId,
      businessId: businessId,
      membershipId: membershipId,
      pin: '1357',
      pinVersion: 1,
      issuedAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );
    final lease = fence.capture();
    await manager.saveProvisionedMaterial(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      material: material,
    );

    // Matching version keeps credential.
    await manager.reconcileWithSnapshot(
      lease: lease,
      businessId: businessId,
      memberships: [
        (membershipId: membershipId, pinEnrolled: true, pinVersion: 1),
      ],
    );
    expect(
      (await manager.inspectStatus(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
      )).state,
      AttendancePinCredentialState.active,
    );

    // Server pin_version rotated to 2 -> local v1 credential is purged.
    await manager.reconcileWithSnapshot(
      lease: lease,
      businessId: businessId,
      memberships: [
        (membershipId: membershipId, pinEnrolled: true, pinVersion: 2),
      ],
    );
    expect(
      (await manager.inspectStatus(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
      )).state,
      AttendancePinCredentialState.missing,
    );
  });

  test('verify succeeds when server issuedAtMs is ahead of local clock', () async {
    final material = await _makeMaterial(
      ownerId: ownerId,
      businessId: businessId,
      membershipId: membershipId,
      pin: '5678',
      pinVersion: 2,
      issuedAt: now.add(const Duration(seconds: 5)),
      expiresAt: now.add(const Duration(hours: 24)),
    );
    final lease = fence.capture();
    await manager.saveProvisionedMaterial(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      material: material,
    );

    expect(
      await verifier.verify(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: '5678',
      ),
      isTrue,
    );
  });
}
