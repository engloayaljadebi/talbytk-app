//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot503_response_any_of1.g.dart';

/// AttendanceSnapshot503ResponseAnyOf1
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceSnapshot503ResponseAnyOf1 implements Built<AttendanceSnapshot503ResponseAnyOf1, AttendanceSnapshot503ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'code')
  AttendanceSnapshot503ResponseAnyOf1CodeEnum get code;
  // enum codeEnum {  attendance_disabled,  };

  @BuiltValueField(wireName: r'message')
  AttendanceSnapshot503ResponseAnyOf1MessageEnum get message;
  // enum messageEnum {  Attendance reads unavailable.,  };

  AttendanceSnapshot503ResponseAnyOf1._();

  factory AttendanceSnapshot503ResponseAnyOf1([void updates(AttendanceSnapshot503ResponseAnyOf1Builder b)]) = _$AttendanceSnapshot503ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshot503ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot503ResponseAnyOf1> get serializer => _$AttendanceSnapshot503ResponseAnyOf1Serializer();
}

class _$AttendanceSnapshot503ResponseAnyOf1Serializer implements PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot503ResponseAnyOf1, _$AttendanceSnapshot503ResponseAnyOf1];

  @override
  final String wireName = r'AttendanceSnapshot503ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOf1CodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOf1MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshot503ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOf1CodeEnum),
          ) as AttendanceSnapshot503ResponseAnyOf1CodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshot503ResponseAnyOf1MessageEnum),
          ) as AttendanceSnapshot503ResponseAnyOf1MessageEnum;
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
  AttendanceSnapshot503ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshot503ResponseAnyOf1Builder();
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

class AttendanceSnapshot503ResponseAnyOf1CodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceSnapshot503ResponseAnyOf1CodeEnum attendanceDisabled = _$attendanceSnapshot503ResponseAnyOf1CodeEnum_attendanceDisabled;

  static Serializer<AttendanceSnapshot503ResponseAnyOf1CodeEnum> get serializer => _$attendanceSnapshot503ResponseAnyOf1CodeEnumSerializer;

  const AttendanceSnapshot503ResponseAnyOf1CodeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseAnyOf1CodeEnum> get values => _$attendanceSnapshot503ResponseAnyOf1CodeEnumValues;
  static AttendanceSnapshot503ResponseAnyOf1CodeEnum valueOf(String name) => _$attendanceSnapshot503ResponseAnyOf1CodeEnumValueOf(name);
}

class AttendanceSnapshot503ResponseAnyOf1MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance reads unavailable.')
  static const AttendanceSnapshot503ResponseAnyOf1MessageEnum attendanceReadsUnavailablePeriod = _$attendanceSnapshot503ResponseAnyOf1MessageEnum_attendanceReadsUnavailablePeriod;

  static Serializer<AttendanceSnapshot503ResponseAnyOf1MessageEnum> get serializer => _$attendanceSnapshot503ResponseAnyOf1MessageEnumSerializer;

  const AttendanceSnapshot503ResponseAnyOf1MessageEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseAnyOf1MessageEnum> get values => _$attendanceSnapshot503ResponseAnyOf1MessageEnumValues;
  static AttendanceSnapshot503ResponseAnyOf1MessageEnum valueOf(String name) => _$attendanceSnapshot503ResponseAnyOf1MessageEnumValueOf(name);
}

