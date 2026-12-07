//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_events_sync403_response.g.dart';

/// AttendanceEventsSync403Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync403Response implements Built<AttendanceEventsSync403Response, AttendanceEventsSync403ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceEventsSync403ResponseCodeEnum get code;
  // enum codeEnum {  attendance_forbidden,  };

  @BuiltValueField(wireName: r'message')
  AttendanceEventsSync403ResponseMessageEnum get message;
  // enum messageEnum {  Attendance access denied.,  };

  AttendanceEventsSync403Response._();

  factory AttendanceEventsSync403Response([void updates(AttendanceEventsSync403ResponseBuilder b)]) = _$AttendanceEventsSync403Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync403ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync403Response> get serializer => _$AttendanceEventsSync403ResponseSerializer();
}

class _$AttendanceEventsSync403ResponseSerializer implements PrimitiveSerializer<AttendanceEventsSync403Response> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync403Response, _$AttendanceEventsSync403Response];

  @override
  final String wireName = r'AttendanceEventsSync403Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync403Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceEventsSync403ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceEventsSync403ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync403Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventsSync403ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync403ResponseCodeEnum),
          ) as AttendanceEventsSync403ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync403ResponseMessageEnum),
          ) as AttendanceEventsSync403ResponseMessageEnum;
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
  AttendanceEventsSync403Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync403ResponseBuilder();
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

class AttendanceEventsSync403ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_forbidden')
  static const AttendanceEventsSync403ResponseCodeEnum attendanceForbidden = _$attendanceEventsSync403ResponseCodeEnum_attendanceForbidden;

  static Serializer<AttendanceEventsSync403ResponseCodeEnum> get serializer => _$attendanceEventsSync403ResponseCodeEnumSerializer;

  const AttendanceEventsSync403ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync403ResponseCodeEnum> get values => _$attendanceEventsSync403ResponseCodeEnumValues;
  static AttendanceEventsSync403ResponseCodeEnum valueOf(String name) => _$attendanceEventsSync403ResponseCodeEnumValueOf(name);
}

class AttendanceEventsSync403ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance access denied.')
  static const AttendanceEventsSync403ResponseMessageEnum attendanceAccessDeniedPeriod = _$attendanceEventsSync403ResponseMessageEnum_attendanceAccessDeniedPeriod;

  static Serializer<AttendanceEventsSync403ResponseMessageEnum> get serializer => _$attendanceEventsSync403ResponseMessageEnumSerializer;

  const AttendanceEventsSync403ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync403ResponseMessageEnum> get values => _$attendanceEventsSync403ResponseMessageEnumValues;
  static AttendanceEventsSync403ResponseMessageEnum valueOf(String name) => _$attendanceEventsSync403ResponseMessageEnumValueOf(name);
}

