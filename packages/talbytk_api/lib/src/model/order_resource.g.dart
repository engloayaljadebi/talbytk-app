// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderResource extends OrderResource {
  @override
  final String id;
  @override
  final String? buyerBusinessId;
  @override
  final String? buyerBusinessName;
  @override
  final BuiltList<OrderRecipientSummaryResource>? recipients;
  @override
  final String? orderNumber;
  @override
  final String status;
  @override
  final OrderAggregateStatus aggregateStatus;
  @override
  final String? notes;
  @override
  final BuiltList<OrderItemResource> items;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  factory _$OrderResource([void Function(OrderResourceBuilder)? updates]) =>
      (OrderResourceBuilder()..update(updates))._build();

  _$OrderResource._(
      {required this.id,
      this.buyerBusinessId,
      this.buyerBusinessName,
      this.recipients,
      this.orderNumber,
      required this.status,
      required this.aggregateStatus,
      this.notes,
      required this.items,
      this.createdAt,
      this.updatedAt})
      : super._();
  @override
  OrderResource rebuild(void Function(OrderResourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrderResourceBuilder toBuilder() => OrderResourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderResource &&
        id == other.id &&
        buyerBusinessId == other.buyerBusinessId &&
        buyerBusinessName == other.buyerBusinessName &&
        recipients == other.recipients &&
        orderNumber == other.orderNumber &&
        status == other.status &&
        aggregateStatus == other.aggregateStatus &&
        notes == other.notes &&
        items == other.items &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, buyerBusinessId.hashCode);
    _$hash = $jc(_$hash, buyerBusinessName.hashCode);
    _$hash = $jc(_$hash, recipients.hashCode);
    _$hash = $jc(_$hash, orderNumber.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, aggregateStatus.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderResource')
          ..add('id', id)
          ..add('buyerBusinessId', buyerBusinessId)
          ..add('buyerBusinessName', buyerBusinessName)
          ..add('recipients', recipients)
          ..add('orderNumber', orderNumber)
          ..add('status', status)
          ..add('aggregateStatus', aggregateStatus)
          ..add('notes', notes)
          ..add('items', items)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class OrderResourceBuilder
    implements Builder<OrderResource, OrderResourceBuilder> {
  _$OrderResource? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _buyerBusinessId;
  String? get buyerBusinessId => _$this._buyerBusinessId;
  set buyerBusinessId(String? buyerBusinessId) =>
      _$this._buyerBusinessId = buyerBusinessId;

  String? _buyerBusinessName;
  String? get buyerBusinessName => _$this._buyerBusinessName;
  set buyerBusinessName(String? buyerBusinessName) =>
      _$this._buyerBusinessName = buyerBusinessName;

  ListBuilder<OrderRecipientSummaryResource>? _recipients;
  ListBuilder<OrderRecipientSummaryResource> get recipients =>
      _$this._recipients ??= ListBuilder<OrderRecipientSummaryResource>();
  set recipients(ListBuilder<OrderRecipientSummaryResource>? recipients) =>
      _$this._recipients = recipients;

  String? _orderNumber;
  String? get orderNumber => _$this._orderNumber;
  set orderNumber(String? orderNumber) => _$this._orderNumber = orderNumber;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  OrderAggregateStatus? _aggregateStatus;
  OrderAggregateStatus? get aggregateStatus => _$this._aggregateStatus;
  set aggregateStatus(OrderAggregateStatus? aggregateStatus) =>
      _$this._aggregateStatus = aggregateStatus;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  ListBuilder<OrderItemResource>? _items;
  ListBuilder<OrderItemResource> get items =>
      _$this._items ??= ListBuilder<OrderItemResource>();
  set items(ListBuilder<OrderItemResource>? items) => _$this._items = items;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  OrderResourceBuilder() {
    OrderResource._defaults(this);
  }

  OrderResourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _buyerBusinessId = $v.buyerBusinessId;
      _buyerBusinessName = $v.buyerBusinessName;
      _recipients = $v.recipients?.toBuilder();
      _orderNumber = $v.orderNumber;
      _status = $v.status;
      _aggregateStatus = $v.aggregateStatus;
      _notes = $v.notes;
      _items = $v.items.toBuilder();
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderResource other) {
    _$v = other as _$OrderResource;
  }

  @override
  void update(void Function(OrderResourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderResource build() => _build();

  _$OrderResource _build() {
    _$OrderResource _$result;
    try {
      _$result = _$v ??
          _$OrderResource._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'OrderResource', 'id'),
            buyerBusinessId: buyerBusinessId,
            buyerBusinessName: buyerBusinessName,
            recipients: _recipients?.build(),
            orderNumber: orderNumber,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'OrderResource', 'status'),
            aggregateStatus: BuiltValueNullFieldError.checkNotNull(
                aggregateStatus, r'OrderResource', 'aggregateStatus'),
            notes: notes,
            items: items.build(),
            createdAt: createdAt,
            updatedAt: updatedAt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'recipients';
        _recipients?.build();

        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OrderResource', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
