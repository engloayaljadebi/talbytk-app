import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../auth/domain/services/account_session_fence.dart';
import '../../domain/entities/orders_entity.dart';
import '../../domain/services/order_id_transition_registry.dart';
import '../datasources/local/orders_local_datasource.dart';
import '../datasources/orders_datasource.dart';
import '../mappers/orders_mapper.dart';
import '../models/orders_model.dart';
import 'order_retry_policy.dart';

final class OrdersSyncCoordinator {
  OrdersSyncCoordinator({
    required this._database,
    required this._localDataSource,
    required this._remoteDataSource,
    this._transitionRegistry,
    required this._sessionFence,
  });

  final AppDatabase _database;
  final AccountSessionFence _sessionFence;
  final OrdersLocalDataSource _localDataSource;
  final OrdersDataSource _remoteDataSource;
  final OrderIdTransitionRegistry? _transitionRegistry;

  bool _isSyncing = false;

  /// Checks whether the signed-in account has a create operation eligible
  /// for retry now. This does not contact the network or mutate the Outbox.
  Future<bool> hasDuePendingOrders() async {
    AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return false;
    }

    final now = DateTime.now().toUtc();
    final operation =
        await (_database.select(_database.syncOperations)
              ..where(
                (table) =>
                    table.entityType.equals('order') &
                    table.operation.equals('create') &
                    table.ownerUserId.equals(lease.ownerUserId) &
                    (table.status.equals(SyncOperationStatuses.pending) |
                        table.status.equals(SyncOperationStatuses.retrying)) &
                    (table.nextAttemptAt.isNull() |
                        table.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..limit(1))
            .getSingleOrNull();

    lease.ensureCurrent();
    return operation != null;
  }

  Future<bool> hasPermanentFailure(String orderId) async {
    final status = await _localDataSource.getCreateSyncStatus(orderId);
    return status == SyncOperationStatuses.permanentFailure;
  }

  Future<Map<String, OrderEntity>> syncPendingOrders() async {
    if (_isSyncing) {
      return const <String, OrderEntity>{};
    }

    AccountSessionLease lease;

    try {
      lease = _sessionFence.capture();
    } on StateError {
      // No authenticated account: do not touch pending operations.
      return const <String, OrderEntity>{};
    }

    _isSyncing = true;

    try {
      final synchronized = <String, OrderEntity>{};
      final DateTime now = DateTime.now().toUtc();

      final List<SyncOperation> operations =
          await (_database.select(_database.syncOperations)
                ..where(
                  (SyncOperations table) =>
                      table.entityType.equals('order') &
                      table.operation.equals('create') &
                      table.ownerUserId.equals(lease.ownerUserId) &
                      (table.status.equals(SyncOperationStatuses.pending) |
                          table.status.equals(SyncOperationStatuses.retrying)) &
                      (table.nextAttemptAt.isNull() |
                          table.nextAttemptAt.isSmallerOrEqualValue(now)),
                )
                ..orderBy([
                  (SyncOperations table) => OrderingTerm.asc(table.createdAt),
                ]))
              .get();

      lease.ensureCurrent();

      for (final SyncOperation operation in operations) {
        if (!lease.isCurrent) break;
        try {
          final order = await _syncCreate(operation, lease);
          if (order != null) {
            synchronized[operation.entityId] = OrdersMapper.toEntity(order);
          }
          if (!lease.isCurrent) break;
        } on DioException catch (error) {
          if (error.response?.statusCode == 401) {
            break;
          }
          rethrow;
        }
      }
      return Map<String, OrderEntity>.unmodifiable(synchronized);
    } finally {
      _isSyncing = false;
    }
  }

  Future<OrderModel?> _syncCreate(
    SyncOperation operation,
    AccountSessionLease lease,
  ) async {
    lease.ensureCurrent();

    if (operation.ownerUserId != lease.ownerUserId) {
      return null;
    }

    final ownedOrder =
        await (_database.select(_database.orderRecords)..where(
              (table) =>
                  table.id.equals(operation.entityId) &
                  table.ownerUserId.equals(lease.ownerUserId),
            ))
            .getSingleOrNull();

    lease.ensureCurrent();

    if (ownedOrder == null) {
      return null;
    }

    final int attempts = operation.attempts + 1;

    late final CreateOrderModel request;

    try {
      // فشل فك الـpayload مشكلة محلية نهائية:
      // إعادة إرسال نفس JSON التالف لاحقًا لن تجعله صالحًا.
      request = _decodeCreatePayload(operation.payloadJson);
    } catch (error) {
      lease.ensureCurrent();

      await _localDataSource.markCreateSyncPermanentFailure(
        operationId: operation.id,
        attempts: attempts,
        error: error,
      );

      return null;
    }

    try {
      lease.ensureCurrent();

      final OrderModel remoteOrder = await _remoteDataSource.createOrder(
        request,
      );

      lease.ensureCurrent();

      // إذا فشل reconciliation بعد قبول السيرفر نبقي العملية Retryable.
      // replay بنفس idempotency key يعيد نفس Order بدل إنشاء duplicate.
      final reconciledOrder = await _localDataSource.completeCreateSync(
        localOrderId: operation.entityId,
        operationId: operation.id,
        remoteOrder: remoteOrder,
      );

      lease.ensureCurrent();

      _transitionRegistry?.registerTransition(
        localOrderId: operation.entityId,
        serverOrderId: remoteOrder.id,
      );
      return reconciledOrder;
    } catch (error) {
      // A late response belongs to the old account. Leave its Outbox intact
      // and stop silently; never reconcile or retry using the new session.
      if (!lease.isCurrent) return null;

      if (error is DioException && error.response?.statusCode == 401) {
        // The auth interceptor may have already invalidated the session.
        // In that case preserve the queued operation exactly as it was and
        // propagate the 401 to stop this batch without a cross-account write.
        if (lease.isCurrent) {
          try {
            await _localDataSource.markCreateSyncRetry(
              operationId: operation.id,
              attempts: attempts,
              error: error,
              nextAttemptAt: DateTime.now().toUtc().add(
                OrderRetryPolicy.backoff(attempts),
              ),
            );
          } on StateError {
            // The session can also expire during the awaited DB transaction.
            // Its ownership checks roll the transaction back in that case.
            if (lease.isCurrent) rethrow;
          }
        }
        rethrow;
      }

      lease.ensureCurrent();

      if (_isPermanentRemoteFailure(error)) {
        await _localDataSource.markCreateSyncPermanentFailure(
          operationId: operation.id,
          attempts: attempts,
          error: error,
        );

        return null;
      }

      // أخطاء الاتصال، 408/429/5xx، والنتائج الغامضة تبقى Retryable.
      await _localDataSource.markCreateSyncRetry(
        operationId: operation.id,
        attempts: attempts,
        error: error,
        nextAttemptAt: OrderRetryPolicy.nextAttemptAt(
          error: error,
          attempts: attempts,
        ),
      );
      return null;
    }
  }

  bool _isPermanentRemoteFailure(Object error) {
    if (error is! DioException || error.type != DioExceptionType.badResponse) {
      return false;
    }

    final int? statusCode = error.response?.statusCode;

    if (statusCode == null) {
      return false;
    }

    // 408 و429 حالات مؤقتة بطبيعتها، لذلك تبقى Retryable.
    return statusCode >= 400 &&
        statusCode < 500 &&
        statusCode != 408 &&
        statusCode != 429;
  }

  CreateOrderModel _decodeCreatePayload(String payloadJson) {
    final Object? decoded = jsonDecode(payloadJson);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid order Outbox payload.');
    }

    final Object? rawIdempotencyKey = decoded['idempotencyKey'];

    if (rawIdempotencyKey is! String || rawIdempotencyKey.trim().isEmpty) {
      throw const FormatException(
        'Order Outbox payload has no idempotency key.',
      );
    }

    final Object? rawItems = decoded['items'];

    if (rawItems is! List || rawItems.isEmpty) {
      throw const FormatException('Order Outbox payload has no items.');
    }

    final Object? rawSupplierIds = decoded['supplierIds'];

    final List<String> supplierIds;

    if (rawSupplierIds == null) {
      // Compatibility for create operations queued before explicit recipients.
      supplierIds =
          rawItems
              .map((Object? rawItem) {
                if (rawItem is! Map<String, dynamic>) {
                  throw const FormatException('Invalid order Outbox item.');
                }

                final Object? rawSupplierId = rawItem['supplierId'];

                if (rawSupplierId is! String || rawSupplierId.trim().isEmpty) {
                  throw const FormatException(
                    'Legacy order Outbox item has no supplier id.',
                  );
                }

                return rawSupplierId.trim();
              })
              .toSet()
              .toList()
            ..sort();
    } else {
      if (rawSupplierIds is! List || rawSupplierIds.isEmpty) {
        throw const FormatException(
          'Order Outbox payload has no supplier ids.',
        );
      }

      supplierIds =
          rawSupplierIds
              .map((Object? rawSupplierId) {
                if (rawSupplierId is! String || rawSupplierId.trim().isEmpty) {
                  throw const FormatException(
                    'Invalid order Outbox supplier id.',
                  );
                }

                return rawSupplierId.trim();
              })
              .toSet()
              .toList()
            ..sort();
    }
    return CreateOrderModel(
      idempotencyKey: rawIdempotencyKey.trim(),
      notes: decoded['notes'] as String? ?? '',
      supplierIds: supplierIds,
      buyerBusinessId: decoded['buyerBusinessId'] as String? ?? '',
      items: rawItems
          .map((Object? rawItem) {
            if (rawItem is! Map<String, dynamic>) {
              throw const FormatException('Invalid order Outbox item.');
            }

            final itemType = rawItem['itemType'] as String? ?? 'catalog';

            if (itemType != 'catalog' && itemType != 'manual') {
              throw const FormatException('Invalid order Outbox item type.');
            }

            return OrderItemModel(
              itemType: itemType,
              productId: itemType == 'manual'
                  ? null
                  : rawItem['productId'] as String,
              unit: rawItem['unit'] as String?,
              note: rawItem['note'] as String?,
              productName: rawItem['productName'] as String,
              unitPrice: (rawItem['unitPrice'] as num).toDouble(),
              quantity: rawItem['quantity'] as int,
              supplierId: itemType == 'manual'
                  ? null
                  : rawItem['supplierId'] as String,
              supplierName: rawItem['supplierName'] as String? ?? '',
              imageUrl: rawItem['imageUrl'] as String? ?? '',
            );
          })
          .toList(growable: false),
    );
  }
}
