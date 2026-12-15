//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_index200_response_links.g.dart';

/// NotificationIndex200ResponseLinks
///
/// Properties:
/// * [first] 
/// * [last] 
/// * [prev] 
/// * [next] 
@BuiltValue()
abstract class NotificationIndex200ResponseLinks implements Built<NotificationIndex200ResponseLinks, NotificationIndex200ResponseLinksBuilder> {
  @BuiltValueField(wireName: r'first')
  String? get first;

  @BuiltValueField(wireName: r'last')
  String? get last;

  @BuiltValueField(wireName: r'prev')
  String? get prev;

  @BuiltValueField(wireName: r'next')
  String? get next;

  NotificationIndex200ResponseLinks._();

  factory NotificationIndex200ResponseLinks([void updates(NotificationIndex200ResponseLinksBuilder b)]) = _$NotificationIndex200ResponseLinks;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationIndex200ResponseLinksBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationIndex200ResponseLinks> get serializer => _$NotificationIndex200ResponseLinksSerializer();
}

class _$NotificationIndex200ResponseLinksSerializer implements PrimitiveSerializer<NotificationIndex200ResponseLinks> {
  @override
  final Iterable<Type> types = const [NotificationIndex200ResponseLinks, _$NotificationIndex200ResponseLinks];

  @override
  final String wireName = r'NotificationIndex200ResponseLinks';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationIndex200ResponseLinks object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'first';
    yield object.first == null ? null : serializers.serialize(
      object.first,
      specifiedType: const FullType.nullable(String),
    );
    yield r'last';
    yield object.last == null ? null : serializers.serialize(
      object.last,
      specifiedType: const FullType.nullable(String),
    );
    yield r'prev';
    yield object.prev == null ? null : serializers.serialize(
      object.prev,
      specifiedType: const FullType.nullable(String),
    );
    yield r'next';
    yield object.next == null ? null : serializers.serialize(
      object.next,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationIndex200ResponseLinks object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationIndex200ResponseLinksBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'first':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.first = valueDes;
          break;
        case r'last':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.last = valueDes;
          break;
        case r'prev':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.prev = valueDes;
          break;
        case r'next':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.next = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationIndex200ResponseLinks deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationIndex200ResponseLinksBuilder();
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

