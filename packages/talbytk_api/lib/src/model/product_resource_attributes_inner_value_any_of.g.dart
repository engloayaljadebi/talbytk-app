// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_resource_attributes_inner_value_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductResourceAttributesInnerValueAnyOf
    extends ProductResourceAttributesInnerValueAnyOf {
  @override
  final String id;
  @override
  final String? code;
  @override
  final String? labelAr;

  factory _$ProductResourceAttributesInnerValueAnyOf(
          [void Function(ProductResourceAttributesInnerValueAnyOfBuilder)?
              updates]) =>
      (ProductResourceAttributesInnerValueAnyOfBuilder()..update(updates))
          ._build();

  _$ProductResourceAttributesInnerValueAnyOf._(
      {required this.id, this.code, this.labelAr})
      : super._();
  @override
  ProductResourceAttributesInnerValueAnyOf rebuild(
          void Function(ProductResourceAttributesInnerValueAnyOfBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductResourceAttributesInnerValueAnyOfBuilder toBuilder() =>
      ProductResourceAttributesInnerValueAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductResourceAttributesInnerValueAnyOf &&
        id == other.id &&
        code == other.code &&
        labelAr == other.labelAr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, labelAr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'ProductResourceAttributesInnerValueAnyOf')
          ..add('id', id)
          ..add('code', code)
          ..add('labelAr', labelAr))
        .toString();
  }
}

class ProductResourceAttributesInnerValueAnyOfBuilder
    implements
        Builder<ProductResourceAttributesInnerValueAnyOf,
            ProductResourceAttributesInnerValueAnyOfBuilder> {
  _$ProductResourceAttributesInnerValueAnyOf? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _labelAr;
  String? get labelAr => _$this._labelAr;
  set labelAr(String? labelAr) => _$this._labelAr = labelAr;

  ProductResourceAttributesInnerValueAnyOfBuilder() {
    ProductResourceAttributesInnerValueAnyOf._defaults(this);
  }

  ProductResourceAttributesInnerValueAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _code = $v.code;
      _labelAr = $v.labelAr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductResourceAttributesInnerValueAnyOf other) {
    _$v = other as _$ProductResourceAttributesInnerValueAnyOf;
  }

  @override
  void update(
      void Function(ProductResourceAttributesInnerValueAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductResourceAttributesInnerValueAnyOf build() => _build();

  _$ProductResourceAttributesInnerValueAnyOf _build() {
    final _$result = _$v ??
        _$ProductResourceAttributesInnerValueAnyOf._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ProductResourceAttributesInnerValueAnyOf', 'id'),
          code: code,
          labelAr: labelAr,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
