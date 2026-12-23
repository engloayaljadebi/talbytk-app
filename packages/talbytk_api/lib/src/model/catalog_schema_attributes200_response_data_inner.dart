//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/catalog_schema_attributes200_response_data_inner_options_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_attributes200_response_data_inner.g.dart';

/// CatalogSchemaAttributes200ResponseDataInner
///
/// Properties:
/// * [id] 
/// * [code] 
/// * [nameAr] 
/// * [dataType] 
/// * [unit] 
/// * [isRequired] 
/// * [isFilterable] 
/// * [scope] 
/// * [options] 
@BuiltValue()
abstract class CatalogSchemaAttributes200ResponseDataInner implements Built<CatalogSchemaAttributes200ResponseDataInner, CatalogSchemaAttributes200ResponseDataInnerBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name_ar')
  String get nameAr;

  @BuiltValueField(wireName: r'data_type')
  String get dataType;

  @BuiltValueField(wireName: r'unit')
  String? get unit;

  @BuiltValueField(wireName: r'is_required')
  bool get isRequired;

  @BuiltValueField(wireName: r'is_filterable')
  bool get isFilterable;

  @BuiltValueField(wireName: r'scope')
  CatalogSchemaAttributes200ResponseDataInnerScopeEnum get scope;
  // enum scopeEnum {  product_category,  business_category,  global,  };

  @BuiltValueField(wireName: r'options')
  BuiltList<CatalogSchemaAttributes200ResponseDataInnerOptionsInner> get options;

  CatalogSchemaAttributes200ResponseDataInner._();

  factory CatalogSchemaAttributes200ResponseDataInner([void updates(CatalogSchemaAttributes200ResponseDataInnerBuilder b)]) = _$CatalogSchemaAttributes200ResponseDataInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaAttributes200ResponseDataInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaAttributes200ResponseDataInner> get serializer => _$CatalogSchemaAttributes200ResponseDataInnerSerializer();
}

class _$CatalogSchemaAttributes200ResponseDataInnerSerializer implements PrimitiveSerializer<CatalogSchemaAttributes200ResponseDataInner> {
  @override
  final Iterable<Type> types = const [CatalogSchemaAttributes200ResponseDataInner, _$CatalogSchemaAttributes200ResponseDataInner];

  @override
  final String wireName = r'CatalogSchemaAttributes200ResponseDataInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaAttributes200ResponseDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'name_ar';
    yield serializers.serialize(
      object.nameAr,
      specifiedType: const FullType(String),
    );
    yield r'data_type';
    yield serializers.serialize(
      object.dataType,
      specifiedType: const FullType(String),
    );
    yield r'unit';
    yield object.unit == null ? null : serializers.serialize(
      object.unit,
      specifiedType: const FullType.nullable(String),
    );
    yield r'is_required';
    yield serializers.serialize(
      object.isRequired,
      specifiedType: const FullType(bool),
    );
    yield r'is_filterable';
    yield serializers.serialize(
      object.isFilterable,
      specifiedType: const FullType(bool),
    );
    yield r'scope';
    yield serializers.serialize(
      object.scope,
      specifiedType: const FullType(CatalogSchemaAttributes200ResponseDataInnerScopeEnum),
    );
    yield r'options';
    yield serializers.serialize(
      object.options,
      specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAttributes200ResponseDataInnerOptionsInner)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaAttributes200ResponseDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaAttributes200ResponseDataInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'name_ar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nameAr = valueDes;
          break;
        case r'data_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.dataType = valueDes;
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unit = valueDes;
          break;
        case r'is_required':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isRequired = valueDes;
          break;
        case r'is_filterable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isFilterable = valueDes;
          break;
        case r'scope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CatalogSchemaAttributes200ResponseDataInnerScopeEnum),
          ) as CatalogSchemaAttributes200ResponseDataInnerScopeEnum;
          result.scope = valueDes;
          break;
        case r'options':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAttributes200ResponseDataInnerOptionsInner)]),
          ) as BuiltList<CatalogSchemaAttributes200ResponseDataInnerOptionsInner>;
          result.options.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CatalogSchemaAttributes200ResponseDataInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaAttributes200ResponseDataInnerBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

class CatalogSchemaAttributes200ResponseDataInnerScopeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'product_category')
  static const CatalogSchemaAttributes200ResponseDataInnerScopeEnum productCategory = _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_productCategory;
  @BuiltValueEnumConst(wireName: r'business_category')
  static const CatalogSchemaAttributes200ResponseDataInnerScopeEnum businessCategory = _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_businessCategory;
  @BuiltValueEnumConst(wireName: r'global')
  static const CatalogSchemaAttributes200ResponseDataInnerScopeEnum global = _$catalogSchemaAttributes200ResponseDataInnerScopeEnum_global;

  static Serializer<CatalogSchemaAttributes200ResponseDataInnerScopeEnum> get serializer => _$catalogSchemaAttributes200ResponseDataInnerScopeEnumSerializer;

  const CatalogSchemaAttributes200ResponseDataInnerScopeEnum._(String name): super(name);

  static BuiltSet<CatalogSchemaAttributes200ResponseDataInnerScopeEnum> get values => _$catalogSchemaAttributes200ResponseDataInnerScopeEnumValues;
  static CatalogSchemaAttributes200ResponseDataInnerScopeEnum valueOf(String name) => _$catalogSchemaAttributes200ResponseDataInnerScopeEnumValueOf(name);
}

