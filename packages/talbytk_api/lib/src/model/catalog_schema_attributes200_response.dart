//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/catalog_schema_attributes200_response_data_inner.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_attributes200_response.g.dart';

/// CatalogSchemaAttributes200Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class CatalogSchemaAttributes200Response implements Built<CatalogSchemaAttributes200Response, CatalogSchemaAttributes200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<CatalogSchemaAttributes200ResponseDataInner> get data;

  CatalogSchemaAttributes200Response._();

  factory CatalogSchemaAttributes200Response([void updates(CatalogSchemaAttributes200ResponseBuilder b)]) = _$CatalogSchemaAttributes200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaAttributes200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaAttributes200Response> get serializer => _$CatalogSchemaAttributes200ResponseSerializer();
}

class _$CatalogSchemaAttributes200ResponseSerializer implements PrimitiveSerializer<CatalogSchemaAttributes200Response> {
  @override
  final Iterable<Type> types = const [CatalogSchemaAttributes200Response, _$CatalogSchemaAttributes200Response];

  @override
  final String wireName = r'CatalogSchemaAttributes200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaAttributes200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAttributes200ResponseDataInner)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaAttributes200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaAttributes200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaAttributes200ResponseDataInner)]),
          ) as BuiltList<CatalogSchemaAttributes200ResponseDataInner>;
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
  CatalogSchemaAttributes200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaAttributes200ResponseBuilder();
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

