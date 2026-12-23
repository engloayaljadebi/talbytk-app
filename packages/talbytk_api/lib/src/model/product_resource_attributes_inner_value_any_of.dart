//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_resource_attributes_inner_value_any_of.g.dart';

/// ProductResourceAttributesInnerValueAnyOf
///
/// Properties:
/// * [id] 
/// * [code] 
/// * [labelAr] 
@BuiltValue()
abstract class ProductResourceAttributesInnerValueAnyOf implements Built<ProductResourceAttributesInnerValueAnyOf, ProductResourceAttributesInnerValueAnyOfBuilder> {
  @BuiltValueField(wireName: r'id')
  String? get id;

  @BuiltValueField(wireName: r'code')
  String? get code;

  @BuiltValueField(wireName: r'label_ar')
  String? get labelAr;

  ProductResourceAttributesInnerValueAnyOf._();

  factory ProductResourceAttributesInnerValueAnyOf([void updates(ProductResourceAttributesInnerValueAnyOfBuilder b)]) = _$ProductResourceAttributesInnerValueAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductResourceAttributesInnerValueAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductResourceAttributesInnerValueAnyOf> get serializer => _$ProductResourceAttributesInnerValueAnyOfSerializer();
}

class _$ProductResourceAttributesInnerValueAnyOfSerializer implements PrimitiveSerializer<ProductResourceAttributesInnerValueAnyOf> {
  @override
  final Iterable<Type> types = const [ProductResourceAttributesInnerValueAnyOf, _$ProductResourceAttributesInnerValueAnyOf];

  @override
  final String wireName = r'ProductResourceAttributesInnerValueAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductResourceAttributesInnerValueAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield object.id == null ? null : serializers.serialize(
      object.id,
      specifiedType: const FullType.nullable(String),
    );
    yield r'code';
    yield object.code == null ? null : serializers.serialize(
      object.code,
      specifiedType: const FullType.nullable(String),
    );
    yield r'label_ar';
    yield object.labelAr == null ? null : serializers.serialize(
      object.labelAr,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductResourceAttributesInnerValueAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductResourceAttributesInnerValueAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.id = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        case r'label_ar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.labelAr = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductResourceAttributesInnerValueAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductResourceAttributesInnerValueAnyOfBuilder();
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

