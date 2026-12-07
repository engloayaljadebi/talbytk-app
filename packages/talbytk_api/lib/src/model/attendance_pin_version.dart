//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_version.g.dart';

/// AttendancePinVersion
///
/// Properties:
/// * [pinVersion] 
@BuiltValue()
abstract class AttendancePinVersion implements Built<AttendancePinVersion, AttendancePinVersionBuilder> {
  @BuiltValueField(wireName: r'pin_version')
  int get pinVersion;

  AttendancePinVersion._();

  factory AttendancePinVersion([void updates(AttendancePinVersionBuilder b)]) = _$AttendancePinVersion;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinVersionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinVersion> get serializer => _$AttendancePinVersionSerializer();
}

class _$AttendancePinVersionSerializer implements PrimitiveSerializer<AttendancePinVersion> {
  @override
  final Iterable<Type> types = const [AttendancePinVersion, _$AttendancePinVersion];

  @override
  final String wireName = r'AttendancePinVersion';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinVersion object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'pin_version';
    yield serializers.serialize(
      object.pinVersion,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinVersion object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinVersionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'pin_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pinVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendancePinVersion deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinVersionBuilder();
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

