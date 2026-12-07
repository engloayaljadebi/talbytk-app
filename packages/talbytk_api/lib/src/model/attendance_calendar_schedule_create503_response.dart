//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_calendar_schedule_create503_response.g.dart';

/// AttendanceCalendarScheduleCreate503Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate503Response implements Built<AttendanceCalendarScheduleCreate503Response, AttendanceCalendarScheduleCreate503ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendanceCalendarScheduleCreate503ResponseMessageEnum get message;
  // enum messageEnum {  Attendance calendar unavailable.,  };

  AttendanceCalendarScheduleCreate503Response._();

  factory AttendanceCalendarScheduleCreate503Response([void updates(AttendanceCalendarScheduleCreate503ResponseBuilder b)]) = _$AttendanceCalendarScheduleCreate503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate503Response> get serializer => _$AttendanceCalendarScheduleCreate503ResponseSerializer();
}

class _$AttendanceCalendarScheduleCreate503ResponseSerializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate503Response> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate503Response, _$AttendanceCalendarScheduleCreate503Response];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceCalendarScheduleCreate503ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceCalendarScheduleCreate503ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceCalendarScheduleCreate503ResponseMessageEnum),
          ) as AttendanceCalendarScheduleCreate503ResponseMessageEnum;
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
  AttendanceCalendarScheduleCreate503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate503ResponseBuilder();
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

class AttendanceCalendarScheduleCreate503ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance calendar unavailable.')
  static const AttendanceCalendarScheduleCreate503ResponseMessageEnum attendanceCalendarUnavailablePeriod = _$attendanceCalendarScheduleCreate503ResponseMessageEnum_attendanceCalendarUnavailablePeriod;

  static Serializer<AttendanceCalendarScheduleCreate503ResponseMessageEnum> get serializer => _$attendanceCalendarScheduleCreate503ResponseMessageEnumSerializer;

  const AttendanceCalendarScheduleCreate503ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate503ResponseMessageEnum> get values => _$attendanceCalendarScheduleCreate503ResponseMessageEnumValues;
  static AttendanceCalendarScheduleCreate503ResponseMessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate503ResponseMessageEnumValueOf(name);
}

