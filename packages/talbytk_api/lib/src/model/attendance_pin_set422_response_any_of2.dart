//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_set422_response_any_of2.g.dart';

/// AttendancePinSet422ResponseAnyOf2
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendancePinSet422ResponseAnyOf2 implements Built<AttendancePinSet422ResponseAnyOf2, AttendancePinSet422ResponseAnyOf2Builder> {
  @BuiltValueField(wireName: r'message')
  AttendancePinSet422ResponseAnyOf2MessageEnum get message;
  // enum messageEnum {  Unexpected request data.,  };

  AttendancePinSet422ResponseAnyOf2._();

  factory AttendancePinSet422ResponseAnyOf2([void updates(AttendancePinSet422ResponseAnyOf2Builder b)]) = _$AttendancePinSet422ResponseAnyOf2;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinSet422ResponseAnyOf2Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinSet422ResponseAnyOf2> get serializer => _$AttendancePinSet422ResponseAnyOf2Serializer();
}

class _$AttendancePinSet422ResponseAnyOf2Serializer implements PrimitiveSerializer<AttendancePinSet422ResponseAnyOf2> {
  @override
  final Iterable<Type> types = const [AttendancePinSet422ResponseAnyOf2, _$AttendancePinSet422ResponseAnyOf2];

  @override
  final String wireName = r'AttendancePinSet422ResponseAnyOf2';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf2 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(AttendancePinSet422ResponseAnyOf2MessageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinSet422ResponseAnyOf2 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinSet422ResponseAnyOf2Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinSet422ResponseAnyOf2MessageEnum),
          ) as AttendancePinSet422ResponseAnyOf2MessageEnum;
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
  AttendancePinSet422ResponseAnyOf2 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinSet422ResponseAnyOf2Builder();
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

class AttendancePinSet422ResponseAnyOf2MessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Unexpected request data.')
  static const AttendancePinSet422ResponseAnyOf2MessageEnum unexpectedRequestDataPeriod = _$attendancePinSet422ResponseAnyOf2MessageEnum_unexpectedRequestDataPeriod;

  static Serializer<AttendancePinSet422ResponseAnyOf2MessageEnum> get serializer => _$attendancePinSet422ResponseAnyOf2MessageEnumSerializer;

  const AttendancePinSet422ResponseAnyOf2MessageEnum._(String name): super(name);

  static BuiltSet<AttendancePinSet422ResponseAnyOf2MessageEnum> get values => _$attendancePinSet422ResponseAnyOf2MessageEnumValues;
  static AttendancePinSet422ResponseAnyOf2MessageEnum valueOf(String name) => _$attendancePinSet422ResponseAnyOf2MessageEnumValueOf(name);
}

