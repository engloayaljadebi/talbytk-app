//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/catalog_schema_categories200_response_any_of_data_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_categories200_response_any_of.g.dart';

/// CatalogSchemaCategories200ResponseAnyOf
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class CatalogSchemaCategories200ResponseAnyOf implements Built<CatalogSchemaCategories200ResponseAnyOf, CatalogSchemaCategories200ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<CatalogSchemaCategories200ResponseAnyOfDataInner> get data;

  CatalogSchemaCategories200ResponseAnyOf._();

  factory CatalogSchemaCategories200ResponseAnyOf([void updates(CatalogSchemaCategories200ResponseAnyOfBuilder b)]) = _$CatalogSchemaCategories200ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaCategories200ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaCategories200ResponseAnyOf> get serializer => _$CatalogSchemaCategories200ResponseAnyOfSerializer();
}

class _$CatalogSchemaCategories200ResponseAnyOfSerializer implements PrimitiveSerializer<CatalogSchemaCategories200ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [CatalogSchemaCategories200ResponseAnyOf, _$CatalogSchemaCategories200ResponseAnyOf];

  @override
  final String wireName = r'CatalogSchemaCategories200ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaCategories200ResponseAnyOfDataInner)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaCategories200ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogSchemaCategories200ResponseAnyOfDataInner)]),
          ) as BuiltList<CatalogSchemaCategories200ResponseAnyOfDataInner>;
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
  CatalogSchemaCategories200ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaCategories200ResponseAnyOfBuilder();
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

