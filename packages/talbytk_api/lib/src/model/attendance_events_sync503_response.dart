//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_events_sync503_response_any_of1.dart';
import 'package:talbytk_api/src/model/attendance_events_sync503_response_any_of.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'attendance_events_sync503_response.g.dart';

/// AttendanceEventsSync503Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync503Response implements Built<AttendanceEventsSync503Response, AttendanceEventsSync503ResponseBuilder> {
  /// Any Of [AttendanceEventsSync503ResponseAnyOf], [AttendanceEventsSync503ResponseAnyOf1]
  AnyOf get anyOf;

  AttendanceEventsSync503Response._();

  factory AttendanceEventsSync503Response([void updates(AttendanceEventsSync503ResponseBuilder b)]) = _$AttendanceEventsSync503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync503Response> get serializer => _$AttendanceEventsSync503ResponseSerializer();
}

class _$AttendanceEventsSync503ResponseSerializer implements PrimitiveSerializer<AttendanceEventsSync503Response> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync503Response, _$AttendanceEventsSync503Response];

  @override
  final String wireName = r'AttendanceEventsSync503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  AttendanceEventsSync503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync503ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(AttendanceEventsSync503ResponseAnyOf), FullType(AttendanceEventsSync503ResponseAnyOf1), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

class AttendanceEventsSync503ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceEventsSync503ResponseCodeEnum attendanceDisabled = _$attendanceEventsSync503ResponseCodeEnum_attendanceDisabled;

  static Serializer<AttendanceEventsSync503ResponseCodeEnum> get serializer => _$attendanceEventsSync503ResponseCodeEnumSerializer;

  const AttendanceEventsSync503ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseCodeEnum> get values => _$attendanceEventsSync503ResponseCodeEnumValues;
  static AttendanceEventsSync503ResponseCodeEnum valueOf(String name) => _$attendanceEventsSync503ResponseCodeEnumValueOf(name);
}

class AttendanceEventsSync503ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance events unavailable.')
  static const AttendanceEventsSync503ResponseMessageEnum attendanceEventsUnavailablePeriod = _$attendanceEventsSync503ResponseMessageEnum_attendanceEventsUnavailablePeriod;

  static Serializer<AttendanceEventsSync503ResponseMessageEnum> get serializer => _$attendanceEventsSync503ResponseMessageEnumSerializer;

  const AttendanceEventsSync503ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseMessageEnum> get values => _$attendanceEventsSync503ResponseMessageEnumValues;
  static AttendanceEventsSync503ResponseMessageEnum valueOf(String name) => _$attendanceEventsSync503ResponseMessageEnumValueOf(name);
}

