//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_index200_response_meta_links_inner.g.dart';

/// NotificationIndex200ResponseMetaLinksInner
///
/// Properties:
/// * [url] 
/// * [label] 
/// * [active] 
@BuiltValue()
abstract class NotificationIndex200ResponseMetaLinksInner implements Built<NotificationIndex200ResponseMetaLinksInner, NotificationIndex200ResponseMetaLinksInnerBuilder> {
  @BuiltValueField(wireName: r'url')
  String? get url;

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'active')
  bool get active;

  NotificationIndex200ResponseMetaLinksInner._();

  factory NotificationIndex200ResponseMetaLinksInner([void updates(NotificationIndex200ResponseMetaLinksInnerBuilder b)]) = _$NotificationIndex200ResponseMetaLinksInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationIndex200ResponseMetaLinksInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationIndex200ResponseMetaLinksInner> get serializer => _$NotificationIndex200ResponseMetaLinksInnerSerializer();
}

class _$NotificationIndex200ResponseMetaLinksInnerSerializer implements PrimitiveSerializer<NotificationIndex200ResponseMetaLinksInner> {
  @override
  final Iterable<Type> types = const [NotificationIndex200ResponseMetaLinksInner, _$NotificationIndex200ResponseMetaLinksInner];

  @override
  final String wireName = r'NotificationIndex200ResponseMetaLinksInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationIndex200ResponseMetaLinksInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'url';
    yield object.url == null ? null : serializers.serialize(
      object.url,
      specifiedType: const FullType.nullable(String),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
    yield r'active';
    yield serializers.serialize(
      object.active,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationIndex200ResponseMetaLinksInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationIndex200ResponseMetaLinksInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.url = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.active = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationIndex200ResponseMetaLinksInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationIndex200ResponseMetaLinksInnerBuilder();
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

