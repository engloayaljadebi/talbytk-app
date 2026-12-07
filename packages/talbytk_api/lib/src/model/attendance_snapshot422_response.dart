//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot422_response.g.dart';

/// AttendanceSnapshot422Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceSnapshot422Response implements Built<AttendanceSnapshot422Response, AttendanceSnapshot422ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceSnapshot422ResponseCodeEnum get code;
  // enum codeEnum {  invalid_attendance_request,  };

  @BuiltValueField(wireName: r'message')
  AttendanceSnapshot422ResponseMessageEnum get message;
  // enum messageEnum {  Invalid attendance read parameters.,  };

  AttendanceSnapshot422Response._();

  factory AttendanceSnapshot422Response([void updates(AttendanceSnapshot422ResponseBuilder b)]) = _$AttendanceSnapshot422Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshot422ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot422Response> get serializer => _$AttendanceSnapshot422ResponseSerializer();
}

class _$AttendanceSnapshot422ResponseSerializer implements PrimitiveSerializer<AttendanceSnapshot422Response> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot422Response, _$AttendanceSnapshot422Response];

  @override
  final String wireName = r'AttendanceSnapshot422Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceSnapshot422ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceSnapshot422ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshot422ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot422ResponseCodeEnum),
          ) as AttendanceSnapshot422ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot422ResponseMessageEnum),
          ) as AttendanceSnapshot422ResponseMessageEnum;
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
  AttendanceSnapshot422Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshot422ResponseBuilder();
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

class AttendanceSnapshot422ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'invalid_attendance_request')
  static const AttendanceSnapshot422ResponseCodeEnum invalidAttendanceRequest = _$attendanceSnapshot422ResponseCodeEnum_invalidAttendanceRequest;

  static Serializer<AttendanceSnapshot422ResponseCodeEnum> get serializer => _$attendanceSnapshot422ResponseCodeEnumSerializer;

  const AttendanceSnapshot422ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot422ResponseCodeEnum> get values => _$attendanceSnapshot422ResponseCodeEnumValues;
  static AttendanceSnapshot422ResponseCodeEnum valueOf(String name) => _$attendanceSnapshot422ResponseCodeEnumValueOf(name);
}

class AttendanceSnapshot422ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Invalid attendance read parameters.')
  static const AttendanceSnapshot422ResponseMessageEnum invalidAttendanceReadParametersPeriod = _$attendanceSnapshot422ResponseMessageEnum_invalidAttendanceReadParametersPeriod;

  static Serializer<AttendanceSnapshot422ResponseMessageEnum> get serializer => _$attendanceSnapshot422ResponseMessageEnumSerializer;

  const AttendanceSnapshot422ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot422ResponseMessageEnum> get values => _$attendanceSnapshot422ResponseMessageEnumValues;
  static AttendanceSnapshot422ResponseMessageEnum valueOf(String name) => _$attendanceSnapshot422ResponseMessageEnumValueOf(name);
}

