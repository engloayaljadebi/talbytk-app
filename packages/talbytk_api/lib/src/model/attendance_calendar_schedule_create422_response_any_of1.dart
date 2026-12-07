//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_calendar_schedule_create422_response_any_of1.g.dart';

/// AttendanceCalendarScheduleCreate422ResponseAnyOf1
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate422ResponseAnyOf1 implements Built<AttendanceCalendarScheduleCreate422ResponseAnyOf1, AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'message')
  AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum get message;
  // enum messageEnum {  Invalid operation.,  };

  AttendanceCalendarScheduleCreate422ResponseAnyOf1._();

  factory AttendanceCalendarScheduleCreate422ResponseAnyOf1([void updates(AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder b)]) = _$AttendanceCalendarScheduleCreate422ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOf1> get serializer => _$AttendanceCalendarScheduleCreate422ResponseAnyOf1Serializer();
}

class _$AttendanceCalendarScheduleCreate422ResponseAnyOf1Serializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate422ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate422ResponseAnyOf1, _$AttendanceCalendarScheduleCreate422ResponseAnyOf1];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate422ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum),
          ) as AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum;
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
  AttendanceCalendarScheduleCreate422ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder();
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

class AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid operation.')
  static const AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum invalidOperationPeriod = _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum_invalidOperationPeriod;

  static Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum> get serializer => _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumSerializer;

  const AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum> get values => _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumValues;
  static AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumValueOf(name);
}

