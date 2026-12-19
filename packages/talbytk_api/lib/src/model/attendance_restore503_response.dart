//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_restore503_response_any_of.dart';
import 'package:talbytk_api/src/model/attendance_restore503_response_any_of1.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'attendance_restore503_response.g.dart';

/// AttendanceRestore503Response
///
/// Properties:
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class AttendanceRestore503Response implements Built<AttendanceRestore503Response, AttendanceRestore503ResponseBuilder> {
  /// Any Of [AttendanceRestore503ResponseAnyOf], [AttendanceRestore503ResponseAnyOf1]
  AnyOf get anyOf;

  AttendanceRestore503Response._();

  factory AttendanceRestore503Response([void updates(AttendanceRestore503ResponseBuilder b)]) = _$AttendanceRestore503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestore503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestore503Response> get serializer => _$AttendanceRestore503ResponseSerializer();
}

class _$AttendanceRestore503ResponseSerializer implements PrimitiveSerializer<AttendanceRestore503Response> {
  @override
  final Iterable<Type> types = const [AttendanceRestore503Response, _$AttendanceRestore503Response];

  @override
  final String wireName = r'AttendanceRestore503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestore503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestore503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  AttendanceRestore503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestore503ResponseBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(AttendanceRestore503ResponseAnyOf), FullType(AttendanceRestore503ResponseAnyOf1), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

class AttendanceRestore503ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'attendance_disabled')
  static const AttendanceRestore503ResponseCodeEnum attendanceDisabled = _$attendanceRestore503ResponseCodeEnum_attendanceDisabled;

  static Serializer<AttendanceRestore503ResponseCodeEnum> get serializer => _$attendanceRestore503ResponseCodeEnumSerializer;

  const AttendanceRestore503ResponseCodeEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseCodeEnum> get values => _$attendanceRestore503ResponseCodeEnumValues;
  static AttendanceRestore503ResponseCodeEnum valueOf(String name) => _$attendanceRestore503ResponseCodeEnumValueOf(name);
}

class AttendanceRestore503ResponseMessageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Attendance restore unavailable.')
  static const AttendanceRestore503ResponseMessageEnum attendanceRestoreUnavailablePeriod = _$attendanceRestore503ResponseMessageEnum_attendanceRestoreUnavailablePeriod;

  static Serializer<AttendanceRestore503ResponseMessageEnum> get serializer => _$attendanceRestore503ResponseMessageEnumSerializer;

  const AttendanceRestore503ResponseMessageEnum._(String name): super(name);

  static BuiltSet<AttendanceRestore503ResponseMessageEnum> get values => _$attendanceRestore503ResponseMessageEnumValues;
  static AttendanceRestore503ResponseMessageEnum valueOf(String name) => _$attendanceRestore503ResponseMessageEnumValueOf(name);
}

