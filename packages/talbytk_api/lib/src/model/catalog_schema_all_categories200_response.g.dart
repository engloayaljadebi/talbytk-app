// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_all_categories200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaAllCategories200Response
    extends CatalogSchemaAllCategories200Response {
  @override
  final BuiltList<CatalogSchemaAllCategories200ResponseDataInner> data;

  factory _$CatalogSchemaAllCategories200Response(
          [void Function(CatalogSchemaAllCategories200ResponseBuilder)?
              updates]) =>
      (CatalogSchemaAllCategories200ResponseBuilder()..update(updates))
          ._build();

  _$CatalogSchemaAllCategories200Response._({required this.data}) : super._();
  @override
  CatalogSchemaAllCategories200Response rebuild(
          void Function(CatalogSchemaAllCategories200ResponseBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaAllCategories200ResponseBuilder toBuilder() =>
      CatalogSchemaAllCategories200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaAllCategories200Response && data == other.data;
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
            r'CatalogSchemaAllCategories200Response')
          ..add('data', data))
        .toString();
  }
}

class CatalogSchemaAllCategories200ResponseBuilder
    implements
        Builder<CatalogSchemaAllCategories200Response,
            CatalogSchemaAllCategories200ResponseBuilder> {
  _$CatalogSchemaAllCategories200Response? _$v;

  ListBuilder<CatalogSchemaAllCategories200ResponseDataInner>? _data;
  ListBuilder<CatalogSchemaAllCategories200ResponseDataInner> get data =>
      _$this._data ??=
          ListBuilder<CatalogSchemaAllCategories200ResponseDataInner>();
  set data(ListBuilder<CatalogSchemaAllCategories200ResponseDataInner>? data) =>
      _$this._data = data;

  CatalogSchemaAllCategories200ResponseBuilder() {
    CatalogSchemaAllCategories200Response._defaults(this);
  }

  CatalogSchemaAllCategories200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaAllCategories200Response other) {
    _$v = other as _$CatalogSchemaAllCategories200Response;
  }

  @override
  void update(
      void Function(CatalogSchemaAllCategories200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaAllCategories200Response build() => _build();

  _$CatalogSchemaAllCategories200Response _build() {
    _$CatalogSchemaAllCategories200Response _$result;
    try {
      _$result = _$v ??
          _$CatalogSchemaAllCategories200Response._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CatalogSchemaAllCategories200Response',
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
