//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/product_resource_attributes_inner_value_any_of.dart';
import 'package:built_value/json_object.dart';
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'product_resource_attributes_inner_value.g.dart';

/// ProductResourceAttributesInnerValue
///
/// Properties:
/// * [id] 
/// * [code] 
/// * [labelAr] 
@BuiltValue()
abstract class ProductResourceAttributesInnerValue implements Built<ProductResourceAttributesInnerValue, ProductResourceAttributesInnerValueBuilder> {
  /// Any Of [BuiltList<JsonObject>], [ProductResourceAttributesInnerValueAnyOf], [String], [bool], [num]
  AnyOf get anyOf;

  ProductResourceAttributesInnerValue._();

  factory ProductResourceAttributesInnerValue([void updates(ProductResourceAttributesInnerValueBuilder b)]) = _$ProductResourceAttributesInnerValue;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductResourceAttributesInnerValueBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductResourceAttributesInnerValue> get serializer => _$ProductResourceAttributesInnerValueSerializer();
}

class _$ProductResourceAttributesInnerValueSerializer implements PrimitiveSerializer<ProductResourceAttributesInnerValue> {
  @override
  final Iterable<Type> types = const [ProductResourceAttributesInnerValue, _$ProductResourceAttributesInnerValue];

  @override
  final String wireName = r'ProductResourceAttributesInnerValue';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductResourceAttributesInnerValue object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductResourceAttributesInnerValue object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  ProductResourceAttributesInnerValue deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductResourceAttributesInnerValueBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(String), FullType(num), FullType(bool), FullType(ProductResourceAttributesInnerValueAnyOf), FullType(BuiltList, [FullType.nullable(JsonObject)]), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

