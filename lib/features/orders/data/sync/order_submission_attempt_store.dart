import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

abstract interface class OrderAttemptKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

final class OrderAttemptPersistenceException implements Exception {
  const OrderAttemptPersistenceException(this.cause);

  final Object cause;

  @override
  String toString() => 'Could not persist order submission attempt: $cause';
}

class SecureOrderAttemptKeyValueStore implements OrderAttemptKeyValueStore {
  SecureOrderAttemptKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class InMemoryOrderAttemptKeyValueStore implements OrderAttemptKeyValueStore {
  InMemoryOrderAttemptKeyValueStore([Map<String, String>? backingStore])
    : _store = backingStore ?? <String, String>{};

  final Map<String, String> _store;

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }
}

/// Persists unresolved online order submission attempts so manual retries
/// across restarts reuse the same idempotency key for the same owner,
/// buyer business, cart, and canonical payload.
class OrderSubmissionAttemptStore {
  OrderSubmissionAttemptStore(this._store);

  static const String _storageKeyPrefix = 'talbytk_order_attempt_v1:';

  final OrderAttemptKeyValueStore _store;

  String _scopeKey(String userId, String buyerBusinessId, String cartId) {
    return '$_storageKeyPrefix$userId:$buyerBusinessId:$cartId';
  }

  Future<String> getOrCreateKey({
    required String userId,
    required String buyerBusinessId,
    required String cartId,
    required String payloadHash,
  }) async {
    final key = _scopeKey(userId, buyerBusinessId, cartId);
    late final String? raw;
    try {
      raw = await _store.read(key);
    } catch (error) {
      throw OrderAttemptPersistenceException(error);
    }
    if (raw != null && raw.isNotEmpty) {
      late final Map<String, dynamic> decoded;
      try {
        final value = jsonDecode(raw);
        if (value is! Map<String, dynamic>) {
          throw const FormatException('Invalid stored order attempt.');
        }
        decoded = value;
      } catch (_) {
        throw StateError(
          'An unresolved order submission key is corrupted; manual '
          'reconciliation is required before submitting this cart again.',
        );
      }

      final storedKey = decoded['idempotencyKey'];
      if (storedKey is! String || storedKey.trim().isEmpty) {
        throw StateError(
          'An unresolved order submission has no idempotency key; manual '
          'reconciliation is required before submitting this cart again.',
        );
      }
      if (decoded['payloadHash'] != payloadHash) {
        throw StateError(
          'A previous order submission for this cart is unresolved. '
          'Reconcile it before submitting a changed cart.',
        );
      }
      return storedKey;
    }

    final newKey = const Uuid().v4();
    try {
      await _store.write(
        key,
        jsonEncode(<String, dynamic>{
          'idempotencyKey': newKey,
          'payloadHash': payloadHash,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
        }),
      );
    } catch (error) {
      throw OrderAttemptPersistenceException(error);
    }
    return newKey;
  }

  Future<void> clearAttempt({
    required String userId,
    required String buyerBusinessId,
    required String cartId,
  }) async {
    await _store.delete(_scopeKey(userId, buyerBusinessId, cartId));
  }
}
