// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_attributes200_response_data_inner_options_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner
    extends CatalogSchemaAttributes200ResponseDataInnerOptionsInner {
  @override
  final String id;
  @override
  final String code;
  @override
  final String labelAr;
  @override
  final int sortOrder;

  factory _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner(
          [void Function(
                  CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder)?
              updates]) =>
      (CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder()
            ..update(updates))
          ._build();

  _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner._(
      {required this.id,
      required this.code,
      required this.labelAr,
      required this.sortOrder})
      : super._();
  @override
  CatalogSchemaAttributes200ResponseDataInnerOptionsInner rebuild(
          void Function(
                  CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder toBuilder() =>
      CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder()
        ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaAttributes200ResponseDataInnerOptionsInner &&
        id == other.id &&
        code == other.code &&
        labelAr == other.labelAr &&
        sortOrder == other.sortOrder;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, labelAr.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner')
          ..add('id', id)
          ..add('code', code)
          ..add('labelAr', labelAr)
          ..add('sortOrder', sortOrder))
        .toString();
  }
}

class CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder
    implements
        Builder<CatalogSchemaAttributes200ResponseDataInnerOptionsInner,
            CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder> {
  _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _labelAr;
  String? get labelAr => _$this._labelAr;
  set labelAr(String? labelAr) => _$this._labelAr = labelAr;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder() {
    CatalogSchemaAttributes200ResponseDataInnerOptionsInner._defaults(this);
  }

  CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _code = $v.code;
      _labelAr = $v.labelAr;
      _sortOrder = $v.sortOrder;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaAttributes200ResponseDataInnerOptionsInner other) {
    _$v = other as _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner;
  }

  @override
  void update(
      void Function(
              CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaAttributes200ResponseDataInnerOptionsInner build() => _build();

  _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner _build() {
    final _$result = _$v ??
        _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner._(
          id: BuiltValueNullFieldError.checkNotNull(id,
              r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner', 'id'),
          code: BuiltValueNullFieldError.checkNotNull(
              code,
              r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner',
              'code'),
          labelAr: BuiltValueNullFieldError.checkNotNull(
              labelAr,
              r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner',
              'labelAr'),
          sortOrder: BuiltValueNullFieldError.checkNotNull(
              sortOrder,
              r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner',
              'sortOrder'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
