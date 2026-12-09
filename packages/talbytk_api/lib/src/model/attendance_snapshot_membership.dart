//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot_membership.g.dart';

/// AttendanceSnapshotMembership
///
/// Properties:
/// * [businessMembershipId] 
/// * [userId] 
/// * [businessId] 
/// * [status] 
/// * [displayName] 
/// * [username] 
/// * [joinedAt] 
/// * [attendancePinVersion] 
/// * [pinEnrolled] 
/// * [roleCodes] 
@BuiltValue()
abstract class AttendanceSnapshotMembership implements Built<AttendanceSnapshotMembership, AttendanceSnapshotMembershipBuilder> {
  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'user_id')
  String get userId;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'status')
  AttendanceSnapshotMembershipStatusEnum get status;
  // enum statusEnum {  active,  };

  @BuiltValueField(wireName: r'display_name')
  String? get displayName;

  @BuiltValueField(wireName: r'username')
  String? get username;

  @BuiltValueField(wireName: r'joined_at')
  String get joinedAt;

  @BuiltValueField(wireName: r'attendance_pin_version')
  int get attendancePinVersion;

  @BuiltValueField(wireName: r'pin_enrolled')
  bool get pinEnrolled;

  @BuiltValueField(wireName: r'role_codes')
  BuiltList<String> get roleCodes;

  AttendanceSnapshotMembership._();

  factory AttendanceSnapshotMembership([void updates(AttendanceSnapshotMembershipBuilder b)]) = _$AttendanceSnapshotMembership;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshotMembershipBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshotMembership> get serializer => _$AttendanceSnapshotMembershipSerializer();
}

class _$AttendanceSnapshotMembershipSerializer implements PrimitiveSerializer<AttendanceSnapshotMembership> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshotMembership, _$AttendanceSnapshotMembership];

  @override
  final String wireName = r'AttendanceSnapshotMembership';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshotMembership object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_membership_id';
    yield serializers.serialize(
      object.businessMembershipId,
      specifiedType: const FullType(String),
    );
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AttendanceSnapshotMembershipStatusEnum),
    );
    if (object.displayName != null) {
      yield r'display_name';
      yield serializers.serialize(
        object.displayName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.username != null) {
      yield r'username';
      yield serializers.serialize(
        object.username,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'joined_at';
    yield serializers.serialize(
      object.joinedAt,
      specifiedType: const FullType(String),
    );
    yield r'attendance_pin_version';
    yield serializers.serialize(
      object.attendancePinVersion,
      specifiedType: const FullType(int),
    );
    yield r'pin_enrolled';
    yield serializers.serialize(
      object.pinEnrolled,
      specifiedType: const FullType(bool),
    );
    yield r'role_codes';
    yield serializers.serialize(
      object.roleCodes,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshotMembership object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshotMembershipBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_membership_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessMembershipId = valueDes;
          break;
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceSnapshotMembershipStatusEnum),
          ) as AttendanceSnapshotMembershipStatusEnum;
          result.status = valueDes;
          break;
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.displayName = valueDes;
          break;
        case r'username':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.username = valueDes;
          break;
        case r'joined_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.joinedAt = valueDes;
          break;
        case r'attendance_pin_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.attendancePinVersion = valueDes;
          break;
        case r'pin_enrolled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.pinEnrolled = valueDes;
          break;
        case r'role_codes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.roleCodes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceSnapshotMembership deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshotMembershipBuilder();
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

class AttendanceSnapshotMembershipStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'active')
  static const AttendanceSnapshotMembershipStatusEnum active = _$attendanceSnapshotMembershipStatusEnum_active;

  static Serializer<AttendanceSnapshotMembershipStatusEnum> get serializer => _$attendanceSnapshotMembershipStatusEnumSerializer;

  const AttendanceSnapshotMembershipStatusEnum._(String name): super(name);

  static BuiltSet<AttendanceSnapshotMembershipStatusEnum> get values => _$attendanceSnapshotMembershipStatusEnumValues;
  static AttendanceSnapshotMembershipStatusEnum valueOf(String name) => _$attendanceSnapshotMembershipStatusEnumValueOf(name);
}

