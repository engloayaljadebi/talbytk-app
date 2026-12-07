//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_events_sync503_response_any_of.g.dart';

/// AttendanceEventsSync503ResponseAnyOf
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync503ResponseAnyOf implements Built<AttendanceEventsSync503ResponseAnyOf, AttendanceEventsSync503ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceEventsSync503ResponseAnyOfCodeEnum get code;
  // enum codeEnum {  attendance_unavailable,  };

  @BuiltValueField(wireName: r'message')
  AttendanceEventsSync503ResponseAnyOfMessageEnum get message;
  // enum messageEnum {  Attendance events unavailable.,  };

  AttendanceEventsSync503ResponseAnyOf._();

  factory AttendanceEventsSync503ResponseAnyOf([void updates(AttendanceEventsSync503ResponseAnyOfBuilder b)]) = _$AttendanceEventsSync503ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync503ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync503ResponseAnyOf> get serializer => _$AttendanceEventsSync503ResponseAnyOfSerializer();
}

class _$AttendanceEventsSync503ResponseAnyOfSerializer implements PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync503ResponseAnyOf, _$AttendanceEventsSync503ResponseAnyOf];

  @override
  final String wireName = r'AttendanceEventsSync503ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOfCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOfMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventsSync503ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOfCodeEnum),
          ) as AttendanceEventsSync503ResponseAnyOfCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOfMessageEnum),
          ) as AttendanceEventsSync503ResponseAnyOfMessageEnum;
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
  AttendanceEventsSync503ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync503ResponseAnyOfBuilder();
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

class AttendanceEventsSync503ResponseAnyOfCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_unavailable')
  static const AttendanceEventsSync503ResponseAnyOfCodeEnum attendanceUnavailable = _$attendanceEventsSync503ResponseAnyOfCodeEnum_attendanceUnavailable;

  static Serializer<AttendanceEventsSync503ResponseAnyOfCodeEnum> get serializer => _$attendanceEventsSync503ResponseAnyOfCodeEnumSerializer;

  const AttendanceEventsSync503ResponseAnyOfCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseAnyOfCodeEnum> get values => _$attendanceEventsSync503ResponseAnyOfCodeEnumValues;
  static AttendanceEventsSync503ResponseAnyOfCodeEnum valueOf(String name) => _$attendanceEventsSync503ResponseAnyOfCodeEnumValueOf(name);
}

class AttendanceEventsSync503ResponseAnyOfMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance events unavailable.')
  static const AttendanceEventsSync503ResponseAnyOfMessageEnum attendanceEventsUnavailablePeriod = _$attendanceEventsSync503ResponseAnyOfMessageEnum_attendanceEventsUnavailablePeriod;

  static Serializer<AttendanceEventsSync503ResponseAnyOfMessageEnum> get serializer => _$attendanceEventsSync503ResponseAnyOfMessageEnumSerializer;

  const AttendanceEventsSync503ResponseAnyOfMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseAnyOfMessageEnum> get values => _$attendanceEventsSync503ResponseAnyOfMessageEnumValues;
  static AttendanceEventsSync503ResponseAnyOfMessageEnum valueOf(String name) => _$attendanceEventsSync503ResponseAnyOfMessageEnumValueOf(name);
}

