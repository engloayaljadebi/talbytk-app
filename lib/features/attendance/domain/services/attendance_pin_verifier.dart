import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

const attendancePinIterations = 600000;

Future<List<int>> _derivePin(({String pin, List<int> salt}) input) async {
  final key = await Pbkdf2.hmacSha256(
    iterations: attendancePinIterations,
    bits: 256,
  ).deriveKeyFromPassword(password: input.pin, nonce: input.salt);
  return key.extractBytes();
}

/// Local verification only. A trusted provisioning flow must supply the
/// credential and enforce server-side PIN version, expiry and revocation.
/// Never use this as proof of server-side authorization.
final class AttendancePinVerifier {
  AttendancePinVerifier(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SecureKeyValueStore _store;
  final DateTime Function() _clock;

  static const maxAttempts = 5;
  static const lockDuration = Duration(minutes: 15);
  static Future<void> _tail = Future<void>.value();

  static String storageKey({
    required String ownerUserId,
    required String businessId,
    required String membershipId,
  }) {
    for (final value in [ownerUserId, businessId, membershipId]) {
      if (value.isEmpty || value.trim() != value || value.length > 36) {
        throw ArgumentError('Invalid PIN credential scope.');
      }
    }
    final scope = base64Url.encode(
      utf8.encode(jsonEncode([ownerUserId, businessId, membershipId])),
    );
    return 'talbytk.attendance.pin.v1.$scope';
  }

  int _nowMs() => _clock().millisecondsSinceEpoch;

  static bool _equalBytes(List<int> a, List<int> b) {
    if (a.length != 32 || b.length != 32) return false;
    var diff = 0;
    for (var i = 0; i < 32; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// Serialized within the current isolate to avoid lost attempt updates.
  Future<bool> verify({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    lease.ensureCurrent();
    // Provisional format; the server must use the same policy.
    if (RegExp(r'^[0-9]{4,8}$').firstMatch(pin)?.group(0) != pin) {
      return false;
    }
    final key = storageKey(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      membershipId: membershipId,
    );
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    await previous;
    try {
      lease.ensureCurrent();
      final raw = await _store.read(key: key);
      lease.ensureCurrent();
      if (raw == null) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      final data = decoded;
      if (data['schema'] != 1 ||
          data['owner_user_id'] != lease.ownerUserId ||
          data['business_id'] != businessId ||
          data['membership_id'] != membershipId ||
          data['iterations'] != attendancePinIterations) {
        return false;
      }
      final version = data['pin_version'];
      final expires = data['expires_at_ms'];
      final lastSeen = data['last_seen_ms'];
      final attempts = data['failed_attempts'];
      final locked = data['locked_until_ms'];
      final saltText = data['salt'];
      final hashText = data['verifier'];
      if (version is! int ||
          version < 1 ||
          expires is! int ||
          lastSeen is! int ||
          lastSeen < 0 ||
          attempts is! int ||
          attempts < 0 ||
          attempts > maxAttempts ||
          locked is! int ||
          locked < 0 ||
          (attempts == maxAttempts) != (locked > 0) ||
          saltText is! String ||
          hashText is! String ||
          saltText.length > 100 ||
          hashText.length != 44) {
        return false;
      }
      final now = _nowMs();
      if (now < lastSeen || now >= expires || now < locked) return false;
      final salt = base64Decode(saltText);
      final expected = base64Decode(hashText);
      if (salt.length < 16 || salt.length > 32 || expected.length != 32) {
        return false;
      }

      // Reserve the attempt before performing expensive verification. A crash
      // cannot make a started attempt disappear. Success clears the counter.
      final nextAttempts = (locked > 0 ? 0 : attempts) + 1;
      data['failed_attempts'] = nextAttempts;
      data['locked_until_ms'] = nextAttempts == maxAttempts
          ? now + lockDuration.inMilliseconds
          : 0;
      data['last_seen_ms'] = now;
      lease.ensureCurrent();
      await _store.write(key: key, value: jsonEncode(data));
      lease.ensureCurrent();
      final actual = await compute(_derivePin, (pin: pin, salt: salt));
      lease.ensureCurrent();
      final finished = _nowMs();
      if (finished < now || finished >= expires) return false;
      final correct = _equalBytes(actual, expected);
      data['last_seen_ms'] = finished;
      if (correct) {
        data['failed_attempts'] = 0;
        data['locked_until_ms'] = 0;
      }
      lease.ensureCurrent();
      await _store.write(key: key, value: jsonEncode(data));
      lease.ensureCurrent();
      return correct;
    } on FormatException {
      return false;
    } finally {
      gate.complete();
    }
  }
}
