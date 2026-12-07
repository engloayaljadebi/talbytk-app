//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/attendance_snapshot503_response_any_of.dart';
import 'package:talbytk_api/src/model/attendance_snapshot503_response_any_of1.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'attendance_snapshot503_response.g.dart';

/// AttendanceSnapshot503Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceSnapshot503Response implements Built<AttendanceSnapshot503Response, AttendanceSnapshot503ResponseBuilder> {
  /// Any Of [AttendanceSnapshot503ResponseAnyOf], [AttendanceSnapshot503ResponseAnyOf1]
  AnyOf get anyOf;

  AttendanceSnapshot503Response._();

  factory AttendanceSnapshot503Response([void updates(AttendanceSnapshot503ResponseBuilder b)]) = _$AttendanceSnapshot503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshot503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot503Response> get serializer => _$AttendanceSnapshot503ResponseSerializer();
}

class _$AttendanceSnapshot503ResponseSerializer implements PrimitiveSerializer<AttendanceSnapshot503Response> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot503Response, _$AttendanceSnapshot503Response];

  @override
  final String wireName = r'AttendanceSnapshot503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  AttendanceSnapshot503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshot503ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(AttendanceSnapshot503ResponseAnyOf), FullType(AttendanceSnapshot503ResponseAnyOf1), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

class AttendanceSnapshot503ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceSnapshot503ResponseCodeEnum attendanceDisabled = _$attendanceSnapshot503ResponseCodeEnum_attendanceDisabled;

  static Serializer<AttendanceSnapshot503ResponseCodeEnum> get serializer => _$attendanceSnapshot503ResponseCodeEnumSerializer;

  const AttendanceSnapshot503ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseCodeEnum> get values => _$attendanceSnapshot503ResponseCodeEnumValues;
  static AttendanceSnapshot503ResponseCodeEnum valueOf(String name) => _$attendanceSnapshot503ResponseCodeEnumValueOf(name);
}

class AttendanceSnapshot503ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance reads unavailable.')
  static const AttendanceSnapshot503ResponseMessageEnum attendanceReadsUnavailablePeriod = _$attendanceSnapshot503ResponseMessageEnum_attendanceReadsUnavailablePeriod;

  static Serializer<AttendanceSnapshot503ResponseMessageEnum> get serializer => _$attendanceSnapshot503ResponseMessageEnumSerializer;

  const AttendanceSnapshot503ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshot503ResponseMessageEnum> get values => _$attendanceSnapshot503ResponseMessageEnumValues;
  static AttendanceSnapshot503ResponseMessageEnum valueOf(String name) => _$attendanceSnapshot503ResponseMessageEnumValueOf(name);
}

