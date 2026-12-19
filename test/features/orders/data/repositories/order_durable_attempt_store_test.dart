import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/orders/data/sync/order_submission_attempt_store.dart';

void main() {
  test(
    'reuses same idempotency key across restarts for identical payload',
    () async {
      final backingStore = <String, String>{};
      final store1 = OrderSubmissionAttemptStore(
        InMemoryOrderAttemptKeyValueStore(backingStore),
      );

      final key1 = await store1.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'hash-abc',
      );

      final store2 = OrderSubmissionAttemptStore(
        InMemoryOrderAttemptKeyValueStore(backingStore),
      );
      final key2 = await store2.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'hash-abc',
      );

      expect(key2, key1);
    },
  );

  test(
    'isolates attempts across accounts, businesses, and modified payloads',
    () async {
      final store = OrderSubmissionAttemptStore(
        InMemoryOrderAttemptKeyValueStore(),
      );

      final keyA = await store.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'hash-1',
      );
      final keyB = await store.getOrCreateKey(
        userId: 'user-B',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'hash-1',
      );
      final keyBiz2 = await store.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-2',
        cartId: 'cart-1',
        payloadHash: 'hash-1',
      );
      expect(keyB, isNot(keyA));
      expect(keyBiz2, isNot(keyA));
      await expectLater(
        store.getOrCreateKey(
          userId: 'user-A',
          buyerBusinessId: 'biz-1',
          cartId: 'cart-1',
          payloadHash: 'hash-2',
        ),
        throwsStateError,
      );
    },
  );

  test('clears attempt after confirmed completion', () async {
    final store = OrderSubmissionAttemptStore(
      InMemoryOrderAttemptKeyValueStore(),
    );

    final key1 = await store.getOrCreateKey(
      userId: 'user-A',
      buyerBusinessId: 'biz-1',
      cartId: 'cart-1',
      payloadHash: 'hash-1',
    );

    await store.clearAttempt(
      userId: 'user-A',
      buyerBusinessId: 'biz-1',
      cartId: 'cart-1',
    );

    final key2 = await store.getOrCreateKey(
      userId: 'user-A',
      buyerBusinessId: 'biz-1',
      cartId: 'cart-1',
      payloadHash: 'hash-1',
    );

    expect(key2, isNot(key1));
  });

  test(
    'does not rotate a key when an unresolved cart payload changes',
    () async {
      final backingStore = <String, String>{};
      final attempts = OrderSubmissionAttemptStore(
        InMemoryOrderAttemptKeyValueStore(backingStore),
      );
      final key = await attempts.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'first-payload',
      );

      await expectLater(
        attempts.getOrCreateKey(
          userId: 'user-A',
          buyerBusinessId: 'biz-1',
          cartId: 'cart-1',
          payloadHash: 'changed-payload',
        ),
        throwsStateError,
      );

      expect(backingStore.values.single, contains(key));
    },
  );

  test(
    'does not replace a corrupted unresolved key with a fresh key',
    () async {
      final backingStore = <String, String>{};
      final attempts = OrderSubmissionAttemptStore(
        InMemoryOrderAttemptKeyValueStore(backingStore),
      );
      await attempts.getOrCreateKey(
        userId: 'user-A',
        buyerBusinessId: 'biz-1',
        cartId: 'cart-1',
        payloadHash: 'first-payload',
      );
      final storageKey = backingStore.keys.single;
      backingStore[storageKey] = '{invalid';

      await expectLater(
        attempts.getOrCreateKey(
          userId: 'user-A',
          buyerBusinessId: 'biz-1',
          cartId: 'cart-1',
          payloadHash: 'first-payload',
        ),
        throwsStateError,
      );

      expect(backingStore[storageKey], '{invalid');
    },
  );
}
