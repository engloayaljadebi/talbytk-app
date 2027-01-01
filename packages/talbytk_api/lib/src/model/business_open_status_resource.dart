//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_open_status_resource.g.dart';

/// BusinessOpenStatusResource
///
/// Properties:
/// * [isOpen] 
/// * [hasHours] 
/// * [timezone] 
@BuiltValue()
abstract class BusinessOpenStatusResource implements Built<BusinessOpenStatusResource, BusinessOpenStatusResourceBuilder> {
  @BuiltValueField(wireName: r'is_open')
  bool? get isOpen;

  @BuiltValueField(wireName: r'has_hours')
  bool get hasHours;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  BusinessOpenStatusResource._();

  factory BusinessOpenStatusResource([void updates(BusinessOpenStatusResourceBuilder b)]) = _$BusinessOpenStatusResource;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessOpenStatusResourceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessOpenStatusResource> get serializer => _$BusinessOpenStatusResourceSerializer();
}

class _$BusinessOpenStatusResourceSerializer implements PrimitiveSerializer<BusinessOpenStatusResource> {
  @override
  final Iterable<Type> types = const [BusinessOpenStatusResource, _$BusinessOpenStatusResource];

  @override
  final String wireName = r'BusinessOpenStatusResource';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessOpenStatusResource object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'is_open';
    yield object.isOpen == null ? null : serializers.serialize(
      object.isOpen,
      specifiedType: const FullType.nullable(bool),
    );
    yield r'has_hours';
    yield serializers.serialize(
      object.hasHours,
      specifiedType: const FullType(bool),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessOpenStatusResource object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessOpenStatusResourceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'is_open':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isOpen = valueDes;
          break;
        case r'has_hours':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasHours = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BusinessOpenStatusResource deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessOpenStatusResourceBuilder();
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

