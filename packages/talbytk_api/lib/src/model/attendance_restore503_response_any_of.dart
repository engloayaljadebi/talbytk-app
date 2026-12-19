//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_restore503_response_any_of.g.dart';

/// AttendanceRestore503ResponseAnyOf
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceRestore503ResponseAnyOf implements Built<AttendanceRestore503ResponseAnyOf, AttendanceRestore503ResponseAnyOfBuilder> {
  @BuiltValueField(wireName: r'code')
  AttendanceRestore503ResponseAnyOfCodeEnum get code;
  // enum codeEnum {  attendance_unavailable,  };

  @BuiltValueField(wireName: r'message')
  AttendanceRestore503ResponseAnyOfMessageEnum get message;
  // enum messageEnum {  Attendance restore unavailable.,  };

  AttendanceRestore503ResponseAnyOf._();

  factory AttendanceRestore503ResponseAnyOf([void updates(AttendanceRestore503ResponseAnyOfBuilder b)]) = _$AttendanceRestore503ResponseAnyOf;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestore503ResponseAnyOfBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestore503ResponseAnyOf> get serializer => _$AttendanceRestore503ResponseAnyOfSerializer();
}

class _$AttendanceRestore503ResponseAnyOfSerializer implements PrimitiveSerializer<AttendanceRestore503ResponseAnyOf> {
  @override
  final Iterable<Type> types = const [AttendanceRestore503ResponseAnyOf, _$AttendanceRestore503ResponseAnyOf];

  @override
  final String wireName = r'AttendanceRestore503ResponseAnyOf';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestore503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceRestore503ResponseAnyOfCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceRestore503ResponseAnyOfMessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestore503ResponseAnyOf object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceRestore503ResponseAnyOfBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore503ResponseAnyOfCodeEnum),
          ) as AttendanceRestore503ResponseAnyOfCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore503ResponseAnyOfMessageEnum),
          ) as AttendanceRestore503ResponseAnyOfMessageEnum;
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
  AttendanceRestore503ResponseAnyOf deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestore503ResponseAnyOfBuilder();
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

class AttendanceRestore503ResponseAnyOfCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_unavailable')
  static const AttendanceRestore503ResponseAnyOfCodeEnum attendanceUnavailable = _$attendanceRestore503ResponseAnyOfCodeEnum_attendanceUnavailable;

  static Serializer<AttendanceRestore503ResponseAnyOfCodeEnum> get serializer => _$attendanceRestore503ResponseAnyOfCodeEnumSerializer;

  const AttendanceRestore503ResponseAnyOfCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseAnyOfCodeEnum> get values => _$attendanceRestore503ResponseAnyOfCodeEnumValues;
  static AttendanceRestore503ResponseAnyOfCodeEnum valueOf(String name) => _$attendanceRestore503ResponseAnyOfCodeEnumValueOf(name);
}

class AttendanceRestore503ResponseAnyOfMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance restore unavailable.')
  static const AttendanceRestore503ResponseAnyOfMessageEnum attendanceRestoreUnavailablePeriod = _$attendanceRestore503ResponseAnyOfMessageEnum_attendanceRestoreUnavailablePeriod;

  static Serializer<AttendanceRestore503ResponseAnyOfMessageEnum> get serializer => _$attendanceRestore503ResponseAnyOfMessageEnumSerializer;

  const AttendanceRestore503ResponseAnyOfMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseAnyOfMessageEnum> get values => _$attendanceRestore503ResponseAnyOfMessageEnumValues;
  static AttendanceRestore503ResponseAnyOfMessageEnum valueOf(String name) => _$attendanceRestore503ResponseAnyOfMessageEnumValueOf(name);
}

