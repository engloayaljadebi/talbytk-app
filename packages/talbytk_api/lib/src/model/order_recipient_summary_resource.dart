//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'order_recipient_summary_resource.g.dart';

/// OrderRecipientSummaryResource
///
/// Properties:
/// * [supplierId] 
/// * [supplierName] 
@BuiltValue()
abstract class OrderRecipientSummaryResource implements Built<OrderRecipientSummaryResource, OrderRecipientSummaryResourceBuilder> {
  @BuiltValueField(wireName: r'supplier_id')
  String get supplierId;

  @BuiltValueField(wireName: r'supplier_name')
  String get supplierName;

  OrderRecipientSummaryResource._();

  factory OrderRecipientSummaryResource([void updates(OrderRecipientSummaryResourceBuilder b)]) = _$OrderRecipientSummaryResource;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OrderRecipientSummaryResourceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OrderRecipientSummaryResource> get serializer => _$OrderRecipientSummaryResourceSerializer();
}

class _$OrderRecipientSummaryResourceSerializer implements PrimitiveSerializer<OrderRecipientSummaryResource> {
  @override
  final Iterable<Type> types = const [OrderRecipientSummaryResource, _$OrderRecipientSummaryResource];

  @override
  final String wireName = r'OrderRecipientSummaryResource';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OrderRecipientSummaryResource object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'supplier_id';
    yield serializers.serialize(
      object.supplierId,
      specifiedType: const FullType(String),
    );
    yield r'supplier_name';
    yield serializers.serialize(
      object.supplierName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OrderRecipientSummaryResource object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OrderRecipientSummaryResourceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'supplier_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.supplierId = valueDes;
          break;
        case r'supplier_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.supplierName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OrderRecipientSummaryResource deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OrderRecipientSummaryResourceBuilder();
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

