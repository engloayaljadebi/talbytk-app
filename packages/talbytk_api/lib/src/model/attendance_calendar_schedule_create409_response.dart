//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_calendar_schedule_create409_response.g.dart';

/// AttendanceCalendarScheduleCreate409Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate409Response implements Built<AttendanceCalendarScheduleCreate409Response, AttendanceCalendarScheduleCreate409ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendanceCalendarScheduleCreate409ResponseMessageEnum get message;
  // enum messageEnum {  Calendar conflict or operation not permitted.,  };

  AttendanceCalendarScheduleCreate409Response._();

  factory AttendanceCalendarScheduleCreate409Response([void updates(AttendanceCalendarScheduleCreate409ResponseBuilder b)]) = _$AttendanceCalendarScheduleCreate409Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate409ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate409Response> get serializer => _$AttendanceCalendarScheduleCreate409ResponseSerializer();
}

class _$AttendanceCalendarScheduleCreate409ResponseSerializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate409Response> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate409Response, _$AttendanceCalendarScheduleCreate409Response];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate409Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceCalendarScheduleCreate409ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceCalendarScheduleCreate409ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceCalendarScheduleCreate409ResponseMessageEnum),
          ) as AttendanceCalendarScheduleCreate409ResponseMessageEnum;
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
  AttendanceCalendarScheduleCreate409Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate409ResponseBuilder();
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

class AttendanceCalendarScheduleCreate409ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Calendar conflict or operation not permitted.')
  static const AttendanceCalendarScheduleCreate409ResponseMessageEnum calendarConflictOrOperationNotPermittedPeriod = _$attendanceCalendarScheduleCreate409ResponseMessageEnum_calendarConflictOrOperationNotPermittedPeriod;

  static Serializer<AttendanceCalendarScheduleCreate409ResponseMessageEnum> get serializer => _$attendanceCalendarScheduleCreate409ResponseMessageEnumSerializer;

  const AttendanceCalendarScheduleCreate409ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate409ResponseMessageEnum> get values => _$attendanceCalendarScheduleCreate409ResponseMessageEnumValues;
  static AttendanceCalendarScheduleCreate409ResponseMessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate409ResponseMessageEnumValueOf(name);
}

