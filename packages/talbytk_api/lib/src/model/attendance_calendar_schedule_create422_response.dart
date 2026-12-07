//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create422_response_any_of.dart';
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create422_response_any_of1.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'attendance_calendar_schedule_create422_response.g.dart';

/// AttendanceCalendarScheduleCreate422Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendanceCalendarScheduleCreate422Response implements Built<AttendanceCalendarScheduleCreate422Response, AttendanceCalendarScheduleCreate422ResponseBuilder> {
  /// Any Of [AttendanceCalendarScheduleCreate422ResponseAnyOf], [AttendanceCalendarScheduleCreate422ResponseAnyOf1]
  AnyOf get anyOf;

  AttendanceCalendarScheduleCreate422Response._();

  factory AttendanceCalendarScheduleCreate422Response([void updates(AttendanceCalendarScheduleCreate422ResponseBuilder b)]) = _$AttendanceCalendarScheduleCreate422Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceCalendarScheduleCreate422ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceCalendarScheduleCreate422Response> get serializer => _$AttendanceCalendarScheduleCreate422ResponseSerializer();
}

class _$AttendanceCalendarScheduleCreate422ResponseSerializer implements PrimitiveSerializer<AttendanceCalendarScheduleCreate422Response> {
  @override
  final Iterable<Type> types = const [AttendanceCalendarScheduleCreate422Response, _$AttendanceCalendarScheduleCreate422Response];

  @override
  final String wireName = r'AttendanceCalendarScheduleCreate422Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceCalendarScheduleCreate422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  AttendanceCalendarScheduleCreate422Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceCalendarScheduleCreate422ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(AttendanceCalendarScheduleCreate422ResponseAnyOf), FullType(AttendanceCalendarScheduleCreate422ResponseAnyOf1), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

class AttendanceCalendarScheduleCreate422ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid operation.')
  static const AttendanceCalendarScheduleCreate422ResponseMessageEnum invalidOperationPeriod = _$attendanceCalendarScheduleCreate422ResponseMessageEnum_invalidOperationPeriod;

  static Serializer<AttendanceCalendarScheduleCreate422ResponseMessageEnum> get serializer => _$attendanceCalendarScheduleCreate422ResponseMessageEnumSerializer;

  const AttendanceCalendarScheduleCreate422ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceCalendarScheduleCreate422ResponseMessageEnum> get values => _$attendanceCalendarScheduleCreate422ResponseMessageEnumValues;
  static AttendanceCalendarScheduleCreate422ResponseMessageEnum valueOf(String name) => _$attendanceCalendarScheduleCreate422ResponseMessageEnumValueOf(name);
}

