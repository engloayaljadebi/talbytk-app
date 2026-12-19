import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

final class _MemoryStore implements SecureKeyValueStore {
  final values = <String, String>{};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }

  @override
  Future<bool> containsKey({required String key}) async =>
      values.containsKey(key);
}

String _id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final ownerId = _id(1);
  final businessId = _id(2);
  final membershipId = _id(3);

  late _MemoryStore store;
  late DateTime now;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendancePinCredentialManager manager;
  late AttendancePinVerifier verifier;

  setUp(() {
    store = _MemoryStore();
    now = DateTime.utc(2026, 12, 7, 10);
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);
    manager = AttendancePinCredentialManager(store, clock: () => now);
    verifier = AttendancePinVerifier(store, clock: () => now);
  });

  test(
    'locally created PIN verifies and stores no plaintext or expiry',
    () async {
      final lease = fence.capture();
      final version = await manager.setPin(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: '2468',
      );

      final key = AttendancePinVerifier.storageKey(
        ownerUserId: ownerId,
        businessId: businessId,
        membershipId: membershipId,
      );
      final saved = jsonDecode(store.values[key]!) as Map<String, dynamic>;
      expect(version, 1);
      expect(saved['schema'], 2);
      expect(saved['pin_version'], 1);
      expect(saved['iterations'], attendancePinIterations);
      expect(saved.containsKey('pin'), isFalse);
      expect(saved.containsKey('expires_at_ms'), isFalse);
      expect(base64Decode(saved['salt'] as String), hasLength(32));
      expect(base64Decode(saved['verifier'] as String), hasLength(32));
      expect(
        (await manager.inspectStatus(
          lease: lease,
          businessId: businessId,
          membershipId: membershipId,
        )).state,
        AttendancePinCredentialState.active,
      );
      expect(
        await verifier.verify(
          lease: lease,
          businessId: businessId,
          membershipId: membershipId,
          pin: '2468',
        ),
        isTrue,
      );
    },
  );

  test('rotating and revoking PIN are local operations', () async {
    final lease = fence.capture();
    await manager.setPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: '2468',
    );
    final firstSalt =
        (jsonDecode(store.values.values.single)
            as Map<String, dynamic>)['salt'];

    final version = await manager.setPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: '9876',
    );
    final saved =
        jsonDecode(store.values.values.single) as Map<String, dynamic>;
    expect(version, 2);
    expect(saved['salt'], isNot(firstSalt));
    expect(
      await verifier.verify(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: '9876',
      ),
      isTrue,
    );

    await manager.invalidate(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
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

  test(
    'legacy provisioned verifier migrates without enforcing expiry',
    () async {
      final lease = fence.capture();
      final key = AttendancePinVerifier.storageKey(
        ownerUserId: ownerId,
        businessId: businessId,
        membershipId: membershipId,
      );
      store.values[key] = jsonEncode({
        'schema': 1,
        'owner_user_id': ownerId,
        'business_id': businessId,
        'membership_id': membershipId,
        'pin_version': 1,
        'iterations': attendancePinIterations,
        'salt': 'AAECAwQFBgcICQoLDA0ODw==',
        'verifier': 'nznZxxwixMRZvCy6zG104hhBhdZx2R8KNKaDRBOghJ0=',
        'expires_at_ms': now
            .subtract(const Duration(days: 1))
            .millisecondsSinceEpoch,
        'last_seen_ms': now
            .subtract(const Duration(days: 2))
            .millisecondsSinceEpoch,
        'failed_attempts': 0,
        'locked_until_ms': 0,
      });

      expect(
        (await manager.inspectStatus(
          lease: lease,
          businessId: businessId,
          membershipId: membershipId,
        )).state,
        AttendancePinCredentialState.active,
      );
      final migrated = jsonDecode(store.values[key]!) as Map<String, dynamic>;
      expect(migrated['schema'], 2);
      expect(migrated.containsKey('expires_at_ms'), isFalse);
      expect(
        await verifier.verify(
          lease: lease,
          businessId: businessId,
          membershipId: membershipId,
          pin: '1234',
        ),
        isTrue,
      );
    },
  );
}
