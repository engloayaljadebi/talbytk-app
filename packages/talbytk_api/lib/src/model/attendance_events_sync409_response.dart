//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_events_sync409_response.g.dart';

/// AttendanceEventsSync409Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync409Response implements Built<AttendanceEventsSync409Response, AttendanceEventsSync409ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceEventsSync409ResponseCodeEnum get code;
  // enum codeEnum {  check_in_dependency_required,  idempotency_conflict,  attendance_already_exists,  attendance_period_open,  stale_attendance_version,  attendance_conflict,  };

  @BuiltValueField(wireName: r'message')
  AttendanceEventsSync409ResponseMessageEnum get message;
  // enum messageEnum {  Attendance conflict or operation not permitted.,  };

  AttendanceEventsSync409Response._();

  factory AttendanceEventsSync409Response([void updates(AttendanceEventsSync409ResponseBuilder b)]) = _$AttendanceEventsSync409Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync409ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync409Response> get serializer => _$AttendanceEventsSync409ResponseSerializer();
}

class _$AttendanceEventsSync409ResponseSerializer implements PrimitiveSerializer<AttendanceEventsSync409Response> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync409Response, _$AttendanceEventsSync409Response];

  @override
  final String wireName = r'AttendanceEventsSync409Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceEventsSync409ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceEventsSync409ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventsSync409ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync409ResponseCodeEnum),
          ) as AttendanceEventsSync409ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync409ResponseMessageEnum),
          ) as AttendanceEventsSync409ResponseMessageEnum;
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
  AttendanceEventsSync409Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync409ResponseBuilder();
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

class AttendanceEventsSync409ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in_dependency_required')
  static const AttendanceEventsSync409ResponseCodeEnum checkInDependencyRequired = _$attendanceEventsSync409ResponseCodeEnum_checkInDependencyRequired;
  @BuiltValueEnumConst(wireName: r'idempotency_conflict')
  static const AttendanceEventsSync409ResponseCodeEnum idempotencyConflict = _$attendanceEventsSync409ResponseCodeEnum_idempotencyConflict;
  @BuiltValueEnumConst(wireName: r'attendance_already_exists')
  static const AttendanceEventsSync409ResponseCodeEnum attendanceAlreadyExists = _$attendanceEventsSync409ResponseCodeEnum_attendanceAlreadyExists;
  @BuiltValueEnumConst(wireName: r'attendance_period_open')
  static const AttendanceEventsSync409ResponseCodeEnum attendancePeriodOpen = _$attendanceEventsSync409ResponseCodeEnum_attendancePeriodOpen;
  @BuiltValueEnumConst(wireName: r'stale_attendance_version')
  static const AttendanceEventsSync409ResponseCodeEnum staleAttendanceVersion = _$attendanceEventsSync409ResponseCodeEnum_staleAttendanceVersion;
  @BuiltValueEnumConst(wireName: r'attendance_conflict')
  static const AttendanceEventsSync409ResponseCodeEnum attendanceConflict = _$attendanceEventsSync409ResponseCodeEnum_attendanceConflict;

  static Serializer<AttendanceEventsSync409ResponseCodeEnum> get serializer => _$attendanceEventsSync409ResponseCodeEnumSerializer;

  const AttendanceEventsSync409ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync409ResponseCodeEnum> get values => _$attendanceEventsSync409ResponseCodeEnumValues;
  static AttendanceEventsSync409ResponseCodeEnum valueOf(String name) => _$attendanceEventsSync409ResponseCodeEnumValueOf(name);
}

class AttendanceEventsSync409ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance conflict or operation not permitted.')
  static const AttendanceEventsSync409ResponseMessageEnum attendanceConflictOrOperationNotPermittedPeriod = _$attendanceEventsSync409ResponseMessageEnum_attendanceConflictOrOperationNotPermittedPeriod;

  static Serializer<AttendanceEventsSync409ResponseMessageEnum> get serializer => _$attendanceEventsSync409ResponseMessageEnumSerializer;

  const AttendanceEventsSync409ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync409ResponseMessageEnum> get values => _$attendanceEventsSync409ResponseMessageEnumValues;
  static AttendanceEventsSync409ResponseMessageEnum valueOf(String name) => _$attendanceEventsSync409ResponseMessageEnumValueOf(name);
}

