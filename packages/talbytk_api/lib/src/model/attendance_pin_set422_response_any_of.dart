//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_set422_response_any_of.g.dart';

/// AttendancePinSet422ResponseAnyOf
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendancePinSet422ResponseAnyOf implements Built<AttendancePinSet422ResponseAnyOf, AttendancePinSet422ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendancePinSet422ResponseAnyOfMessageEnum get message;
  // enum messageEnum {  Attendance PIN verification denied.,  };

  AttendancePinSet422ResponseAnyOf._();

  factory AttendancePinSet422ResponseAnyOf([void updates(AttendancePinSet422ResponseAnyOfBuilder b)]) = _$AttendancePinSet422ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinSet422ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinSet422ResponseAnyOf> get serializer => _$AttendancePinSet422ResponseAnyOfSerializer();
}

class _$AttendancePinSet422ResponseAnyOfSerializer implements PrimitiveSerializer<AttendancePinSet422ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [AttendancePinSet422ResponseAnyOf, _$AttendancePinSet422ResponseAnyOf];

  @override
  final String wireName = r'AttendancePinSet422ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendancePinSet422ResponseAnyOfMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinSet422ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinSet422ResponseAnyOfMessageEnum),
          ) as AttendancePinSet422ResponseAnyOfMessageEnum;
          result.message = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendancePinSet422ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinSet422ResponseAnyOfBuilder();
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

class AttendancePinSet422ResponseAnyOfMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance PIN verification denied.')
  static const AttendancePinSet422ResponseAnyOfMessageEnum attendancePINVerificationDeniedPeriod = _$attendancePinSet422ResponseAnyOfMessageEnum_attendancePINVerificationDeniedPeriod;

  static Serializer<AttendancePinSet422ResponseAnyOfMessageEnum> get serializer => _$attendancePinSet422ResponseAnyOfMessageEnumSerializer;

  const AttendancePinSet422ResponseAnyOfMessageEnum._(String name): super(name);

  static BuiltSet<AttendancePinSet422ResponseAnyOfMessageEnum> get values => _$attendancePinSet422ResponseAnyOfMessageEnumValues;
  static AttendancePinSet422ResponseAnyOfMessageEnum valueOf(String name) => _$attendancePinSet422ResponseAnyOfMessageEnumValueOf(name);
}

