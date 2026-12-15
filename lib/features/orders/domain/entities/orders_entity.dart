/// ط§ظ„ط­ط§ظ„ط§طھ ط§ظ„ظ…طھط§ط­ط© ظ„ظ„ط·ظ„ط¨ظٹط©.
enum OrderSubmissionFailureKind {
  offline,
  ambiguous,
  unauthorized,
  forbidden,
  validation,
  conflict,
  rateLimited,
  serverError,
}

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  readyForDelivery,
  outForDelivery,
  delivered,
  cancelled,
}

/// Server-authoritative lifecycle derived from supplier responses,
/// customer selections, and per-recipient fulfillment.
enum OrderAggregateStatus {
  pendingResponses,
  responsesReceived,
  suppliersSelected,
  inFulfillment,
  partiallyCompleted,
  completed,
  cancelled,
  expired,
}

class OrderSupplierEntity {
  const OrderSupplierEntity({required this.id, required this.name});

  /// ط§ظ„ظ…ط¹ط±ظ‘ظپ ط§ظ„ط«ط§ط¨طھ ظ„ظ„ظ…ظˆط±ط¯.
  final String id;

  /// ط§ط³ظ… ط§ظ„ظ…ظˆط±ط¯ ظˆظ‚طھ ط¥ظ†ط´ط§ط، ط§ظ„ط·ظ„ط¨ظٹط©.
  final String name;

  /// ظ‡ظ„ طھظˆط¬ط¯ ط¨ظٹط§ظ†ط§طھ ظ…ظپظٹط¯ط© ظ‚ط§ط¨ظ„ط© ظ„ظ„ط¹ط±ط¶طں
  bool get hasData {
    return id.trim().isNotEmpty || name.trim().isNotEmpty;
  }
}

/// ظ…ظ†طھط¬ ظˆط§ط­ط¯ ط¯ط§ط®ظ„ ط§ظ„ط·ظ„ط¨ظٹط©.
class OrderItemEntity {
  const OrderItemEntity({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.supplierId,
    required this.supplierName,
    this.imageUrl = '',
    this.itemType = 'catalog',
    this.unit,
    this.note,
  });

  final String? productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  /// ط§ظ„ظ…ظˆط±ط¯ ط§ظ„ط®ط§طµ ط¨ظ‡ط°ط§ ط§ظ„ظ…ظ†طھط¬ ط¯ط§ط®ظ„ ط§ظ„ط·ظ„ط¨ظٹط©.
  ///
  /// ظˆط¬ظˆط¯ ط§ظ„ظ…ظˆط±ط¯ ط¹ظ„ظ‰ ظ…ط³طھظˆظ‰ ط§ظ„ط¹ظ†طµط± ظٹط³ظ…ط­ ظ„ظ„ط·ظ„ط¨ظٹط© ط§ظ„ظˆط§ط­ط¯ط©
  /// ط¨ط§ط­طھظˆط§ط، ظ…ظ†طھط¬ط§طھ ظ…ظ† ط¹ط¯ط© ظ…ظˆط±ط¯ظٹظ†.
  final String? supplierId;
  final String itemType;
  final String? unit;
  final String? note;
  final String supplierName;

  final String imageUrl;

  double get totalPrice => unitPrice * quantity;
}

/// ط¨ظٹط§ظ†ط§طھ ط¥ظ†ط´ط§ط، ط·ظ„ط¨ظٹط© ط¬ط¯ظٹط¯ط©.
class CreateOrderRequest {
  CreateOrderRequest({
    required List<OrderItemEntity> items,
    required List<String> supplierIds,
    this.buyerBusinessId = '',
    this.notes = '',
    this.idempotencyKey = '',
  }) : items = List<OrderItemEntity>.unmodifiable(items),
       supplierIds = List<String>.unmodifiable(
         supplierIds.map((id) => id.trim()).toSet().toList()..sort(),
       ) {
    if (items.isEmpty) {
      throw ArgumentError.value(items, 'items', 'Order items cannot be empty.');
    }

    if (supplierIds.isEmpty ||
        supplierIds.any((supplierId) => supplierId.isEmpty)) {
      throw ArgumentError.value(
        supplierIds,
        'supplierIds',
        'Order must target at least one supplier.',
      );
    }
  }

  final List<OrderItemEntity> items;

  /// ط§ظ„ظ…ظˆط±ط¯ ط§ظ„ط°ظٹ ط³طھظڈط±ط³ظ„ ط¥ظ„ظٹظ‡ ط§ظ„ط·ظ„ط¨ظٹط©.
  final List<String> supplierIds;

  final String buyerBusinessId;

  final String notes;

  final String idempotencyKey;

  int get totalQuantity {
    return items.fold(
      0,
      (int total, OrderItemEntity item) => total + item.quantity,
    );
  }

  double get totalPrice {
    return items.fold(
      0,
      (double total, OrderItemEntity item) => total + item.totalPrice,
    );
  }
}

/// ظƒظٹط§ظ† ط§ظ„ط·ظ„ط¨ظٹط© ط§ظ„ظ…ط³طھط®ط¯ظ… ظپظٹ ط·ط¨ظ‚ط© ط§ظ„ط£ط¹ظ…ط§ظ„ ظˆط§ظ„ظˆط§ط¬ظ‡ط©.
class OrderEntity {
  OrderEntity({
    required this.id,
    this.orderNumber,
    this.buyerBusinessId,
    this.buyerBusinessName,
    required this.status,
    this.aggregateStatus = OrderAggregateStatus.pendingResponses,
    required List<OrderItemEntity> items,
    required this.createdAt,
    this.supplier,
    List<OrderSupplierEntity> recipients = const [],
    this.notes = '',
  }) : items = List<OrderItemEntity>.unmodifiable(items),
       recipients = List<OrderSupplierEntity>.unmodifiable(recipients);

  final String id;
  final String? orderNumber;
  final String? buyerBusinessId;
  final String? buyerBusinessName;

  /// Legacy order status retained temporarily for compatibility.
  final OrderStatus status;

  /// Last known server-authoritative aggregate lifecycle.
  final OrderAggregateStatus aggregateStatus;

  final List<OrderItemEntity> items;
  final DateTime createdAt;

  /// ط¨ظٹط§ظ†ط§طھ ط§ظ„ظ…ظˆط±ط¯ ط§ظ„ظ…ط±طھط¨ط· ط¨ط§ظ„ط·ظ„ط¨ظٹط©.
  ///
  /// ط§ط®طھظٹط§ط±ظٹط© ظ„ط¯ط¹ظ… ط§ظ„ط·ظ„ط¨ظٹط§طھ ط§ظ„ظ‚ط¯ظٹظ…ط© ط§ظ„طھظٹ ط£ظڈظ†ط´ط¦طھ ظ‚ط¨ظ„ ط¥ط¶ط§ظپط© ط§ظ„ظ…ظˆط±ط¯.
  final OrderSupplierEntity? supplier;

  final List<OrderSupplierEntity> recipients;

  final String notes;


  int get totalQuantity {
    return items.fold(
      0,
      (int total, OrderItemEntity item) => total + item.quantity,
    );
  }

  double get totalPrice {
    return items.fold(
      0,
      (double total, OrderItemEntity item) => total + item.totalPrice,
    );
  }

  /// ط¥ظ†ط´ط§ط، ظ†ط³ط®ط© ط¬ط¯ظٹط¯ط© ظ…ظ† ط§ظ„ط·ظ„ط¨ظٹط© ظ…ط¹ طھط¹ط¯ظٹظ„ ط§ظ„ط­ظ‚ظˆظ„ ط§ظ„ظ…ط·ظ„ظˆط¨ط© ظپظ‚ط·.
  OrderEntity copyWith({
    String? id,
    String? orderNumber,
    String? buyerBusinessId,
    String? buyerBusinessName,
    OrderStatus? status,
    OrderAggregateStatus? aggregateStatus,
    List<OrderItemEntity>? items,
    DateTime? createdAt,
    OrderSupplierEntity? supplier,
    List<OrderSupplierEntity>? recipients,
    String? notes,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      buyerBusinessId: buyerBusinessId ?? this.buyerBusinessId,
      buyerBusinessName: buyerBusinessName ?? this.buyerBusinessName,
      status: status ?? this.status,
      aggregateStatus: aggregateStatus ?? this.aggregateStatus,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      supplier: supplier ?? this.supplier,
      recipients: recipients ?? this.recipients,
      notes: notes ?? this.notes,
    );
  }
}
