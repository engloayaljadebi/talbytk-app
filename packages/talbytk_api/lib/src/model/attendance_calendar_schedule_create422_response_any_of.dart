//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_calendar_schedule_create422_response_any_of.g.dart';

/// AttendanceCalendarScheduleCreate422ResponseAnyOf
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate422ResponseAnyOf implements Built<AttendanceCalendarScheduleCreate422ResponseAnyOf, AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum get message;
  // enum messageEnum {  Invalid calendar data.,  };

  AttendanceCalendarScheduleCreate422ResponseAnyOf._();

  factory AttendanceCalendarScheduleCreate422ResponseAnyOf([void updates(AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder b)]) = _$AttendanceCalendarScheduleCreate422ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOf> get serializer => _$AttendanceCalendarScheduleCreate422ResponseAnyOfSerializer();
}

class _$AttendanceCalendarScheduleCreate422ResponseAnyOfSerializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate422ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate422ResponseAnyOf, _$AttendanceCalendarScheduleCreate422ResponseAnyOf];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate422ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum),
          ) as AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum;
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
  AttendanceCalendarScheduleCreate422ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder();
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

class AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid calendar data.')
  static const AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum invalidCalendarDataPeriod = _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum_invalidCalendarDataPeriod;

  static Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum> get serializer => _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumSerializer;

  const AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum> get values => _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumValues;
  static AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumValueOf(name);
}

