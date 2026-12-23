// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_categories200_response_any_of_data_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaCategories200ResponseAnyOfDataInner
    extends CatalogSchemaCategories200ResponseAnyOfDataInner {
  @override
  final String id;
  @override
  final String businessCategoryId;
  @override
  final String parentId;
  @override
  final String code;
  @override
  final String nameAr;
  @override
  final int sortOrder;

  factory _$CatalogSchemaCategories200ResponseAnyOfDataInner(
          [void Function(
                  CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder)?
              updates]) =>
      (CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder()
            ..update(updates))
          ._build();

  _$CatalogSchemaCategories200ResponseAnyOfDataInner._(
      {required this.id,
      required this.businessCategoryId,
      required this.parentId,
      required this.code,
      required this.nameAr,
      required this.sortOrder})
      : super._();
  @override
  CatalogSchemaCategories200ResponseAnyOfDataInner rebuild(
          void Function(CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder toBuilder() =>
      CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaCategories200ResponseAnyOfDataInner &&
        id == other.id &&
        businessCategoryId == other.businessCategoryId &&
        parentId == other.parentId &&
        code == other.code &&
        nameAr == other.nameAr &&
        sortOrder == other.sortOrder;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, businessCategoryId.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'CatalogSchemaCategories200ResponseAnyOfDataInner')
          ..add('id', id)
          ..add('businessCategoryId', businessCategoryId)
          ..add('parentId', parentId)
          ..add('code', code)
          ..add('nameAr', nameAr)
          ..add('sortOrder', sortOrder))
        .toString();
  }
}

class CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder
    implements
        Builder<CatalogSchemaCategories200ResponseAnyOfDataInner,
            CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder> {
  _$CatalogSchemaCategories200ResponseAnyOfDataInner? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _businessCategoryId;
  String? get businessCategoryId => _$this._businessCategoryId;
  set businessCategoryId(String? businessCategoryId) =>
      _$this._businessCategoryId = businessCategoryId;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder() {
    CatalogSchemaCategories200ResponseAnyOfDataInner._defaults(this);
  }

  CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _businessCategoryId = $v.businessCategoryId;
      _parentId = $v.parentId;
      _code = $v.code;
      _nameAr = $v.nameAr;
      _sortOrder = $v.sortOrder;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaCategories200ResponseAnyOfDataInner other) {
    _$v = other as _$CatalogSchemaCategories200ResponseAnyOfDataInner;
  }

  @override
  void update(
      void Function(CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaCategories200ResponseAnyOfDataInner build() => _build();

  _$CatalogSchemaCategories200ResponseAnyOfDataInner _build() {
    final _$result = _$v ??
        _$CatalogSchemaCategories200ResponseAnyOfDataInner._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'CatalogSchemaCategories200ResponseAnyOfDataInner', 'id'),
          businessCategoryId: BuiltValueNullFieldError.checkNotNull(
              businessCategoryId,
              r'CatalogSchemaCategories200ResponseAnyOfDataInner',
              'businessCategoryId'),
          parentId: BuiltValueNullFieldError.checkNotNull(parentId,
              r'CatalogSchemaCategories200ResponseAnyOfDataInner', 'parentId'),
          code: BuiltValueNullFieldError.checkNotNull(code,
              r'CatalogSchemaCategories200ResponseAnyOfDataInner', 'code'),
          nameAr: BuiltValueNullFieldError.checkNotNull(nameAr,
              r'CatalogSchemaCategories200ResponseAnyOfDataInner', 'nameAr'),
          sortOrder: BuiltValueNullFieldError.checkNotNull(sortOrder,
              r'CatalogSchemaCategories200ResponseAnyOfDataInner', 'sortOrder'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
