//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot409_response.g.dart';

/// AttendanceSnapshot409Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceSnapshot409Response implements Built<AttendanceSnapshot409Response, AttendanceSnapshot409ResponseBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceSnapshot409ResponseCodeEnum get code;
  // enum codeEnum {  attendance_read_conflict,  };

  @BuiltValueField(wireName: r'message')
  AttendanceSnapshot409ResponseMessageEnum get message;
  // enum messageEnum {  Attendance context or range unavailable.,  };

  AttendanceSnapshot409Response._();

  factory AttendanceSnapshot409Response([void updates(AttendanceSnapshot409ResponseBuilder b)]) = _$AttendanceSnapshot409Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshot409ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot409Response> get serializer => _$AttendanceSnapshot409ResponseSerializer();
}

class _$AttendanceSnapshot409ResponseSerializer implements PrimitiveSerializer<AttendanceSnapshot409Response> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot409Response, _$AttendanceSnapshot409Response];

  @override
  final String wireName = r'AttendanceSnapshot409Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceSnapshot409ResponseCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceSnapshot409ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot409Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshot409ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot409ResponseCodeEnum),
          ) as AttendanceSnapshot409ResponseCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot409ResponseMessageEnum),
          ) as AttendanceSnapshot409ResponseMessageEnum;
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
  AttendanceSnapshot409Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshot409ResponseBuilder();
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

class AttendanceSnapshot409ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_read_conflict')
  static const AttendanceSnapshot409ResponseCodeEnum attendanceReadConflict = _$attendanceSnapshot409ResponseCodeEnum_attendanceReadConflict;

  static Serializer<AttendanceSnapshot409ResponseCodeEnum> get serializer => _$attendanceSnapshot409ResponseCodeEnumSerializer;

  const AttendanceSnapshot409ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot409ResponseCodeEnum> get values => _$attendanceSnapshot409ResponseCodeEnumValues;
  static AttendanceSnapshot409ResponseCodeEnum valueOf(String name) => _$attendanceSnapshot409ResponseCodeEnumValueOf(name);
}

class AttendanceSnapshot409ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance context or range unavailable.')
  static const AttendanceSnapshot409ResponseMessageEnum attendanceContextOrRangeUnavailablePeriod = _$attendanceSnapshot409ResponseMessageEnum_attendanceContextOrRangeUnavailablePeriod;

  static Serializer<AttendanceSnapshot409ResponseMessageEnum> get serializer => _$attendanceSnapshot409ResponseMessageEnumSerializer;

  const AttendanceSnapshot409ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot409ResponseMessageEnum> get values => _$attendanceSnapshot409ResponseMessageEnumValues;
  static AttendanceSnapshot409ResponseMessageEnum valueOf(String name) => _$attendanceSnapshot409ResponseMessageEnumValueOf(name);
}

