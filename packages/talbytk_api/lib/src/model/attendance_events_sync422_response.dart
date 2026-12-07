//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_events_sync422_response.g.dart';

/// AttendanceEventsSync422Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync422Response implements Built<AttendanceEventsSync422Response, AttendanceEventsSync422ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceEventsSync422ResponseCodeEnum get code;
  // enum codeEnum {  invalid_attendance_request,  };

  @BuiltValueField(wireName: r'message')
  AttendanceEventsSync422ResponseMessageEnum get message;
  // enum messageEnum {  Invalid attendance data.,  };

  AttendanceEventsSync422Response._();

  factory AttendanceEventsSync422Response([void updates(AttendanceEventsSync422ResponseBuilder b)]) = _$AttendanceEventsSync422Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync422ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync422Response> get serializer => _$AttendanceEventsSync422ResponseSerializer();
}

class _$AttendanceEventsSync422ResponseSerializer implements PrimitiveSerializer<AttendanceEventsSync422Response> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync422Response, _$AttendanceEventsSync422Response];

  @override
  final String wireName = r'AttendanceEventsSync422Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceEventsSync422ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceEventsSync422ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventsSync422ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync422ResponseCodeEnum),
          ) as AttendanceEventsSync422ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync422ResponseMessageEnum),
          ) as AttendanceEventsSync422ResponseMessageEnum;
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
  AttendanceEventsSync422Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync422ResponseBuilder();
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

class AttendanceEventsSync422ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'invalid_attendance_request')
  static const AttendanceEventsSync422ResponseCodeEnum invalidAttendanceRequest = _$attendanceEventsSync422ResponseCodeEnum_invalidAttendanceRequest;

  static Serializer<AttendanceEventsSync422ResponseCodeEnum> get serializer => _$attendanceEventsSync422ResponseCodeEnumSerializer;

  const AttendanceEventsSync422ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync422ResponseCodeEnum> get values => _$attendanceEventsSync422ResponseCodeEnumValues;
  static AttendanceEventsSync422ResponseCodeEnum valueOf(String name) => _$attendanceEventsSync422ResponseCodeEnumValueOf(name);
}

class AttendanceEventsSync422ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid attendance data.')
  static const AttendanceEventsSync422ResponseMessageEnum invalidAttendanceDataPeriod = _$attendanceEventsSync422ResponseMessageEnum_invalidAttendanceDataPeriod;

  static Serializer<AttendanceEventsSync422ResponseMessageEnum> get serializer => _$attendanceEventsSync422ResponseMessageEnumSerializer;

  const AttendanceEventsSync422ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync422ResponseMessageEnum> get values => _$attendanceEventsSync422ResponseMessageEnumValues;
  static AttendanceEventsSync422ResponseMessageEnum valueOf(String name) => _$attendanceEventsSync422ResponseMessageEnumValueOf(name);
}

