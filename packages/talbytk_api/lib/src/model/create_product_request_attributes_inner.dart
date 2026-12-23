//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_product_request_attributes_inner.g.dart';

/// CreateProductRequestAttributesInner
///
/// Properties:
/// * [attributeId] 
/// * [value] 
@BuiltValue()
abstract class CreateProductRequestAttributesInner implements Built<CreateProductRequestAttributesInner, CreateProductRequestAttributesInnerBuilder> {
  @BuiltValueField(wireName: r'attribute_id')
  String? get attributeId;

  @BuiltValueField(wireName: r'value')
  String get value;

  CreateProductRequestAttributesInner._();

  factory CreateProductRequestAttributesInner([void updates(CreateProductRequestAttributesInnerBuilder b)]) = _$CreateProductRequestAttributesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateProductRequestAttributesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateProductRequestAttributesInner> get serializer => _$CreateProductRequestAttributesInnerSerializer();
}

class _$CreateProductRequestAttributesInnerSerializer implements PrimitiveSerializer<CreateProductRequestAttributesInner> {
  @override
  final Iterable<Type> types = const [CreateProductRequestAttributesInner, _$CreateProductRequestAttributesInner];

  @override
  final String wireName = r'CreateProductRequestAttributesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateProductRequestAttributesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.attributeId != null) {
      yield r'attribute_id';
      yield serializers.serialize(
        object.attributeId,
        specifiedType: const FullType(String),
      );
    }
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateProductRequestAttributesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CreateProductRequestAttributesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attribute_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.attributeId = valueDes;
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.value = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreateProductRequestAttributesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateProductRequestAttributesInnerBuilder();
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

