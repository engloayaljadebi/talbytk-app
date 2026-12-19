import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/orders/data/datasources/local/orders_local_datasource.dart';
import 'package:talbytk/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import '../../../../support/legacy_order_test_fence.dart';

void main() {
  test(
    'submission is queued durably even when no remote source is available',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final fence = createLegacyOrderTestFence();
      final local = OrdersLocalDataSource(database, sessionFence: fence);
      final repository = OrdersRepositoryImpl(local, sessionFence: fence);

      final created = await repository.createOrder(
        CreateOrderRequest(
          buyerBusinessId: 'buyer-business-1',
          supplierIds: const ['supplier-1'],
          notes: 'Preserved note',
          idempotencyKey: 'durable-key',
          items: const [
            OrderItemEntity(
              productId: 'product-1',
              productName: 'Product 1',
              unitPrice: 10,
              quantity: 2,
              supplierId: 'supplier-1',
              supplierName: 'Supplier 1',
            ),
          ],
        ),
      );

      expect(created.id, startsWith('local-order-'));
      expect(created.notes, 'Preserved note');
      final operation = await database
          .select(database.syncOperations)
          .getSingle();
      final payload = jsonDecode(operation.payloadJson) as Map<String, dynamic>;
      expect(payload['idempotencyKey'], 'durable-key');
      expect(payload['buyerBusinessId'], 'buyer-business-1');
      expect(payload['notes'], 'Preserved note');
      expect((await local.getOrders()).single.id, created.id);
    },
  );
}
