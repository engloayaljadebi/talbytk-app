//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_categories200_response_any_of_data_inner.g.dart';

/// CatalogSchemaCategories200ResponseAnyOfDataInner
///
/// Properties:
/// * [id] 
/// * [businessCategoryId] 
/// * [parentId] 
/// * [code] 
/// * [nameAr] 
/// * [sortOrder] 
@BuiltValue()
abstract class CatalogSchemaCategories200ResponseAnyOfDataInner implements Built<CatalogSchemaCategories200ResponseAnyOfDataInner, CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'business_category_id')
  String get businessCategoryId;

  @BuiltValueField(wireName: r'parent_id')
  String? get parentId;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name_ar')
  String get nameAr;

  @BuiltValueField(wireName: r'sort_order')
  int get sortOrder;

  CatalogSchemaCategories200ResponseAnyOfDataInner._();

  factory CatalogSchemaCategories200ResponseAnyOfDataInner([void updates(CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder b)]) = _$CatalogSchemaCategories200ResponseAnyOfDataInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaCategories200ResponseAnyOfDataInner> get serializer => _$CatalogSchemaCategories200ResponseAnyOfDataInnerSerializer();
}

class _$CatalogSchemaCategories200ResponseAnyOfDataInnerSerializer implements PrimitiveSerializer<CatalogSchemaCategories200ResponseAnyOfDataInner> {
  @override
  final Iterable<Type> types = const [CatalogSchemaCategories200ResponseAnyOfDataInner, _$CatalogSchemaCategories200ResponseAnyOfDataInner];

  @override
  final String wireName = r'CatalogSchemaCategories200ResponseAnyOfDataInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOfDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'business_category_id';
    yield serializers.serialize(
      object.businessCategoryId,
      specifiedType: const FullType(String),
    );
    yield r'parent_id';
    yield object.parentId == null ? null : serializers.serialize(
      object.parentId,
      specifiedType: const FullType.nullable(String),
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
    yield r'sort_order';
    yield serializers.serialize(
      object.sortOrder,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOfDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder result,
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
        case r'business_category_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessCategoryId = valueDes;
          break;
        case r'parent_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentId = valueDes;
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
        case r'sort_order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sortOrder = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CatalogSchemaCategories200ResponseAnyOfDataInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaCategories200ResponseAnyOfDataInnerBuilder();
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

