//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/order_recipient_resource.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'supplier_order_show200_response.g.dart';

/// SupplierOrderShow200Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class SupplierOrderShow200Response implements Built<SupplierOrderShow200Response, SupplierOrderShow200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  OrderRecipientResource get data;

  SupplierOrderShow200Response._();

  factory SupplierOrderShow200Response([void updates(SupplierOrderShow200ResponseBuilder b)]) = _$SupplierOrderShow200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SupplierOrderShow200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SupplierOrderShow200Response> get serializer => _$SupplierOrderShow200ResponseSerializer();
}

class _$SupplierOrderShow200ResponseSerializer implements PrimitiveSerializer<SupplierOrderShow200Response> {
  @override
  final Iterable<Type> types = const [SupplierOrderShow200Response, _$SupplierOrderShow200Response];

  @override
  final String wireName = r'SupplierOrderShow200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SupplierOrderShow200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(OrderRecipientResource),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SupplierOrderShow200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SupplierOrderShow200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OrderRecipientResource),
          ) as OrderRecipientResource;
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
  SupplierOrderShow200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SupplierOrderShow200ResponseBuilder();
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

