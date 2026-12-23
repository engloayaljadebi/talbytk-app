// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_categories200_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaCategories200ResponseAnyOf1
    extends CatalogSchemaCategories200ResponseAnyOf1 {
  @override
  final BuiltList<String> data;

  factory _$CatalogSchemaCategories200ResponseAnyOf1(
          [void Function(CatalogSchemaCategories200ResponseAnyOf1Builder)?
              updates]) =>
      (CatalogSchemaCategories200ResponseAnyOf1Builder()..update(updates))
          ._build();

  _$CatalogSchemaCategories200ResponseAnyOf1._({required this.data})
      : super._();
  @override
  CatalogSchemaCategories200ResponseAnyOf1 rebuild(
          void Function(CatalogSchemaCategories200ResponseAnyOf1Builder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaCategories200ResponseAnyOf1Builder toBuilder() =>
      CatalogSchemaCategories200ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaCategories200ResponseAnyOf1 &&
        data == other.data;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'CatalogSchemaCategories200ResponseAnyOf1')
          ..add('data', data))
        .toString();
  }
}

class CatalogSchemaCategories200ResponseAnyOf1Builder
    implements
        Builder<CatalogSchemaCategories200ResponseAnyOf1,
            CatalogSchemaCategories200ResponseAnyOf1Builder> {
  _$CatalogSchemaCategories200ResponseAnyOf1? _$v;

  ListBuilder<String>? _data;
  ListBuilder<String> get data => _$this._data ??= ListBuilder<String>();
  set data(ListBuilder<String>? data) => _$this._data = data;

  CatalogSchemaCategories200ResponseAnyOf1Builder() {
    CatalogSchemaCategories200ResponseAnyOf1._defaults(this);
  }

  CatalogSchemaCategories200ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaCategories200ResponseAnyOf1 other) {
    _$v = other as _$CatalogSchemaCategories200ResponseAnyOf1;
  }

  @override
  void update(
      void Function(CatalogSchemaCategories200ResponseAnyOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaCategories200ResponseAnyOf1 build() => _build();

  _$CatalogSchemaCategories200ResponseAnyOf1 _build() {
    _$CatalogSchemaCategories200ResponseAnyOf1 _$result;
    try {
      _$result = _$v ??
          _$CatalogSchemaCategories200ResponseAnyOf1._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CatalogSchemaCategories200ResponseAnyOf1',
            _$failedField,
            e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
