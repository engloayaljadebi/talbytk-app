// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_recipient_summary_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderRecipientSummaryResource extends OrderRecipientSummaryResource {
  @override
  final String supplierId;
  @override
  final String supplierName;

  factory _$OrderRecipientSummaryResource(
          [void Function(OrderRecipientSummaryResourceBuilder)? updates]) =>
      (OrderRecipientSummaryResourceBuilder()..update(updates))._build();

  _$OrderRecipientSummaryResource._(
      {required this.supplierId, required this.supplierName})
      : super._();
  @override
  OrderRecipientSummaryResource rebuild(
          void Function(OrderRecipientSummaryResourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrderRecipientSummaryResourceBuilder toBuilder() =>
      OrderRecipientSummaryResourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderRecipientSummaryResource &&
        supplierId == other.supplierId &&
        supplierName == other.supplierName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, supplierId.hashCode);
    _$hash = $jc(_$hash, supplierName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderRecipientSummaryResource')
          ..add('supplierId', supplierId)
          ..add('supplierName', supplierName))
        .toString();
  }
}

class OrderRecipientSummaryResourceBuilder
    implements
        Builder<OrderRecipientSummaryResource,
            OrderRecipientSummaryResourceBuilder> {
  _$OrderRecipientSummaryResource? _$v;

  String? _supplierId;
  String? get supplierId => _$this._supplierId;
  set supplierId(String? supplierId) => _$this._supplierId = supplierId;

  String? _supplierName;
  String? get supplierName => _$this._supplierName;
  set supplierName(String? supplierName) => _$this._supplierName = supplierName;

  OrderRecipientSummaryResourceBuilder() {
    OrderRecipientSummaryResource._defaults(this);
  }

  OrderRecipientSummaryResourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _supplierId = $v.supplierId;
      _supplierName = $v.supplierName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderRecipientSummaryResource other) {
    _$v = other as _$OrderRecipientSummaryResource;
  }

  @override
  void update(void Function(OrderRecipientSummaryResourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderRecipientSummaryResource build() => _build();

  _$OrderRecipientSummaryResource _build() {
    final _$result = _$v ??
        _$OrderRecipientSummaryResource._(
          supplierId: BuiltValueNullFieldError.checkNotNull(
              supplierId, r'OrderRecipientSummaryResource', 'supplierId'),
          supplierName: BuiltValueNullFieldError.checkNotNull(
              supplierName, r'OrderRecipientSummaryResource', 'supplierName'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
