// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_schema_attributes200_response_data_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CatalogSchemaAttributes200ResponseDataInnerScopeEnum
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_productCategory =
    const CatalogSchemaAttributes200ResponseDataInnerScopeEnum._(
        'productCategory');
const CatalogSchemaAttributes200ResponseDataInnerScopeEnum
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_businessCategory =
    const CatalogSchemaAttributes200ResponseDataInnerScopeEnum._(
        'businessCategory');
const CatalogSchemaAttributes200ResponseDataInnerScopeEnum
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_global =
    const CatalogSchemaAttributes200ResponseDataInnerScopeEnum._('global');

CatalogSchemaAttributes200ResponseDataInnerScopeEnum
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnumValueOf(String name) {
  switch (name) {
    case 'productCategory':
      return _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_productCategory;
    case 'businessCategory':
      return _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_businessCategory;
    case 'global':
      return _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_global;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CatalogSchemaAttributes200ResponseDataInnerScopeEnum>
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnumValues = BuiltSet<
        CatalogSchemaAttributes200ResponseDataInnerScopeEnum>(const <CatalogSchemaAttributes200ResponseDataInnerScopeEnum>[
  _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_productCategory,
  _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_businessCategory,
  _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_global,
]);

Serializer<CatalogSchemaAttributes200ResponseDataInnerScopeEnum>
    _$catalogSchemaAttributes200ResponseDataInnerScopeEnumSerializer =
    _$CatalogSchemaAttributes200ResponseDataInnerScopeEnumSerializer();

class _$CatalogSchemaAttributes200ResponseDataInnerScopeEnumSerializer
    implements
        PrimitiveSerializer<
            CatalogSchemaAttributes200ResponseDataInnerScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'productCategory': 'product_category',
    'businessCategory': 'business_category',
    'global': 'global',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'product_category': 'productCategory',
    'business_category': 'businessCategory',
    'global': 'global',
  };

  @override
  final Iterable<Type> types = const <Type>[
    CatalogSchemaAttributes200ResponseDataInnerScopeEnum
  ];
  @override
  final String wireName =
      'CatalogSchemaAttributes200ResponseDataInnerScopeEnum';

  @override
  Object serialize(Serializers serializers,
          CatalogSchemaAttributes200ResponseDataInnerScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CatalogSchemaAttributes200ResponseDataInnerScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CatalogSchemaAttributes200ResponseDataInnerScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CatalogSchemaAttributes200ResponseDataInner
    extends CatalogSchemaAttributes200ResponseDataInner {
  @override
  final String id;
  @override
  final String code;
  @override
  final String nameAr;
  @override
  final String dataType;
  @override
  final String unit;
  @override
  final bool isRequired;
  @override
  final bool isFilterable;
  @override
  final CatalogSchemaAttributes200ResponseDataInnerScopeEnum scope;
  @override
  final BuiltList<CatalogSchemaAttributes200ResponseDataInnerOptionsInner>
      options;

  factory _$CatalogSchemaAttributes200ResponseDataInner(
          [void Function(CatalogSchemaAttributes200ResponseDataInnerBuilder)?
              updates]) =>
      (CatalogSchemaAttributes200ResponseDataInnerBuilder()..update(updates))
          ._build();

  _$CatalogSchemaAttributes200ResponseDataInner._(
      {required this.id,
      required this.code,
      required this.nameAr,
      required this.dataType,
      required this.unit,
      required this.isRequired,
      required this.isFilterable,
      required this.scope,
      required this.options})
      : super._();
  @override
  CatalogSchemaAttributes200ResponseDataInner rebuild(
          void Function(CatalogSchemaAttributes200ResponseDataInnerBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogSchemaAttributes200ResponseDataInnerBuilder toBuilder() =>
      CatalogSchemaAttributes200ResponseDataInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogSchemaAttributes200ResponseDataInner &&
        id == other.id &&
        code == other.code &&
        nameAr == other.nameAr &&
        dataType == other.dataType &&
        unit == other.unit &&
        isRequired == other.isRequired &&
        isFilterable == other.isFilterable &&
        scope == other.scope &&
        options == other.options;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jc(_$hash, dataType.hashCode);
    _$hash = $jc(_$hash, unit.hashCode);
    _$hash = $jc(_$hash, isRequired.hashCode);
    _$hash = $jc(_$hash, isFilterable.hashCode);
    _$hash = $jc(_$hash, scope.hashCode);
    _$hash = $jc(_$hash, options.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'CatalogSchemaAttributes200ResponseDataInner')
          ..add('id', id)
          ..add('code', code)
          ..add('nameAr', nameAr)
          ..add('dataType', dataType)
          ..add('unit', unit)
          ..add('isRequired', isRequired)
          ..add('isFilterable', isFilterable)
          ..add('scope', scope)
          ..add('options', options))
        .toString();
  }
}

class CatalogSchemaAttributes200ResponseDataInnerBuilder
    implements
        Builder<CatalogSchemaAttributes200ResponseDataInner,
            CatalogSchemaAttributes200ResponseDataInnerBuilder> {
  _$CatalogSchemaAttributes200ResponseDataInner? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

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

  bool? _isRequired;
  bool? get isRequired => _$this._isRequired;
  set isRequired(bool? isRequired) => _$this._isRequired = isRequired;

  bool? _isFilterable;
  bool? get isFilterable => _$this._isFilterable;
  set isFilterable(bool? isFilterable) => _$this._isFilterable = isFilterable;

  CatalogSchemaAttributes200ResponseDataInnerScopeEnum? _scope;
  CatalogSchemaAttributes200ResponseDataInnerScopeEnum? get scope =>
      _$this._scope;
  set scope(CatalogSchemaAttributes200ResponseDataInnerScopeEnum? scope) =>
      _$this._scope = scope;

  ListBuilder<CatalogSchemaAttributes200ResponseDataInnerOptionsInner>?
      _options;
  ListBuilder<CatalogSchemaAttributes200ResponseDataInnerOptionsInner>
      get options => _$this._options ??= ListBuilder<
          CatalogSchemaAttributes200ResponseDataInnerOptionsInner>();
  set options(
          ListBuilder<CatalogSchemaAttributes200ResponseDataInnerOptionsInner>?
              options) =>
      _$this._options = options;

  CatalogSchemaAttributes200ResponseDataInnerBuilder() {
    CatalogSchemaAttributes200ResponseDataInner._defaults(this);
  }

  CatalogSchemaAttributes200ResponseDataInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _code = $v.code;
      _nameAr = $v.nameAr;
      _dataType = $v.dataType;
      _unit = $v.unit;
      _isRequired = $v.isRequired;
      _isFilterable = $v.isFilterable;
      _scope = $v.scope;
      _options = $v.options.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogSchemaAttributes200ResponseDataInner other) {
    _$v = other as _$CatalogSchemaAttributes200ResponseDataInner;
  }

  @override
  void update(
      void Function(CatalogSchemaAttributes200ResponseDataInnerBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogSchemaAttributes200ResponseDataInner build() => _build();

  _$CatalogSchemaAttributes200ResponseDataInner _build() {
    _$CatalogSchemaAttributes200ResponseDataInner _$result;
    try {
      _$result = _$v ??
          _$CatalogSchemaAttributes200ResponseDataInner._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'CatalogSchemaAttributes200ResponseDataInner', 'id'),
            code: BuiltValueNullFieldError.checkNotNull(
                code, r'CatalogSchemaAttributes200ResponseDataInner', 'code'),
            nameAr: BuiltValueNullFieldError.checkNotNull(nameAr,
                r'CatalogSchemaAttributes200ResponseDataInner', 'nameAr'),
            dataType: BuiltValueNullFieldError.checkNotNull(dataType,
                r'CatalogSchemaAttributes200ResponseDataInner', 'dataType'),
            unit: BuiltValueNullFieldError.checkNotNull(
                unit, r'CatalogSchemaAttributes200ResponseDataInner', 'unit'),
            isRequired: BuiltValueNullFieldError.checkNotNull(isRequired,
                r'CatalogSchemaAttributes200ResponseDataInner', 'isRequired'),
            isFilterable: BuiltValueNullFieldError.checkNotNull(isFilterable,
                r'CatalogSchemaAttributes200ResponseDataInner', 'isFilterable'),
            scope: BuiltValueNullFieldError.checkNotNull(
                scope, r'CatalogSchemaAttributes200ResponseDataInner', 'scope'),
            options: options.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'options';
        options.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CatalogSchemaAttributes200ResponseDataInner',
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
