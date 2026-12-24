// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_all_categories200_response_data_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogSchemaAllCategories200ResponseDataInner
    extends CatalogSchemaAllCategories200ResponseDataInner {
  @override
  final String id;
  @override
  final String? businessCategoryId;
  @override
  final String? parentId;
  @override
  final String code;
  @override
  final String nameAr;
  @override
  final int sortOrder;

  factory _$CatalogSchemaAllCategories200ResponseDataInner(
          [void Function(CatalogSchemaAllCategories200ResponseDataInnerBuilder)?
              updates]) =>
      (CatalogSchemaAllCategories200ResponseDataInnerBuilder()..update(updates))
          ._build();

  _$CatalogSchemaAllCategories200ResponseDataInner._(
      {required this.id,
      this.businessCategoryId,
      this.parentId,
      required this.code,
      required this.nameAr,
      required this.sortOrder})
      : super._();
  @override
  CatalogSchemaAllCategories200ResponseDataInner rebuild(
          void Function(CatalogSchemaAllCategories200ResponseDataInnerBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaAllCategories200ResponseDataInnerBuilder toBuilder() =>
      CatalogSchemaAllCategories200ResponseDataInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaAllCategories200ResponseDataInner &&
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
            r'CatalogSchemaAllCategories200ResponseDataInner')
          ..add('id', id)
          ..add('businessCategoryId', businessCategoryId)
          ..add('parentId', parentId)
          ..add('code', code)
          ..add('nameAr', nameAr)
          ..add('sortOrder', sortOrder))
        .toString();
  }
}

class CatalogSchemaAllCategories200ResponseDataInnerBuilder
    implements
        Builder<CatalogSchemaAllCategories200ResponseDataInner,
            CatalogSchemaAllCategories200ResponseDataInnerBuilder> {
  _$CatalogSchemaAllCategories200ResponseDataInner? _$v;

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

  CatalogSchemaAllCategories200ResponseDataInnerBuilder() {
    CatalogSchemaAllCategories200ResponseDataInner._defaults(this);
  }

  CatalogSchemaAllCategories200ResponseDataInnerBuilder get _$this {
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
  void replace(CatalogSchemaAllCategories200ResponseDataInner other) {
    _$v = other as _$CatalogSchemaAllCategories200ResponseDataInner;
  }

  @override
  void update(
      void Function(CatalogSchemaAllCategories200ResponseDataInnerBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaAllCategories200ResponseDataInner build() => _build();

  _$CatalogSchemaAllCategories200ResponseDataInner _build() {
    final _$result = _$v ??
        _$CatalogSchemaAllCategories200ResponseDataInner._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'CatalogSchemaAllCategories200ResponseDataInner', 'id'),
          businessCategoryId: businessCategoryId,
          parentId: parentId,
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'CatalogSchemaAllCategories200ResponseDataInner', 'code'),
          nameAr: BuiltValueNullFieldError.checkNotNull(nameAr,
              r'CatalogSchemaAllCategories200ResponseDataInner', 'nameAr'),
          sortOrder: BuiltValueNullFieldError.checkNotNull(sortOrder,
              r'CatalogSchemaAllCategories200ResponseDataInner', 'sortOrder'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
