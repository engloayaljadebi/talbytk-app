// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_product_request_attributes_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateProductRequestAttributesInner
    extends CreateProductRequestAttributesInner {
  @override
  final String? attributeId;
  @override
  final String value;

  factory _$CreateProductRequestAttributesInner(
          [void Function(CreateProductRequestAttributesInnerBuilder)?
              updates]) =>
      (CreateProductRequestAttributesInnerBuilder()..update(updates))._build();

  _$CreateProductRequestAttributesInner._(
      {this.attributeId, required this.value})
      : super._();
  @override
  CreateProductRequestAttributesInner rebuild(
          void Function(CreateProductRequestAttributesInnerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateProductRequestAttributesInnerBuilder toBuilder() =>
      CreateProductRequestAttributesInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateProductRequestAttributesInner &&
        attributeId == other.attributeId &&
        value == other.value;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attributeId.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateProductRequestAttributesInner')
          ..add('attributeId', attributeId)
          ..add('value', value))
        .toString();
  }
}

class CreateProductRequestAttributesInnerBuilder
    implements
        Builder<CreateProductRequestAttributesInner,
            CreateProductRequestAttributesInnerBuilder> {
  _$CreateProductRequestAttributesInner? _$v;

  String? _attributeId;
  String? get attributeId => _$this._attributeId;
  set attributeId(String? attributeId) => _$this._attributeId = attributeId;

  String? _value;
  String? get value => _$this._value;
  set value(String? value) => _$this._value = value;

  CreateProductRequestAttributesInnerBuilder() {
    CreateProductRequestAttributesInner._defaults(this);
  }

  CreateProductRequestAttributesInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attributeId = $v.attributeId;
      _value = $v.value;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateProductRequestAttributesInner other) {
    _$v = other as _$CreateProductRequestAttributesInner;
  }

  @override
  void update(
      void Function(CreateProductRequestAttributesInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateProductRequestAttributesInner build() => _build();

  _$CreateProductRequestAttributesInner _build() {
    final _$result = _$v ??
        _$CreateProductRequestAttributesInner._(
          attributeId: attributeId,
          value: BuiltValueNullFieldError.checkNotNull(
              value, r'CreateProductRequestAttributesInner', 'value'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
