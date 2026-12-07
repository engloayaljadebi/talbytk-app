//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/attendance_pin_set422_response_any_of1.dart';
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_pin_set422_response_any_of2.dart';
import 'package:talbytk_api/src/model/attendance_pin_set422_response_any_of.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'attendance_pin_set422_response.g.dart';

/// AttendancePinSet422Response
///
/// Properties:
/// * [message] 
@BuiltValue()
abstract class AttendancePinSet422Response implements Built<AttendancePinSet422Response, AttendancePinSet422ResponseBuilder> {
  /// Any Of [AttendancePinSet422ResponseAnyOf], [AttendancePinSet422ResponseAnyOf1], [AttendancePinSet422ResponseAnyOf2]
  AnyOf get anyOf;

  AttendancePinSet422Response._();

  factory AttendancePinSet422Response([void updates(AttendancePinSet422ResponseBuilder b)]) = _$AttendancePinSet422Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinSet422ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinSet422Response> get serializer => _$AttendancePinSet422ResponseSerializer();
}

class _$AttendancePinSet422ResponseSerializer implements PrimitiveSerializer<AttendancePinSet422Response> {
  @override
  final Iterable<Type> types = const [AttendancePinSet422Response, _$AttendancePinSet422Response];

  @override
  final String wireName = r'AttendancePinSet422Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinSet422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinSet422Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  AttendancePinSet422Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinSet422ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(AttendancePinSet422ResponseAnyOf), FullType(AttendancePinSet422ResponseAnyOf1), FullType(AttendancePinSet422ResponseAnyOf2), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

class AttendancePinSet422ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Unexpected request data.')
  static const AttendancePinSet422ResponseMessageEnum unexpectedRequestDataPeriod = _$attendancePinSet422ResponseMessageEnum_unexpectedRequestDataPeriod;

  static Serializer<AttendancePinSet422ResponseMessageEnum> get serializer => _$attendancePinSet422ResponseMessageEnumSerializer;

  const AttendancePinSet422ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendancePinSet422ResponseMessageEnum> get values => _$attendancePinSet422ResponseMessageEnumValues;
  static AttendancePinSet422ResponseMessageEnum valueOf(String name) => _$attendancePinSet422ResponseMessageEnumValueOf(name);
}

