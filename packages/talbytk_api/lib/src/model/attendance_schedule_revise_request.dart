//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_schedule_revise_request.g.dart';

/// AttendanceScheduleReviseRequest
///
/// Properties:
/// * [expectedVersion] 
/// * [isRestDay] 
/// * [startsAt] 
/// * [endsAt] 
/// * [endDayOffset] 
/// * [effectiveFrom] 
@BuiltValue()
abstract class AttendanceScheduleReviseRequest implements Built<AttendanceScheduleReviseRequest, AttendanceScheduleReviseRequestBuilder> {
  @BuiltValueField(wireName: r'expected_version')
  int get expectedVersion;

  @BuiltValueField(wireName: r'is_rest_day')
  bool get isRestDay;

  @BuiltValueField(wireName: r'starts_at')
  String? get startsAt;

  @BuiltValueField(wireName: r'ends_at')
  String? get endsAt;

  @BuiltValueField(wireName: r'end_day_offset')
  AttendanceScheduleReviseRequestEndDayOffsetEnum get endDayOffset;
  // enum endDayOffsetEnum {  0,  1,  };

  @BuiltValueField(wireName: r'effective_from')
  String get effectiveFrom;

  AttendanceScheduleReviseRequest._();

  factory AttendanceScheduleReviseRequest([void updates(AttendanceScheduleReviseRequestBuilder b)]) = _$AttendanceScheduleReviseRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceScheduleReviseRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceScheduleReviseRequest> get serializer => _$AttendanceScheduleReviseRequestSerializer();
}

class _$AttendanceScheduleReviseRequestSerializer implements PrimitiveSerializer<AttendanceScheduleReviseRequest> {
  @override
  final Iterable<Type> types = const [AttendanceScheduleReviseRequest, _$AttendanceScheduleReviseRequest];

  @override
  final String wireName = r'AttendanceScheduleReviseRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceScheduleReviseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expected_version';
    yield serializers.serialize(
      object.expectedVersion,
      specifiedType: const FullType(int),
    );
    yield r'is_rest_day';
    yield serializers.serialize(
      object.isRestDay,
      specifiedType: const FullType(bool),
    );
    yield r'starts_at';
    yield object.startsAt == null ? null : serializers.serialize(
      object.startsAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'ends_at';
    yield object.endsAt == null ? null : serializers.serialize(
      object.endsAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'end_day_offset';
    yield serializers.serialize(
      object.endDayOffset,
      specifiedType: const FullType(AttendanceScheduleReviseRequestEndDayOffsetEnum),
    );
    yield r'effective_from';
    yield serializers.serialize(
      object.effectiveFrom,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceScheduleReviseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceScheduleReviseRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expected_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expectedVersion = valueDes;
          break;
        case r'is_rest_day':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isRestDay = valueDes;
          break;
        case r'starts_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.startsAt = valueDes;
          break;
        case r'ends_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.endsAt = valueDes;
          break;
        case r'end_day_offset':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceScheduleReviseRequestEndDayOffsetEnum),
          ) as AttendanceScheduleReviseRequestEndDayOffsetEnum;
          result.endDayOffset = valueDes;
          break;
        case r'effective_from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.effectiveFrom = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceScheduleReviseRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceScheduleReviseRequestBuilder();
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

class AttendanceScheduleReviseRequestEndDayOffsetEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 0)
  static const AttendanceScheduleReviseRequestEndDayOffsetEnum number0 = _$attendanceScheduleReviseRequestEndDayOffsetEnum_number0;
  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceScheduleReviseRequestEndDayOffsetEnum number1 = _$attendanceScheduleReviseRequestEndDayOffsetEnum_number1;

  static Serializer<AttendanceScheduleReviseRequestEndDayOffsetEnum> get serializer => _$attendanceScheduleReviseRequestEndDayOffsetEnumSerializer;

  const AttendanceScheduleReviseRequestEndDayOffsetEnum._(String name): super(name);

  static BuiltSet<AttendanceScheduleReviseRequestEndDayOffsetEnum> get values => _$attendanceScheduleReviseRequestEndDayOffsetEnumValues;
  static AttendanceScheduleReviseRequestEndDayOffsetEnum valueOf(String name) => _$attendanceScheduleReviseRequestEndDayOffsetEnumValueOf(name);
}

