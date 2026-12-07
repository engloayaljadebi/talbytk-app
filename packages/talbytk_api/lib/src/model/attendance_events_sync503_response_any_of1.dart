//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_events_sync503_response_any_of1.g.dart';

/// AttendanceEventsSync503ResponseAnyOf1
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceEventsSync503ResponseAnyOf1 implements Built<AttendanceEventsSync503ResponseAnyOf1, AttendanceEventsSync503ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'code')
  AttendanceEventsSync503ResponseAnyOf1CodeEnum get code;
  // enum codeEnum {  attendance_disabled,  };

  @BuiltValueField(wireName: r'message')
  AttendanceEventsSync503ResponseAnyOf1MessageEnum get message;
  // enum messageEnum {  Attendance events unavailable.,  };

  AttendanceEventsSync503ResponseAnyOf1._();

  factory AttendanceEventsSync503ResponseAnyOf1([void updates(AttendanceEventsSync503ResponseAnyOf1Builder b)]) = _$AttendanceEventsSync503ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventsSync503ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventsSync503ResponseAnyOf1> get serializer => _$AttendanceEventsSync503ResponseAnyOf1Serializer();
}

class _$AttendanceEventsSync503ResponseAnyOf1Serializer implements PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [AttendanceEventsSync503ResponseAnyOf1, _$AttendanceEventsSync503ResponseAnyOf1];

  @override
  final String wireName = r'AttendanceEventsSync503ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventsSync503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOf1CodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOf1MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventsSync503ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventsSync503ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOf1CodeEnum),
          ) as AttendanceEventsSync503ResponseAnyOf1CodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventsSync503ResponseAnyOf1MessageEnum),
          ) as AttendanceEventsSync503ResponseAnyOf1MessageEnum;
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
  AttendanceEventsSync503ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventsSync503ResponseAnyOf1Builder();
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

class AttendanceEventsSync503ResponseAnyOf1CodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceEventsSync503ResponseAnyOf1CodeEnum attendanceDisabled = _$attendanceEventsSync503ResponseAnyOf1CodeEnum_attendanceDisabled;

  static Serializer<AttendanceEventsSync503ResponseAnyOf1CodeEnum> get serializer => _$attendanceEventsSync503ResponseAnyOf1CodeEnumSerializer;

  const AttendanceEventsSync503ResponseAnyOf1CodeEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseAnyOf1CodeEnum> get values => _$attendanceEventsSync503ResponseAnyOf1CodeEnumValues;
  static AttendanceEventsSync503ResponseAnyOf1CodeEnum valueOf(String name) => _$attendanceEventsSync503ResponseAnyOf1CodeEnumValueOf(name);
}

class AttendanceEventsSync503ResponseAnyOf1MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance events unavailable.')
  static const AttendanceEventsSync503ResponseAnyOf1MessageEnum attendanceEventsUnavailablePeriod = _$attendanceEventsSync503ResponseAnyOf1MessageEnum_attendanceEventsUnavailablePeriod;

  static Serializer<AttendanceEventsSync503ResponseAnyOf1MessageEnum> get serializer => _$attendanceEventsSync503ResponseAnyOf1MessageEnumSerializer;

  const AttendanceEventsSync503ResponseAnyOf1MessageEnum._(String name): super(name);

  static BuiltSet<AttendanceEventsSync503ResponseAnyOf1MessageEnum> get values => _$attendanceEventsSync503ResponseAnyOf1MessageEnumValues;
  static AttendanceEventsSync503ResponseAnyOf1MessageEnum valueOf(String name) => _$attendanceEventsSync503ResponseAnyOf1MessageEnumValueOf(name);
}

