//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_restore422_response.g.dart';

/// AttendanceRestore422Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceRestore422Response implements Built<AttendanceRestore422Response, AttendanceRestore422ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceRestore422ResponseCodeEnum get code;
  // enum codeEnum {  invalid_attendance_request,  };

  @BuiltValueField(wireName: r'message')
  AttendanceRestore422ResponseMessageEnum get message;
  // enum messageEnum {  Invalid attendance restore parameters.,  };

  AttendanceRestore422Response._();

  factory AttendanceRestore422Response([void updates(AttendanceRestore422ResponseBuilder b)]) = _$AttendanceRestore422Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestore422ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestore422Response> get serializer => _$AttendanceRestore422ResponseSerializer();
}

class _$AttendanceRestore422ResponseSerializer implements PrimitiveSerializer<AttendanceRestore422Response> {
  @override
  final Iterable<Type> types = const [AttendanceRestore422Response, _$AttendanceRestore422Response];

  @override
  final String wireName = r'AttendanceRestore422Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestore422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceRestore422ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceRestore422ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestore422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceRestore422ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore422ResponseCodeEnum),
          ) as AttendanceRestore422ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore422ResponseMessageEnum),
          ) as AttendanceRestore422ResponseMessageEnum;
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
  AttendanceRestore422Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestore422ResponseBuilder();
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

class AttendanceRestore422ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'invalid_attendance_request')
  static const AttendanceRestore422ResponseCodeEnum invalidAttendanceRequest = _$attendanceRestore422ResponseCodeEnum_invalidAttendanceRequest;

  static Serializer<AttendanceRestore422ResponseCodeEnum> get serializer => _$attendanceRestore422ResponseCodeEnumSerializer;

  const AttendanceRestore422ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore422ResponseCodeEnum> get values => _$attendanceRestore422ResponseCodeEnumValues;
  static AttendanceRestore422ResponseCodeEnum valueOf(String name) => _$attendanceRestore422ResponseCodeEnumValueOf(name);
}

class AttendanceRestore422ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid attendance restore parameters.')
  static const AttendanceRestore422ResponseMessageEnum invalidAttendanceRestoreParametersPeriod = _$attendanceRestore422ResponseMessageEnum_invalidAttendanceRestoreParametersPeriod;

  static Serializer<AttendanceRestore422ResponseMessageEnum> get serializer => _$attendanceRestore422ResponseMessageEnumSerializer;

  const AttendanceRestore422ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore422ResponseMessageEnum> get values => _$attendanceRestore422ResponseMessageEnumValues;
  static AttendanceRestore422ResponseMessageEnum valueOf(String name) => _$attendanceRestore422ResponseMessageEnumValueOf(name);
}

