//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/catalog_schema_all_categories200_response_data_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_all_categories200_response.g.dart';

/// CatalogSchemaAllCategories200Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class CatalogSchemaAllCategories200Response implements Built<CatalogSchemaAllCategories200Response, CatalogSchemaAllCategories200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<CatalogSchemaAllCategories200ResponseDataInner> get data;

  CatalogSchemaAllCategories200Response._();

  factory CatalogSchemaAllCategories200Response([void updates(CatalogSchemaAllCategories200ResponseBuilder b)]) = _$CatalogSchemaAllCategories200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaAllCategories200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaAllCategories200Response> get serializer => _$CatalogSchemaAllCategories200ResponseSerializer();
}

class _$CatalogSchemaAllCategories200ResponseSerializer implements PrimitiveSerializer<CatalogSchemaAllCategories200Response> {
  @override
  final Iterable<Type> types = const [CatalogSchemaAllCategories200Response, _$CatalogSchemaAllCategories200Response];

  @override
  final String wireName = r'CatalogSchemaAllCategories200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaAllCategories200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAllCategories200ResponseDataInner)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaAllCategories200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaAllCategories200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAllCategories200ResponseDataInner)]),
          ) as BuiltList<CatalogSchemaAllCategories200ResponseDataInner>;
          result.data.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CatalogSchemaAllCategories200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaAllCategories200ResponseBuilder();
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

