//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_set422_response_any_of1.g.dart';

/// AttendancePinSet422ResponseAnyOf1
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendancePinSet422ResponseAnyOf1 implements Built<AttendancePinSet422ResponseAnyOf1, AttendancePinSet422ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'message')
  AttendancePinSet422ResponseAnyOf1MessageEnum get message;
  // enum messageEnum {  PIN must be a string of 4 to 8 ASCII digits.,  };

  AttendancePinSet422ResponseAnyOf1._();

  factory AttendancePinSet422ResponseAnyOf1([void updates(AttendancePinSet422ResponseAnyOf1Builder b)]) = _$AttendancePinSet422ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinSet422ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinSet422ResponseAnyOf1> get serializer => _$AttendancePinSet422ResponseAnyOf1Serializer();
}

class _$AttendancePinSet422ResponseAnyOf1Serializer implements PrimitiveSerializer<AttendancePinSet422ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [AttendancePinSet422ResponseAnyOf1, _$AttendancePinSet422ResponseAnyOf1];

  @override
  final String wireName = r'AttendancePinSet422ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendancePinSet422ResponseAnyOf1MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinSet422ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinSet422ResponseAnyOf1MessageEnum),
          ) as AttendancePinSet422ResponseAnyOf1MessageEnum;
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
  AttendancePinSet422ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinSet422ResponseAnyOf1Builder();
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

class AttendancePinSet422ResponseAnyOf1MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PIN must be a string of 4 to 8 ASCII digits.')
  static const AttendancePinSet422ResponseAnyOf1MessageEnum pINMustBeAStringOf4To8ASCIIDigitsPeriod = _$attendancePinSet422ResponseAnyOf1MessageEnum_pINMustBeAStringOf4To8ASCIIDigitsPeriod;

  static Serializer<AttendancePinSet422ResponseAnyOf1MessageEnum> get serializer => _$attendancePinSet422ResponseAnyOf1MessageEnumSerializer;

  const AttendancePinSet422ResponseAnyOf1MessageEnum._(String name): super(name);

  static BuiltSet<AttendancePinSet422ResponseAnyOf1MessageEnum> get values => _$attendancePinSet422ResponseAnyOf1MessageEnumValues;
  static AttendancePinSet422ResponseAnyOf1MessageEnum valueOf(String name) => _$attendancePinSet422ResponseAnyOf1MessageEnumValueOf(name);
}

