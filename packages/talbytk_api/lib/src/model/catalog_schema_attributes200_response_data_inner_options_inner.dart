//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_attributes200_response_data_inner_options_inner.g.dart';

/// CatalogSchemaAttributes200ResponseDataInnerOptionsInner
///
/// Properties:
/// * [id] 
/// * [code] 
/// * [labelAr] 
/// * [sortOrder] 
@BuiltValue()
abstract class CatalogSchemaAttributes200ResponseDataInnerOptionsInner implements Built<CatalogSchemaAttributes200ResponseDataInnerOptionsInner, CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'label_ar')
  String get labelAr;

  @BuiltValueField(wireName: r'sort_order')
  int get sortOrder;

  CatalogSchemaAttributes200ResponseDataInnerOptionsInner._();

  factory CatalogSchemaAttributes200ResponseDataInnerOptionsInner([void updates(CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder b)]) = _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaAttributes200ResponseDataInnerOptionsInner> get serializer => _$CatalogSchemaAttributes200ResponseDataInnerOptionsInnerSerializer();
}

class _$CatalogSchemaAttributes200ResponseDataInnerOptionsInnerSerializer implements PrimitiveSerializer<CatalogSchemaAttributes200ResponseDataInnerOptionsInner> {
  @override
  final Iterable<Type> types = const [CatalogSchemaAttributes200ResponseDataInnerOptionsInner, _$CatalogSchemaAttributes200ResponseDataInnerOptionsInner];

  @override
  final String wireName = r'CatalogSchemaAttributes200ResponseDataInnerOptionsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaAttributes200ResponseDataInnerOptionsInner object, {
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
    yield r'label_ar';
    yield serializers.serialize(
      object.labelAr,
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
    CatalogSchemaAttributes200ResponseDataInnerOptionsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder result,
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
        case r'label_ar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.labelAr = valueDes;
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
  CatalogSchemaAttributes200ResponseDataInnerOptionsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaAttributes200ResponseDataInnerOptionsInnerBuilder();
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

