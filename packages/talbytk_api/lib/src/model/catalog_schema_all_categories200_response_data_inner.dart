//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_all_categories200_response_data_inner.g.dart';

/// CatalogSchemaAllCategories200ResponseDataInner
///
/// Properties:
/// * [id] 
/// * [businessCategoryId] 
/// * [parentId] 
/// * [code] 
/// * [nameAr] 
/// * [sortOrder] 
@BuiltValue()
abstract class CatalogSchemaAllCategories200ResponseDataInner implements Built<CatalogSchemaAllCategories200ResponseDataInner, CatalogSchemaAllCategories200ResponseDataInnerBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'business_category_id')
  String? get businessCategoryId;

  @BuiltValueField(wireName: r'parent_id')
  String? get parentId;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name_ar')
  String get nameAr;

  @BuiltValueField(wireName: r'sort_order')
  int get sortOrder;

  CatalogSchemaAllCategories200ResponseDataInner._();

  factory CatalogSchemaAllCategories200ResponseDataInner([void updates(CatalogSchemaAllCategories200ResponseDataInnerBuilder b)]) = _$CatalogSchemaAllCategories200ResponseDataInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaAllCategories200ResponseDataInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaAllCategories200ResponseDataInner> get serializer => _$CatalogSchemaAllCategories200ResponseDataInnerSerializer();
}

class _$CatalogSchemaAllCategories200ResponseDataInnerSerializer implements PrimitiveSerializer<CatalogSchemaAllCategories200ResponseDataInner> {
  @override
  final Iterable<Type> types = const [CatalogSchemaAllCategories200ResponseDataInner, _$CatalogSchemaAllCategories200ResponseDataInner];

  @override
  final String wireName = r'CatalogSchemaAllCategories200ResponseDataInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaAllCategories200ResponseDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'business_category_id';
    yield object.businessCategoryId == null ? null : serializers.serialize(
      object.businessCategoryId,
      specifiedType: const FullType.nullable(String),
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
    CatalogSchemaAllCategories200ResponseDataInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaAllCategories200ResponseDataInnerBuilder result,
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
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  CatalogSchemaAllCategories200ResponseDataInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaAllCategories200ResponseDataInnerBuilder();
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

