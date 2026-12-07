//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_versioned_id.g.dart';

/// AttendanceVersionedId
///
/// Properties:
/// * [id] 
/// * [version] 
@BuiltValue()
abstract class AttendanceVersionedId implements Built<AttendanceVersionedId, AttendanceVersionedIdBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'version')
  int get version;

  AttendanceVersionedId._();

  factory AttendanceVersionedId([void updates(AttendanceVersionedIdBuilder b)]) = _$AttendanceVersionedId;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceVersionedIdBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceVersionedId> get serializer => _$AttendanceVersionedIdSerializer();
}

class _$AttendanceVersionedIdSerializer implements PrimitiveSerializer<AttendanceVersionedId> {
  @override
  final Iterable<Type> types = const [AttendanceVersionedId, _$AttendanceVersionedId];

  @override
  final String wireName = r'AttendanceVersionedId';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceVersionedId object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceVersionedId object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceVersionedIdBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceVersionedId deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceVersionedIdBuilder();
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

