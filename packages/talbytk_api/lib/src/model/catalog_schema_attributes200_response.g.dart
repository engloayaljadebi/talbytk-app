// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_attributes200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaAttributes200Response
    extends CatalogSchemaAttributes200Response {
  @override
  final BuiltList<CatalogSchemaAttributes200ResponseDataInner> data;

  factory _$CatalogSchemaAttributes200Response(
          [void Function(CatalogSchemaAttributes200ResponseBuilder)?
              updates]) =>
      (CatalogSchemaAttributes200ResponseBuilder()..update(updates))._build();

  _$CatalogSchemaAttributes200Response._({required this.data}) : super._();
  @override
  CatalogSchemaAttributes200Response rebuild(
          void Function(CatalogSchemaAttributes200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaAttributes200ResponseBuilder toBuilder() =>
      CatalogSchemaAttributes200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaAttributes200Response && data == other.data;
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
    return (newBuiltValueToStringHelper(r'CatalogSchemaAttributes200Response')
          ..add('data', data))
        .toString();
  }
}

class CatalogSchemaAttributes200ResponseBuilder
    implements
        Builder<CatalogSchemaAttributes200Response,
            CatalogSchemaAttributes200ResponseBuilder> {
  _$CatalogSchemaAttributes200Response? _$v;

  ListBuilder<CatalogSchemaAttributes200ResponseDataInner>? _data;
  ListBuilder<CatalogSchemaAttributes200ResponseDataInner> get data =>
      _$this._data ??=
          ListBuilder<CatalogSchemaAttributes200ResponseDataInner>();
  set data(ListBuilder<CatalogSchemaAttributes200ResponseDataInner>? data) =>
      _$this._data = data;

  CatalogSchemaAttributes200ResponseBuilder() {
    CatalogSchemaAttributes200Response._defaults(this);
  }

  CatalogSchemaAttributes200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaAttributes200Response other) {
    _$v = other as _$CatalogSchemaAttributes200Response;
  }

  @override
  void update(
      void Function(CatalogSchemaAttributes200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaAttributes200Response build() => _build();

  _$CatalogSchemaAttributes200Response _build() {
    _$CatalogSchemaAttributes200Response _$result;
    try {
      _$result = _$v ??
          _$CatalogSchemaAttributes200Response._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CatalogSchemaAttributes200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
