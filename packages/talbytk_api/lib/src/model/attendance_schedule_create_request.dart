//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_schedule_create_request.g.dart';

/// AttendanceScheduleCreateRequest
///
/// Properties:
/// * [dayOfWeek] 
/// * [isRestDay] 
/// * [startsAt] 
/// * [endsAt] 
/// * [endDayOffset] 
/// * [effectiveFrom] 
/// * [effectiveTo] 
@BuiltValue()
abstract class AttendanceScheduleCreateRequest implements Built<AttendanceScheduleCreateRequest, AttendanceScheduleCreateRequestBuilder> {
  @BuiltValueField(wireName: r'day_of_week')
  int get dayOfWeek;

  @BuiltValueField(wireName: r'is_rest_day')
  bool get isRestDay;

  @BuiltValueField(wireName: r'starts_at')
  String? get startsAt;

  @BuiltValueField(wireName: r'ends_at')
  String? get endsAt;

  @BuiltValueField(wireName: r'end_day_offset')
  AttendanceScheduleCreateRequestEndDayOffsetEnum get endDayOffset;
  // enum endDayOffsetEnum {  0,  1,  };

  @BuiltValueField(wireName: r'effective_from')
  String get effectiveFrom;

  @BuiltValueField(wireName: r'effective_to')
  String? get effectiveTo;

  AttendanceScheduleCreateRequest._();

  factory AttendanceScheduleCreateRequest([void updates(AttendanceScheduleCreateRequestBuilder b)]) = _$AttendanceScheduleCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceScheduleCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceScheduleCreateRequest> get serializer => _$AttendanceScheduleCreateRequestSerializer();
}

class _$AttendanceScheduleCreateRequestSerializer implements PrimitiveSerializer<AttendanceScheduleCreateRequest> {
  @override
  final Iterable<Type> types = const [AttendanceScheduleCreateRequest, _$AttendanceScheduleCreateRequest];

  @override
  final String wireName = r'AttendanceScheduleCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceScheduleCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'day_of_week';
    yield serializers.serialize(
      object.dayOfWeek,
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
      specifiedType: const FullType(AttendanceScheduleCreateRequestEndDayOffsetEnum),
    );
    yield r'effective_from';
    yield serializers.serialize(
      object.effectiveFrom,
      specifiedType: const FullType(String),
    );
    if (object.effectiveTo != null) {
      yield r'effective_to';
      yield serializers.serialize(
        object.effectiveTo,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceScheduleCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceScheduleCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'day_of_week':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.dayOfWeek = valueDes;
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
            specifiedType: const FullType(AttendanceScheduleCreateRequestEndDayOffsetEnum),
          ) as AttendanceScheduleCreateRequestEndDayOffsetEnum;
          result.endDayOffset = valueDes;
          break;
        case r'effective_from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.effectiveFrom = valueDes;
          break;
        case r'effective_to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.effectiveTo = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceScheduleCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceScheduleCreateRequestBuilder();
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

class AttendanceScheduleCreateRequestEndDayOffsetEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 0)
  static const AttendanceScheduleCreateRequestEndDayOffsetEnum number0 = _$attendanceScheduleCreateRequestEndDayOffsetEnum_number0;
  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceScheduleCreateRequestEndDayOffsetEnum number1 = _$attendanceScheduleCreateRequestEndDayOffsetEnum_number1;

  static Serializer<AttendanceScheduleCreateRequestEndDayOffsetEnum> get serializer => _$attendanceScheduleCreateRequestEndDayOffsetEnumSerializer;

  const AttendanceScheduleCreateRequestEndDayOffsetEnum._(String name): super(name);

  static BuiltSet<AttendanceScheduleCreateRequestEndDayOffsetEnum> get values => _$attendanceScheduleCreateRequestEndDayOffsetEnumValues;
  static AttendanceScheduleCreateRequestEndDayOffsetEnum valueOf(String name) => _$attendanceScheduleCreateRequestEndDayOffsetEnumValueOf(name);
}

