//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot_schedule.g.dart';

/// AttendanceSnapshotSchedule
///
/// Properties:
/// * [id] 
/// * [businessMembershipId] 
/// * [businessLocationId] 
/// * [dayOfWeek] 
/// * [isRestDay] 
/// * [startsAt] 
/// * [endsAt] 
/// * [endDayOffset] 
/// * [effectiveFrom] 
/// * [effectiveTo] 
/// * [version] 
/// * [createdAt] 
/// * [updatedAt] 
@BuiltValue()
abstract class AttendanceSnapshotSchedule implements Built<AttendanceSnapshotSchedule, AttendanceSnapshotScheduleBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'business_location_id')
  String get businessLocationId;

  @BuiltValueField(wireName: r'day_of_week')
  int get dayOfWeek;

  @BuiltValueField(wireName: r'is_rest_day')
  bool get isRestDay;

  @BuiltValueField(wireName: r'starts_at')
  String? get startsAt;

  @BuiltValueField(wireName: r'ends_at')
  String? get endsAt;

  @BuiltValueField(wireName: r'end_day_offset')
  AttendanceSnapshotScheduleEndDayOffsetEnum get endDayOffset;
  // enum endDayOffsetEnum {  0,  1,  };

  @BuiltValueField(wireName: r'effective_from')
  String get effectiveFrom;

  @BuiltValueField(wireName: r'effective_to')
  String? get effectiveTo;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'created_at')
  String? get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  String? get updatedAt;

  AttendanceSnapshotSchedule._();

  factory AttendanceSnapshotSchedule([void updates(AttendanceSnapshotScheduleBuilder b)]) = _$AttendanceSnapshotSchedule;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshotScheduleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshotSchedule> get serializer => _$AttendanceSnapshotScheduleSerializer();
}

class _$AttendanceSnapshotScheduleSerializer implements PrimitiveSerializer<AttendanceSnapshotSchedule> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshotSchedule, _$AttendanceSnapshotSchedule];

  @override
  final String wireName = r'AttendanceSnapshotSchedule';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshotSchedule object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'business_membership_id';
    yield serializers.serialize(
      object.businessMembershipId,
      specifiedType: const FullType(String),
    );
    yield r'business_location_id';
    yield serializers.serialize(
      object.businessLocationId,
      specifiedType: const FullType(String),
    );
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
      specifiedType: const FullType(AttendanceSnapshotScheduleEndDayOffsetEnum),
    );
    yield r'effective_from';
    yield serializers.serialize(
      object.effectiveFrom,
      specifiedType: const FullType(String),
    );
    yield r'effective_to';
    yield object.effectiveTo == null ? null : serializers.serialize(
      object.effectiveTo,
      specifiedType: const FullType.nullable(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'updated_at';
    yield object.updatedAt == null ? null : serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshotSchedule object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshotScheduleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'business_membership_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessMembershipId = valueDes;
          break;
        case r'business_location_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessLocationId = valueDes;
          break;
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
            specifiedType: const FullType(AttendanceSnapshotScheduleEndDayOffsetEnum),
          ) as AttendanceSnapshotScheduleEndDayOffsetEnum;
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
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceSnapshotSchedule deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshotScheduleBuilder();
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

class AttendanceSnapshotScheduleEndDayOffsetEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 0)
  static const AttendanceSnapshotScheduleEndDayOffsetEnum number0 = _$attendanceSnapshotScheduleEndDayOffsetEnum_number0;
  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceSnapshotScheduleEndDayOffsetEnum number1 = _$attendanceSnapshotScheduleEndDayOffsetEnum_number1;

  static Serializer<AttendanceSnapshotScheduleEndDayOffsetEnum> get serializer => _$attendanceSnapshotScheduleEndDayOffsetEnumSerializer;

  const AttendanceSnapshotScheduleEndDayOffsetEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshotScheduleEndDayOffsetEnum> get values => _$attendanceSnapshotScheduleEndDayOffsetEnumValues;
  static AttendanceSnapshotScheduleEndDayOffsetEnum valueOf(String name) => _$attendanceSnapshotScheduleEndDayOffsetEnumValueOf(name);
}

