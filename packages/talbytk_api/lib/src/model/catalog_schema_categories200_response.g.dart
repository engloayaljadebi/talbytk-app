// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_categories200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaCategories200Response
    extends CatalogSchemaCategories200Response {
  @override
  final AnyOf anyOf;

  factory _$CatalogSchemaCategories200Response(
          [void Function(CatalogSchemaCategories200ResponseBuilder)?
              updates]) =>
      (CatalogSchemaCategories200ResponseBuilder()..update(updates))._build();

  _$CatalogSchemaCategories200Response._({required this.anyOf}) : super._();
  @override
  CatalogSchemaCategories200Response rebuild(
          void Function(CatalogSchemaCategories200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaCategories200ResponseBuilder toBuilder() =>
      CatalogSchemaCategories200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaCategories200Response && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'CatalogSchemaCategories200Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class CatalogSchemaCategories200ResponseBuilder
    implements
        Builder<CatalogSchemaCategories200Response,
            CatalogSchemaCategories200ResponseBuilder> {
  _$CatalogSchemaCategories200Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  CatalogSchemaCategories200ResponseBuilder() {
    CatalogSchemaCategories200Response._defaults(this);
  }

  CatalogSchemaCategories200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaCategories200Response other) {
    _$v = other as _$CatalogSchemaCategories200Response;
  }

  @override
  void update(
      void Function(CatalogSchemaCategories200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaCategories200Response build() => _build();

  _$CatalogSchemaCategories200Response _build() {
    final _$result = _$v ??
        _$CatalogSchemaCategories200Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'CatalogSchemaCategories200Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
