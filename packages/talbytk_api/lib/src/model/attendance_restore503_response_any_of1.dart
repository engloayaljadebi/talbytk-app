//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_restore503_response_any_of1.g.dart';

/// AttendanceRestore503ResponseAnyOf1
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceRestore503ResponseAnyOf1 implements Built<AttendanceRestore503ResponseAnyOf1, AttendanceRestore503ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'code')
  AttendanceRestore503ResponseAnyOf1CodeEnum get code;
  // enum codeEnum {  attendance_disabled,  };

  @BuiltValueField(wireName: r'message')
  AttendanceRestore503ResponseAnyOf1MessageEnum get message;
  // enum messageEnum {  Attendance restore unavailable.,  };

  AttendanceRestore503ResponseAnyOf1._();

  factory AttendanceRestore503ResponseAnyOf1([void updates(AttendanceRestore503ResponseAnyOf1Builder b)]) = _$AttendanceRestore503ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestore503ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestore503ResponseAnyOf1> get serializer => _$AttendanceRestore503ResponseAnyOf1Serializer();
}

class _$AttendanceRestore503ResponseAnyOf1Serializer implements PrimitiveSerializer<AttendanceRestore503ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [AttendanceRestore503ResponseAnyOf1, _$AttendanceRestore503ResponseAnyOf1];

  @override
  final String wireName = r'AttendanceRestore503ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestore503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceRestore503ResponseAnyOf1CodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceRestore503ResponseAnyOf1MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestore503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceRestore503ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore503ResponseAnyOf1CodeEnum),
          ) as AttendanceRestore503ResponseAnyOf1CodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestore503ResponseAnyOf1MessageEnum),
          ) as AttendanceRestore503ResponseAnyOf1MessageEnum;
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
  AttendanceRestore503ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestore503ResponseAnyOf1Builder();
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

class AttendanceRestore503ResponseAnyOf1CodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceRestore503ResponseAnyOf1CodeEnum attendanceDisabled = _$attendanceRestore503ResponseAnyOf1CodeEnum_attendanceDisabled;

  static Serializer<AttendanceRestore503ResponseAnyOf1CodeEnum> get serializer => _$attendanceRestore503ResponseAnyOf1CodeEnumSerializer;

  const AttendanceRestore503ResponseAnyOf1CodeEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseAnyOf1CodeEnum> get values => _$attendanceRestore503ResponseAnyOf1CodeEnumValues;
  static AttendanceRestore503ResponseAnyOf1CodeEnum valueOf(String name) => _$attendanceRestore503ResponseAnyOf1CodeEnumValueOf(name);
}

class AttendanceRestore503ResponseAnyOf1MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance restore unavailable.')
  static const AttendanceRestore503ResponseAnyOf1MessageEnum attendanceRestoreUnavailablePeriod = _$attendanceRestore503ResponseAnyOf1MessageEnum_attendanceRestoreUnavailablePeriod;

  static Serializer<AttendanceRestore503ResponseAnyOf1MessageEnum> get serializer => _$attendanceRestore503ResponseAnyOf1MessageEnumSerializer;

  const AttendanceRestore503ResponseAnyOf1MessageEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseAnyOf1MessageEnum> get values => _$attendanceRestore503ResponseAnyOf1MessageEnumValues;
  static AttendanceRestore503ResponseAnyOf1MessageEnum valueOf(String name) => _$attendanceRestore503ResponseAnyOf1MessageEnumValueOf(name);
}

