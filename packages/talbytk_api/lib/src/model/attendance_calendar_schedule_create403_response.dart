//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_calendar_schedule_create403_response.g.dart';

/// AttendanceCalendarScheduleCreate403Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate403Response implements Built<AttendanceCalendarScheduleCreate403Response, AttendanceCalendarScheduleCreate403ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendanceCalendarScheduleCreate403ResponseMessageEnum get message;
  // enum messageEnum {  Attendance access denied.,  };

  AttendanceCalendarScheduleCreate403Response._();

  factory AttendanceCalendarScheduleCreate403Response([void updates(AttendanceCalendarScheduleCreate403ResponseBuilder b)]) = _$AttendanceCalendarScheduleCreate403Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate403ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate403Response> get serializer => _$AttendanceCalendarScheduleCreate403ResponseSerializer();
}

class _$AttendanceCalendarScheduleCreate403ResponseSerializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate403Response> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate403Response, _$AttendanceCalendarScheduleCreate403Response];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate403Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate403Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceCalendarScheduleCreate403ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate403Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceCalendarScheduleCreate403ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceCalendarScheduleCreate403ResponseMessageEnum),
          ) as AttendanceCalendarScheduleCreate403ResponseMessageEnum;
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
  AttendanceCalendarScheduleCreate403Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate403ResponseBuilder();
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

class AttendanceCalendarScheduleCreate403ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance access denied.')
  static const AttendanceCalendarScheduleCreate403ResponseMessageEnum attendanceAccessDeniedPeriod = _$attendanceCalendarScheduleCreate403ResponseMessageEnum_attendanceAccessDeniedPeriod;

  static Serializer<AttendanceCalendarScheduleCreate403ResponseMessageEnum> get serializer => _$attendanceCalendarScheduleCreate403ResponseMessageEnumSerializer;

  const AttendanceCalendarScheduleCreate403ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate403ResponseMessageEnum> get values => _$attendanceCalendarScheduleCreate403ResponseMessageEnumValues;
  static AttendanceCalendarScheduleCreate403ResponseMessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate403ResponseMessageEnumValueOf(name);
}

