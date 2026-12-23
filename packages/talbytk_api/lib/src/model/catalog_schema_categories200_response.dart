//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/catalog_schema_categories200_response_any_of.dart';
import 'package:talbytk_api/src/model/catalog_schema_categories200_response_any_of1.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'catalog_schema_categories200_response.g.dart';

/// CatalogSchemaCategories200Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class CatalogSchemaCategories200Response implements Built<CatalogSchemaCategories200Response, CatalogSchemaCategories200ResponseBuilder> {
  /// Any Of [CatalogSchemaCategories200ResponseAnyOf], [CatalogSchemaCategories200ResponseAnyOf1]
  AnyOf get anyOf;

  CatalogSchemaCategories200Response._();

  factory CatalogSchemaCategories200Response([void updates(CatalogSchemaCategories200ResponseBuilder b)]) = _$CatalogSchemaCategories200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaCategories200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaCategories200Response> get serializer => _$CatalogSchemaCategories200ResponseSerializer();
}

class _$CatalogSchemaCategories200ResponseSerializer implements PrimitiveSerializer<CatalogSchemaCategories200Response> {
  @override
  final Iterable<Type> types = const [CatalogSchemaCategories200Response, _$CatalogSchemaCategories200Response];

  @override
  final String wireName = r'CatalogSchemaCategories200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaCategories200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaCategories200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  CatalogSchemaCategories200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaCategories200ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(CatalogSchemaCategories200ResponseAnyOf), FullType(CatalogSchemaCategories200ResponseAnyOf1), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

