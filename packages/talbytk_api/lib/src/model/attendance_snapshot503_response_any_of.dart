//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot503_response_any_of.g.dart';

/// AttendanceSnapshot503ResponseAnyOf
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceSnapshot503ResponseAnyOf implements Built<AttendanceSnapshot503ResponseAnyOf, AttendanceSnapshot503ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceSnapshot503ResponseAnyOfCodeEnum get code;
  // enum codeEnum {  attendance_unavailable,  };

  @BuiltValueField(wireName: r'message')
  AttendanceSnapshot503ResponseAnyOfMessageEnum get message;
  // enum messageEnum {  Attendance reads unavailable.,  };

  AttendanceSnapshot503ResponseAnyOf._();

  factory AttendanceSnapshot503ResponseAnyOf([void updates(AttendanceSnapshot503ResponseAnyOfBuilder b)]) = _$AttendanceSnapshot503ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshot503ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot503ResponseAnyOf> get serializer => _$AttendanceSnapshot503ResponseAnyOfSerializer();
}

class _$AttendanceSnapshot503ResponseAnyOfSerializer implements PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot503ResponseAnyOf, _$AttendanceSnapshot503ResponseAnyOf];

  @override
  final String wireName = r'AttendanceSnapshot503ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOfCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOfMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshot503ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOfCodeEnum),
          ) as AttendanceSnapshot503ResponseAnyOfCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOfMessageEnum),
          ) as AttendanceSnapshot503ResponseAnyOfMessageEnum;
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
  AttendanceSnapshot503ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshot503ResponseAnyOfBuilder();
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

class AttendanceSnapshot503ResponseAnyOfCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_unavailable')
  static const AttendanceSnapshot503ResponseAnyOfCodeEnum attendanceUnavailable = _$attendanceSnapshot503ResponseAnyOfCodeEnum_attendanceUnavailable;

  static Serializer<AttendanceSnapshot503ResponseAnyOfCodeEnum> get serializer => _$attendanceSnapshot503ResponseAnyOfCodeEnumSerializer;

  const AttendanceSnapshot503ResponseAnyOfCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseAnyOfCodeEnum> get values => _$attendanceSnapshot503ResponseAnyOfCodeEnumValues;
  static AttendanceSnapshot503ResponseAnyOfCodeEnum valueOf(String name) => _$attendanceSnapshot503ResponseAnyOfCodeEnumValueOf(name);
}

class AttendanceSnapshot503ResponseAnyOfMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance reads unavailable.')
  static const AttendanceSnapshot503ResponseAnyOfMessageEnum attendanceReadsUnavailablePeriod = _$attendanceSnapshot503ResponseAnyOfMessageEnum_attendanceReadsUnavailablePeriod;

  static Serializer<AttendanceSnapshot503ResponseAnyOfMessageEnum> get serializer => _$attendanceSnapshot503ResponseAnyOfMessageEnumSerializer;

  const AttendanceSnapshot503ResponseAnyOfMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseAnyOfMessageEnum> get values => _$attendanceSnapshot503ResponseAnyOfMessageEnumValues;
  static AttendanceSnapshot503ResponseAnyOfMessageEnum valueOf(String name) => _$attendanceSnapshot503ResponseAnyOfMessageEnumValueOf(name);
}

