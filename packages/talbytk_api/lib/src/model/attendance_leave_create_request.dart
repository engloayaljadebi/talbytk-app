//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_leave_create_request.g.dart';

/// AttendanceLeaveCreateRequest
///
/// Properties:
/// * [type] 
/// * [startsOn] 
/// * [endsOn] 
/// * [reason] 
@BuiltValue()
abstract class AttendanceLeaveCreateRequest implements Built<AttendanceLeaveCreateRequest, AttendanceLeaveCreateRequestBuilder> {
  @BuiltValueField(wireName: r'type')
  AttendanceLeaveCreateRequestTypeEnum get type;
  // enum typeEnum {  annual,  sick,  unpaid,  other,  };

  @BuiltValueField(wireName: r'starts_on')
  String get startsOn;

  @BuiltValueField(wireName: r'ends_on')
  String get endsOn;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  AttendanceLeaveCreateRequest._();

  factory AttendanceLeaveCreateRequest([void updates(AttendanceLeaveCreateRequestBuilder b)]) = _$AttendanceLeaveCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceLeaveCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceLeaveCreateRequest> get serializer => _$AttendanceLeaveCreateRequestSerializer();
}

class _$AttendanceLeaveCreateRequestSerializer implements PrimitiveSerializer<AttendanceLeaveCreateRequest> {
  @override
  final Iterable<Type> types = const [AttendanceLeaveCreateRequest, _$AttendanceLeaveCreateRequest];

  @override
  final String wireName = r'AttendanceLeaveCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceLeaveCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(AttendanceLeaveCreateRequestTypeEnum),
    );
    yield r'starts_on';
    yield serializers.serialize(
      object.startsOn,
      specifiedType: const FullType(String),
    );
    yield r'ends_on';
    yield serializers.serialize(
      object.endsOn,
      specifiedType: const FullType(String),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceLeaveCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceLeaveCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceLeaveCreateRequestTypeEnum),
          ) as AttendanceLeaveCreateRequestTypeEnum;
          result.type = valueDes;
          break;
        case r'starts_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.startsOn = valueDes;
          break;
        case r'ends_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.endsOn = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceLeaveCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceLeaveCreateRequestBuilder();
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

class AttendanceLeaveCreateRequestTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'annual')
  static const AttendanceLeaveCreateRequestTypeEnum annual = _$attendanceLeaveCreateRequestTypeEnum_annual;
  @BuiltValueEnumConst(wireName: r'sick')
  static const AttendanceLeaveCreateRequestTypeEnum sick = _$attendanceLeaveCreateRequestTypeEnum_sick;
  @BuiltValueEnumConst(wireName: r'unpaid')
  static const AttendanceLeaveCreateRequestTypeEnum unpaid = _$attendanceLeaveCreateRequestTypeEnum_unpaid;
  @BuiltValueEnumConst(wireName: r'other')
  static const AttendanceLeaveCreateRequestTypeEnum other = _$attendanceLeaveCreateRequestTypeEnum_other;

  static Serializer<AttendanceLeaveCreateRequestTypeEnum> get serializer => _$attendanceLeaveCreateRequestTypeEnumSerializer;

  const AttendanceLeaveCreateRequestTypeEnum._(String name): super(name);

  static BuiltSet<AttendanceLeaveCreateRequestTypeEnum> get values => _$attendanceLeaveCreateRequestTypeEnumValues;
  static AttendanceLeaveCreateRequestTypeEnum valueOf(String name) => _$attendanceLeaveCreateRequestTypeEnumValueOf(name);
}

