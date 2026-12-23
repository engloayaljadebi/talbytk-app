// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_resource_attributes_inner_value.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductResourceAttributesInnerValue
    extends ProductResourceAttributesInnerValue {
  @override
  final AnyOf anyOf;

  factory _$ProductResourceAttributesInnerValue(
          [void Function(ProductResourceAttributesInnerValueBuilder)?
              updates]) =>
      (ProductResourceAttributesInnerValueBuilder()..update(updates))._build();

  _$ProductResourceAttributesInnerValue._({required this.anyOf}) : super._();
  @override
  ProductResourceAttributesInnerValue rebuild(
          void Function(ProductResourceAttributesInnerValueBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductResourceAttributesInnerValueBuilder toBuilder() =>
      ProductResourceAttributesInnerValueBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductResourceAttributesInnerValue && anyOf == other.anyOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, anyOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductResourceAttributesInnerValue')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class ProductResourceAttributesInnerValueBuilder
    implements
        Builder<ProductResourceAttributesInnerValue,
            ProductResourceAttributesInnerValueBuilder> {
  _$ProductResourceAttributesInnerValue? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  ProductResourceAttributesInnerValueBuilder() {
    ProductResourceAttributesInnerValue._defaults(this);
  }

  ProductResourceAttributesInnerValueBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductResourceAttributesInnerValue other) {
    _$v = other as _$ProductResourceAttributesInnerValue;
  }

  @override
  void update(
      void Function(ProductResourceAttributesInnerValueBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductResourceAttributesInnerValue build() => _build();

  _$ProductResourceAttributesInnerValue _build() {
    final _$result = _$v ??
        _$ProductResourceAttributesInnerValue._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'ProductResourceAttributesInnerValue', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
