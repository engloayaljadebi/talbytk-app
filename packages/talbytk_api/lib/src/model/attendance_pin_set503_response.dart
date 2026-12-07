//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_set503_response.g.dart';

/// AttendancePinSet503Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendancePinSet503Response implements Built<AttendancePinSet503Response, AttendancePinSet503ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  AttendancePinSet503ResponseMessageEnum get message;
  // enum messageEnum {  Attendance PIN service unavailable.,  };

  AttendancePinSet503Response._();

  factory AttendancePinSet503Response([void updates(AttendancePinSet503ResponseBuilder b)]) = _$AttendancePinSet503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinSet503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinSet503Response> get serializer => _$AttendancePinSet503ResponseSerializer();
}

class _$AttendancePinSet503ResponseSerializer implements PrimitiveSerializer<AttendancePinSet503Response> {
  @override
  final Iterable<Type> types = const [AttendancePinSet503Response, _$AttendancePinSet503Response];

  @override
  final String wireName = r'AttendancePinSet503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinSet503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendancePinSet503ResponseMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinSet503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinSet503ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinSet503ResponseMessageEnum),
          ) as AttendancePinSet503ResponseMessageEnum;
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
  AttendancePinSet503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinSet503ResponseBuilder();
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

class AttendancePinSet503ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance PIN service unavailable.')
  static const AttendancePinSet503ResponseMessageEnum attendancePINServiceUnavailablePeriod = _$attendancePinSet503ResponseMessageEnum_attendancePINServiceUnavailablePeriod;

  static Serializer<AttendancePinSet503ResponseMessageEnum> get serializer => _$attendancePinSet503ResponseMessageEnumSerializer;

  const AttendancePinSet503ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendancePinSet503ResponseMessageEnum> get values => _$attendancePinSet503ResponseMessageEnumValues;
  static AttendancePinSet503ResponseMessageEnum valueOf(String name) => _$attendancePinSet503ResponseMessageEnumValueOf(name);
}

