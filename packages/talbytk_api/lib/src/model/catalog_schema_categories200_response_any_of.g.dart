// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_categories200_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaCategories200ResponseAnyOf
    extends CatalogSchemaCategories200ResponseAnyOf {
  @override
  final BuiltList<CatalogSchemaCategories200ResponseAnyOfDataInner> data;

  factory _$CatalogSchemaCategories200ResponseAnyOf(
          [void Function(CatalogSchemaCategories200ResponseAnyOfBuilder)?
              updates]) =>
      (CatalogSchemaCategories200ResponseAnyOfBuilder()..update(updates))
          ._build();

  _$CatalogSchemaCategories200ResponseAnyOf._({required this.data}) : super._();
  @override
  CatalogSchemaCategories200ResponseAnyOf rebuild(
          void Function(CatalogSchemaCategories200ResponseAnyOfBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaCategories200ResponseAnyOfBuilder toBuilder() =>
      CatalogSchemaCategories200ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaCategories200ResponseAnyOf &&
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
            r'CatalogSchemaCategories200ResponseAnyOf')
          ..add('data', data))
        .toString();
  }
}

class CatalogSchemaCategories200ResponseAnyOfBuilder
    implements
        Builder<CatalogSchemaCategories200ResponseAnyOf,
            CatalogSchemaCategories200ResponseAnyOfBuilder> {
  _$CatalogSchemaCategories200ResponseAnyOf? _$v;

  ListBuilder<CatalogSchemaCategories200ResponseAnyOfDataInner>? _data;
  ListBuilder<CatalogSchemaCategories200ResponseAnyOfDataInner> get data =>
      _$this._data ??=
          ListBuilder<CatalogSchemaCategories200ResponseAnyOfDataInner>();
  set data(
          ListBuilder<CatalogSchemaCategories200ResponseAnyOfDataInner>?
              data) =>
      _$this._data = data;

  CatalogSchemaCategories200ResponseAnyOfBuilder() {
    CatalogSchemaCategories200ResponseAnyOf._defaults(this);
  }

  CatalogSchemaCategories200ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaCategories200ResponseAnyOf other) {
    _$v = other as _$CatalogSchemaCategories200ResponseAnyOf;
  }

  @override
  void update(
      void Function(CatalogSchemaCategories200ResponseAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaCategories200ResponseAnyOf build() => _build();

  _$CatalogSchemaCategories200ResponseAnyOf _build() {
    _$CatalogSchemaCategories200ResponseAnyOf _$result;
    try {
      _$result = _$v ??
          _$CatalogSchemaCategories200ResponseAnyOf._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CatalogSchemaCategories200ResponseAnyOf',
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
