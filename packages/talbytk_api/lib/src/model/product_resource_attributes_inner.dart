//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/product_resource_attributes_inner_value.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_resource_attributes_inner.g.dart';

/// ProductResourceAttributesInner
///
/// Properties:
/// * [attributeId] 
/// * [code] 
/// * [nameAr] 
/// * [dataType] 
/// * [unit] 
/// * [value] 
@BuiltValue()
abstract class ProductResourceAttributesInner implements Built<ProductResourceAttributesInner, ProductResourceAttributesInnerBuilder> {
  @BuiltValueField(wireName: r'attribute_id')
  String get attributeId;

  @BuiltValueField(wireName: r'code')
  String? get code;

  @BuiltValueField(wireName: r'name_ar')
  String? get nameAr;

  @BuiltValueField(wireName: r'data_type')
  String? get dataType;

  @BuiltValueField(wireName: r'unit')
  String? get unit;

  @BuiltValueField(wireName: r'value')
  ProductResourceAttributesInnerValue? get value;

  ProductResourceAttributesInner._();

  factory ProductResourceAttributesInner([void updates(ProductResourceAttributesInnerBuilder b)]) = _$ProductResourceAttributesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductResourceAttributesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductResourceAttributesInner> get serializer => _$ProductResourceAttributesInnerSerializer();
}

class _$ProductResourceAttributesInnerSerializer implements PrimitiveSerializer<ProductResourceAttributesInner> {
  @override
  final Iterable<Type> types = const [ProductResourceAttributesInner, _$ProductResourceAttributesInner];

  @override
  final String wireName = r'ProductResourceAttributesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductResourceAttributesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attribute_id';
    yield serializers.serialize(
      object.attributeId,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield object.code == null ? null : serializers.serialize(
      object.code,
      specifiedType: const FullType.nullable(String),
    );
    yield r'name_ar';
    yield object.nameAr == null ? null : serializers.serialize(
      object.nameAr,
      specifiedType: const FullType.nullable(String),
    );
    yield r'data_type';
    yield object.dataType == null ? null : serializers.serialize(
      object.dataType,
      specifiedType: const FullType.nullable(String),
    );
    yield r'unit';
    yield object.unit == null ? null : serializers.serialize(
      object.unit,
      specifiedType: const FullType.nullable(String),
    );
    yield r'value';
    yield object.value == null ? null : serializers.serialize(
      object.value,
      specifiedType: const FullType.nullable(ProductResourceAttributesInnerValue),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductResourceAttributesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductResourceAttributesInnerBuilder result,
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
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.code = valueDes;
          break;
        case r'name_ar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nameAr = valueDes;
          break;
        case r'data_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.dataType = valueDes;
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unit = valueDes;
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ProductResourceAttributesInnerValue),
          ) as ProductResourceAttributesInnerValue?;
          if (valueDes == null) continue;
          result.value.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductResourceAttributesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductResourceAttributesInnerBuilder();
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

