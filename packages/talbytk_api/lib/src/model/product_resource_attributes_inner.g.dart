// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_resource_attributes_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductResourceAttributesInner extends ProductResourceAttributesInner {
  @override
  final String attributeId;
  @override
  final String? code;
  @override
  final String? nameAr;
  @override
  final String? dataType;
  @override
  final String? unit;
  @override
  final ProductResourceAttributesInnerValue? value;

  factory _$ProductResourceAttributesInner(
          [void Function(ProductResourceAttributesInnerBuilder)? updates]) =>
      (ProductResourceAttributesInnerBuilder()..update(updates))._build();

  _$ProductResourceAttributesInner._(
      {required this.attributeId,
      this.code,
      this.nameAr,
      this.dataType,
      this.unit,
      this.value})
      : super._();
  @override
  ProductResourceAttributesInner rebuild(
          void Function(ProductResourceAttributesInnerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductResourceAttributesInnerBuilder toBuilder() =>
      ProductResourceAttributesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductResourceAttributesInner &&
        attributeId == other.attributeId &&
        code == other.code &&
        nameAr == other.nameAr &&
        dataType == other.dataType &&
        unit == other.unit &&
        value == other.value;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attributeId.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jc(_$hash, dataType.hashCode);
    _$hash = $jc(_$hash, unit.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductResourceAttributesInner')
          ..add('attributeId', attributeId)
          ..add('code', code)
          ..add('nameAr', nameAr)
          ..add('dataType', dataType)
          ..add('unit', unit)
          ..add('value', value))
        .toString();
  }
}

class ProductResourceAttributesInnerBuilder
    implements
        Builder<ProductResourceAttributesInner,
            ProductResourceAttributesInnerBuilder> {
  _$ProductResourceAttributesInner? _$v;

  String? _attributeId;
  String? get attributeId => _$this._attributeId;
  set attributeId(String? attributeId) => _$this._attributeId = attributeId;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  String? _dataType;
  String? get dataType => _$this._dataType;
  set dataType(String? dataType) => _$this._dataType = dataType;

  String? _unit;
  String? get unit => _$this._unit;
  set unit(String? unit) => _$this._unit = unit;

  ProductResourceAttributesInnerValueBuilder? _value;
  ProductResourceAttributesInnerValueBuilder get value =>
      _$this._value ??= ProductResourceAttributesInnerValueBuilder();
  set value(ProductResourceAttributesInnerValueBuilder? value) =>
      _$this._value = value;

  ProductResourceAttributesInnerBuilder() {
    ProductResourceAttributesInner._defaults(this);
  }

  ProductResourceAttributesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attributeId = $v.attributeId;
      _code = $v.code;
      _nameAr = $v.nameAr;
      _dataType = $v.dataType;
      _unit = $v.unit;
      _value = $v.value?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductResourceAttributesInner other) {
    _$v = other as _$ProductResourceAttributesInner;
  }

  @override
  void update(void Function(ProductResourceAttributesInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductResourceAttributesInner build() => _build();

  _$ProductResourceAttributesInner _build() {
    _$ProductResourceAttributesInner _$result;
    try {
      _$result = _$v ??
          _$ProductResourceAttributesInner._(
            attributeId: BuiltValueNullFieldError.checkNotNull(
                attributeId, r'ProductResourceAttributesInner', 'attributeId'),
            code: code,
            nameAr: nameAr,
            dataType: dataType,
            unit: unit,
            value: _value?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'value';
        _value?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProductResourceAttributesInner', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
