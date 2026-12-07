//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/attendance_snapshot_location.dart';
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_snapshot_schedule.dart';
import 'package:talbytk_api/src/model/attendance_snapshot_leave.dart';
import 'package:talbytk_api/src/model/attendance_snapshot_membership.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot.g.dart';

/// AttendanceSnapshot
///
/// Properties:
/// * [schemaVersion] 
/// * [complete] - Must be true; false is not accepted by the attendance protocol.
/// * [businessId] 
/// * [ownerUserId] 
/// * [generatedAt] 
/// * [actorMembershipId] 
/// * [expiresAt] 
/// * [location] 
/// * [memberships] 
/// * [schedules] 
/// * [leaves] 
@BuiltValue()
abstract class AttendanceSnapshot implements Built<AttendanceSnapshot, AttendanceSnapshotBuilder> {
  @BuiltValueField(wireName: r'schema_version')
  AttendanceSnapshotSchemaVersionEnum get schemaVersion;
  // enum schemaVersionEnum {  1,  };

  /// Must be true; false is not accepted by the attendance protocol.
  @BuiltValueField(wireName: r'complete')
  bool get complete;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'owner_user_id')
  String get ownerUserId;

  @BuiltValueField(wireName: r'generated_at')
  String get generatedAt;

  @BuiltValueField(wireName: r'actor_membership_id')
  String get actorMembershipId;

  @BuiltValueField(wireName: r'expires_at')
  String get expiresAt;

  @BuiltValueField(wireName: r'location')
  AttendanceSnapshotLocation get location;

  @BuiltValueField(wireName: r'memberships')
  BuiltList<AttendanceSnapshotMembership> get memberships;

  @BuiltValueField(wireName: r'schedules')
  BuiltList<AttendanceSnapshotSchedule> get schedules;

  @BuiltValueField(wireName: r'leaves')
  BuiltList<AttendanceSnapshotLeave> get leaves;

  AttendanceSnapshot._();

  factory AttendanceSnapshot([void updates(AttendanceSnapshotBuilder b)]) = _$AttendanceSnapshot;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshotBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshot> get serializer => _$AttendanceSnapshotSerializer();
}

class _$AttendanceSnapshotSerializer implements PrimitiveSerializer<AttendanceSnapshot> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshot, _$AttendanceSnapshot];

  @override
  final String wireName = r'AttendanceSnapshot';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshot object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'schema_version';
    yield serializers.serialize(
      object.schemaVersion,
      specifiedType: const FullType(AttendanceSnapshotSchemaVersionEnum),
    );
    yield r'complete';
    yield serializers.serialize(
      object.complete,
      specifiedType: const FullType(bool),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'owner_user_id';
    yield serializers.serialize(
      object.ownerUserId,
      specifiedType: const FullType(String),
    );
    yield r'generated_at';
    yield serializers.serialize(
      object.generatedAt,
      specifiedType: const FullType(String),
    );
    yield r'actor_membership_id';
    yield serializers.serialize(
      object.actorMembershipId,
      specifiedType: const FullType(String),
    );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(String),
    );
    yield r'location';
    yield serializers.serialize(
      object.location,
      specifiedType: const FullType(AttendanceSnapshotLocation),
    );
    yield r'memberships';
    yield serializers.serialize(
      object.memberships,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotMembership)]),
    );
    yield r'schedules';
    yield serializers.serialize(
      object.schedules,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotSchedule)]),
    );
    yield r'leaves';
    yield serializers.serialize(
      object.leaves,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotLeave)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshot object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshotBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'schema_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshotSchemaVersionEnum),
          ) as AttendanceSnapshotSchemaVersionEnum;
          result.schemaVersion = valueDes;
          break;
        case r'complete':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.complete = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'owner_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.ownerUserId = valueDes;
          break;
        case r'generated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.generatedAt = valueDes;
          break;
        case r'actor_membership_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.actorMembershipId = valueDes;
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expiresAt = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshotLocation),
          ) as AttendanceSnapshotLocation;
          result.location.replace(valueDes);
          break;
        case r'memberships':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotMembership)]),
          ) as BuiltList<AttendanceSnapshotMembership>;
          result.memberships.replace(valueDes);
          break;
        case r'schedules':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotSchedule)]),
          ) as BuiltList<AttendanceSnapshotSchedule>;
          result.schedules.replace(valueDes);
          break;
        case r'leaves':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceSnapshotLeave)]),
          ) as BuiltList<AttendanceSnapshotLeave>;
          result.leaves.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceSnapshot deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshotBuilder();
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

class AttendanceSnapshotSchemaVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceSnapshotSchemaVersionEnum number1 = _$attendanceSnapshotSchemaVersionEnum_number1;

  static Serializer<AttendanceSnapshotSchemaVersionEnum> get serializer => _$attendanceSnapshotSchemaVersionEnumSerializer;

  const AttendanceSnapshotSchemaVersionEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshotSchemaVersionEnum> get values => _$attendanceSnapshotSchemaVersionEnumValues;
  static AttendanceSnapshotSchemaVersionEnum valueOf(String name) => _$attendanceSnapshotSchemaVersionEnumValueOf(name);
}

