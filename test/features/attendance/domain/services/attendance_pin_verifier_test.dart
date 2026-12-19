import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

final class _MemoryStore implements SecureKeyValueStore {
  final values = <String, String>{};
  bool failWrite = false;
  void Function()? onRead;

  @override
  Future<String?> read({required String key}) async {
    onRead?.call();
    return values[key];
  }

  @override
  Future<void> write({required String key, required String value}) async {
    if (failWrite) throw StateError('Forced secure store failure');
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

void main() {
  late _MemoryStore store;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendancePinVerifier verifier;
  late DateTime now;
  final base = DateTime.utc(2026, 12, 4, 8);
  final key = AttendancePinVerifier.storageKey(
    ownerUserId: 'account-A',
    businessId: 'business-1',
    membershipId: 'employee-1',
  );

  // Independently calculated Python hashlib PBKDF2-HMAC-SHA256 vector.
  // Fixed salt and PIN are ONLY test fixtures, not production credentials.
  Map<String, dynamic> fixture() => {
    'schema': 1,
    'owner_user_id': 'account-A',
    'business_id': 'business-1',
    'membership_id': 'employee-1',
    'pin_version': 1,
    'iterations': 600000,
    'salt': 'AAECAwQFBgcICQoLDA0ODw==',
    'verifier': 'nznZxxwixMRZvCy6zG104hhBhdZx2R8KNKaDRBOghJ0=',
    'expires_at_ms': base.add(const Duration(hours: 1)).millisecondsSinceEpoch,
    'last_seen_ms': base.millisecondsSinceEpoch,
    'failed_attempts': 0,
    'locked_until_ms': 0,
  };
  void seed([Map<String, dynamic> changes = const {}]) {
    store.values[key] = jsonEncode({...fixture(), ...changes});
  }

  Map<String, dynamic> state() =>
      jsonDecode(store.values[key]!) as Map<String, dynamic>;
  Future<bool> verify(
    String pin, {
    String business = 'business-1',
    String membership = 'employee-1',
  }) => verifier.verify(
    lease: fence.capture(),
    businessId: business,
    membershipId: membership,
    pin: pin,
  );
  setUp(() {
    store = _MemoryStore();
    session = makeSession('account-A');
    fence = AccountSessionFence(() => session);
    now = base;
    verifier = AttendancePinVerifier(store, clock: () => now);
  });

  test('matches independent PBKDF2 test vector', () async {
    seed();
    expect(await verify('1234'), isTrue);
    expect(state()['failed_attempts'], 0);
    expect(state().containsKey('pin'), isFalse);
  });
  test('wrong PIN increments persisted counter; success clears it', () async {
    seed();
    expect(await verify('1235'), isFalse);
    expect(state()['failed_attempts'], 1);
    expect(await verify('1234'), isTrue);
    expect(state()['failed_attempts'], 0);
  });
  test('fifth failure persists lock across verifier instances', () async {
    seed({'failed_attempts': 4});
    expect(await verify('1235'), isFalse);
    expect(state()['failed_attempts'], 5);
    verifier = AttendancePinVerifier(store, clock: () => now);
    expect(await verify('1234'), isFalse);
    now = base.add(const Duration(minutes: 15));
    expect(await verify('1234'), isTrue);
    expect(state()['locked_until_ms'], 0);
  });
  test('concurrent failures do not lose attempts', () async {
    seed({'failed_attempts': 3});
    final results = await Future.wait([verify('1235'), verify('1236')]);
    expect(results, [false, false]);
    expect(state()['failed_attempts'], 5);
  });
  test('credential scope isolates account business and employee', () async {
    seed();
    expect(await verify('1234', business: 'business-2'), isFalse);
    expect(await verify('1234', membership: 'employee-2'), isFalse);
    session = makeSession('account-B');
    expect(await verify('1234'), isFalse);
    expect(state()['failed_attempts'], 0);
  });
  test('missing malformed or mismatched credential is denied', () async {
    expect(await verify('1234'), isFalse);
    store.values[key] = '{';
    expect(await verify('1234'), isFalse);
    seed({'expires_at_ms': base.millisecondsSinceEpoch});
    expect(await verify('1234'), isTrue);
    expect(state()['schema'], 2);
    expect(state().containsKey('expires_at_ms'), isFalse);
    seed({'membership_id': 'employee-2'});
    expect(await verify('1234'), isFalse);
    seed({'iterations': 1});
    expect(await verify('1234'), isFalse);
  });
  test('backward clock and invalid PIN format are denied', () async {
    seed();
    expect(await verify('abcd'), isFalse);
    now = base.subtract(const Duration(seconds: 1));
    expect(await verify('1234'), isFalse);
    expect(state()['failed_attempts'], 0);
  });
  test('secure storage write failure cannot return success', () async {
    seed();
    store.failWrite = true;
    await expectLater(verify('1234'), throwsStateError);
  });
  test('session switch during secure storage read invalidates lease', () async {
    seed();
    store.onRead = () {
      session = makeSession('account-B');
    };
    await expectLater(verify('1234'), throwsStateError);
    expect(state()['failed_attempts'], 0);
  });
}
