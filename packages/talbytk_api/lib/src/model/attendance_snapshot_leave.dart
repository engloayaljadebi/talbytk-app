//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot_leave.g.dart';

/// AttendanceSnapshotLeave
///
/// Properties:
/// * [id] 
/// * [businessMembershipId] 
/// * [type] 
/// * [startsOn] 
/// * [endsOn] 
/// * [reason] 
/// * [recordedByUserId] 
/// * [version] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [deletedAt] 
@BuiltValue()
abstract class AttendanceSnapshotLeave implements Built<AttendanceSnapshotLeave, AttendanceSnapshotLeaveBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'type')
  AttendanceSnapshotLeaveTypeEnum get type;
  // enum typeEnum {  annual,  sick,  unpaid,  other,  };

  @BuiltValueField(wireName: r'starts_on')
  String get startsOn;

  @BuiltValueField(wireName: r'ends_on')
  String get endsOn;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  @BuiltValueField(wireName: r'recorded_by_user_id')
  String? get recordedByUserId;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'created_at')
  String? get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  String? get updatedAt;

  @BuiltValueField(wireName: r'deleted_at')
  String? get deletedAt;

  AttendanceSnapshotLeave._();

  factory AttendanceSnapshotLeave([void updates(AttendanceSnapshotLeaveBuilder b)]) = _$AttendanceSnapshotLeave;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshotLeaveBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshotLeave> get serializer => _$AttendanceSnapshotLeaveSerializer();
}

class _$AttendanceSnapshotLeaveSerializer implements PrimitiveSerializer<AttendanceSnapshotLeave> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshotLeave, _$AttendanceSnapshotLeave];

  @override
  final String wireName = r'AttendanceSnapshotLeave';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshotLeave object, {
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
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(AttendanceSnapshotLeaveTypeEnum),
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
    yield r'reason';
    yield object.reason == null ? null : serializers.serialize(
      object.reason,
      specifiedType: const FullType.nullable(String),
    );
    yield r'recorded_by_user_id';
    yield object.recordedByUserId == null ? null : serializers.serialize(
      object.recordedByUserId,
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
    yield r'deleted_at';
    yield object.deletedAt == null ? null : serializers.serialize(
      object.deletedAt,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshotLeave object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshotLeaveBuilder result,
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
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshotLeaveTypeEnum),
          ) as AttendanceSnapshotLeaveTypeEnum;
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
        case r'recorded_by_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recordedByUserId = valueDes;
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
        case r'deleted_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.deletedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceSnapshotLeave deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshotLeaveBuilder();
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

class AttendanceSnapshotLeaveTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'annual')
  static const AttendanceSnapshotLeaveTypeEnum annual = _$attendanceSnapshotLeaveTypeEnum_annual;
  @BuiltValueEnumConst(wireName: r'sick')
  static const AttendanceSnapshotLeaveTypeEnum sick = _$attendanceSnapshotLeaveTypeEnum_sick;
  @BuiltValueEnumConst(wireName: r'unpaid')
  static const AttendanceSnapshotLeaveTypeEnum unpaid = _$attendanceSnapshotLeaveTypeEnum_unpaid;
  @BuiltValueEnumConst(wireName: r'other')
  static const AttendanceSnapshotLeaveTypeEnum other = _$attendanceSnapshotLeaveTypeEnum_other;

  static Serializer<AttendanceSnapshotLeaveTypeEnum> get serializer => _$attendanceSnapshotLeaveTypeEnumSerializer;

  const AttendanceSnapshotLeaveTypeEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshotLeaveTypeEnum> get values => _$attendanceSnapshotLeaveTypeEnumValues;
  static AttendanceSnapshotLeaveTypeEnum valueOf(String name) => _$attendanceSnapshotLeaveTypeEnumValueOf(name);
}

