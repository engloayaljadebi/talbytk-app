//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_history_receipt.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_history_record.g.dart';

/// AttendanceHistoryRecord
///
/// Properties:
/// * [serverAttendanceId] 
/// * [businessMembershipId] 
/// * [businessLocationId] 
/// * [workDate] 
/// * [timezoneAtEvent] 
/// * [checkInAt] 
/// * [checkInReportedAt] 
/// * [checkInReceivedAt] 
/// * [checkInApprovedAt] 
/// * [checkInSource] 
/// * [checkInTimeTrusted] 
/// * [checkInApprovalStatus] 
/// * [checkInApprovedByUserId] 
/// * [checkInApprovalReason] 
/// * [checkOutAt] 
/// * [checkOutReportedAt] 
/// * [checkOutReceivedAt] 
/// * [checkOutApprovedAt] 
/// * [checkOutSource] 
/// * [checkOutTimeTrusted] 
/// * [checkOutApprovalStatus] 
/// * [checkOutApprovedByUserId] 
/// * [checkOutApprovalReason] 
/// * [recordedByUserId] 
/// * [notes] 
/// * [correctedByUserId] 
/// * [correctionReason] 
/// * [correctedAt] 
/// * [requiresReview] 
/// * [version] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [receipts] 
@BuiltValue()
abstract class AttendanceHistoryRecord implements Built<AttendanceHistoryRecord, AttendanceHistoryRecordBuilder> {
  @BuiltValueField(wireName: r'server_attendance_id')
  String get serverAttendanceId;

  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'business_location_id')
  String get businessLocationId;

  @BuiltValueField(wireName: r'work_date')
  String get workDate;

  @BuiltValueField(wireName: r'timezone_at_event')
  String? get timezoneAtEvent;

  @BuiltValueField(wireName: r'check_in_at')
  String? get checkInAt;

  @BuiltValueField(wireName: r'check_in_reported_at')
  String? get checkInReportedAt;

  @BuiltValueField(wireName: r'check_in_received_at')
  String? get checkInReceivedAt;

  @BuiltValueField(wireName: r'check_in_approved_at')
  String? get checkInApprovedAt;

  @BuiltValueField(wireName: r'check_in_source')
  AttendanceHistoryRecordCheckInSourceEnum get checkInSource;
  // enum checkInSourceEnum {  mobile,  kiosk,  manager,  auto,  };

  @BuiltValueField(wireName: r'check_in_time_trusted')
  bool get checkInTimeTrusted;

  @BuiltValueField(wireName: r'check_in_approval_status')
  AttendanceHistoryRecordCheckInApprovalStatusEnum get checkInApprovalStatus;
  // enum checkInApprovalStatusEnum {  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'check_in_approved_by_user_id')
  String? get checkInApprovedByUserId;

  @BuiltValueField(wireName: r'check_in_approval_reason')
  String? get checkInApprovalReason;

  @BuiltValueField(wireName: r'check_out_at')
  String? get checkOutAt;

  @BuiltValueField(wireName: r'check_out_reported_at')
  String? get checkOutReportedAt;

  @BuiltValueField(wireName: r'check_out_received_at')
  String? get checkOutReceivedAt;

  @BuiltValueField(wireName: r'check_out_approved_at')
  String? get checkOutApprovedAt;

  @BuiltValueField(wireName: r'check_out_source')
  AttendanceHistoryRecordCheckOutSourceEnum? get checkOutSource;
  // enum checkOutSourceEnum {  mobile,  kiosk,  manager,  auto,  ,  };

  @BuiltValueField(wireName: r'check_out_time_trusted')
  bool get checkOutTimeTrusted;

  @BuiltValueField(wireName: r'check_out_approval_status')
  AttendanceHistoryRecordCheckOutApprovalStatusEnum get checkOutApprovalStatus;
  // enum checkOutApprovalStatusEnum {  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'check_out_approved_by_user_id')
  String? get checkOutApprovedByUserId;

  @BuiltValueField(wireName: r'check_out_approval_reason')
  String? get checkOutApprovalReason;

  @BuiltValueField(wireName: r'recorded_by_user_id')
  String? get recordedByUserId;

  @BuiltValueField(wireName: r'notes')
  String? get notes;

  @BuiltValueField(wireName: r'corrected_by_user_id')
  String? get correctedByUserId;

  @BuiltValueField(wireName: r'correction_reason')
  String? get correctionReason;

  @BuiltValueField(wireName: r'corrected_at')
  String? get correctedAt;

  @BuiltValueField(wireName: r'requires_review')
  bool get requiresReview;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'created_at')
  String? get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  String? get updatedAt;

  @BuiltValueField(wireName: r'receipts')
  BuiltList<AttendanceHistoryReceipt> get receipts;

  AttendanceHistoryRecord._();

  factory AttendanceHistoryRecord([void updates(AttendanceHistoryRecordBuilder b)]) = _$AttendanceHistoryRecord;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceHistoryRecordBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceHistoryRecord> get serializer => _$AttendanceHistoryRecordSerializer();
}

class _$AttendanceHistoryRecordSerializer implements PrimitiveSerializer<AttendanceHistoryRecord> {
  @override
  final Iterable<Type> types = const [AttendanceHistoryRecord, _$AttendanceHistoryRecord];

  @override
  final String wireName = r'AttendanceHistoryRecord';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceHistoryRecord object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'server_attendance_id';
    yield serializers.serialize(
      object.serverAttendanceId,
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
    yield r'work_date';
    yield serializers.serialize(
      object.workDate,
      specifiedType: const FullType(String),
    );
    yield r'timezone_at_event';
    yield object.timezoneAtEvent == null ? null : serializers.serialize(
      object.timezoneAtEvent,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_at';
    yield object.checkInAt == null ? null : serializers.serialize(
      object.checkInAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_reported_at';
    yield object.checkInReportedAt == null ? null : serializers.serialize(
      object.checkInReportedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_received_at';
    yield object.checkInReceivedAt == null ? null : serializers.serialize(
      object.checkInReceivedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_approved_at';
    yield object.checkInApprovedAt == null ? null : serializers.serialize(
      object.checkInApprovedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_source';
    yield serializers.serialize(
      object.checkInSource,
      specifiedType: const FullType(AttendanceHistoryRecordCheckInSourceEnum),
    );
    yield r'check_in_time_trusted';
    yield serializers.serialize(
      object.checkInTimeTrusted,
      specifiedType: const FullType(bool),
    );
    yield r'check_in_approval_status';
    yield serializers.serialize(
      object.checkInApprovalStatus,
      specifiedType: const FullType(AttendanceHistoryRecordCheckInApprovalStatusEnum),
    );
    yield r'check_in_approved_by_user_id';
    yield object.checkInApprovedByUserId == null ? null : serializers.serialize(
      object.checkInApprovedByUserId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_in_approval_reason';
    yield object.checkInApprovalReason == null ? null : serializers.serialize(
      object.checkInApprovalReason,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_at';
    yield object.checkOutAt == null ? null : serializers.serialize(
      object.checkOutAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_reported_at';
    yield object.checkOutReportedAt == null ? null : serializers.serialize(
      object.checkOutReportedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_received_at';
    yield object.checkOutReceivedAt == null ? null : serializers.serialize(
      object.checkOutReceivedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_approved_at';
    yield object.checkOutApprovedAt == null ? null : serializers.serialize(
      object.checkOutApprovedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_source';
    yield object.checkOutSource == null ? null : serializers.serialize(
      object.checkOutSource,
      specifiedType: const FullType.nullable(AttendanceHistoryRecordCheckOutSourceEnum),
    );
    yield r'check_out_time_trusted';
    yield serializers.serialize(
      object.checkOutTimeTrusted,
      specifiedType: const FullType(bool),
    );
    yield r'check_out_approval_status';
    yield serializers.serialize(
      object.checkOutApprovalStatus,
      specifiedType: const FullType(AttendanceHistoryRecordCheckOutApprovalStatusEnum),
    );
    yield r'check_out_approved_by_user_id';
    yield object.checkOutApprovedByUserId == null ? null : serializers.serialize(
      object.checkOutApprovedByUserId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'check_out_approval_reason';
    yield object.checkOutApprovalReason == null ? null : serializers.serialize(
      object.checkOutApprovalReason,
      specifiedType: const FullType.nullable(String),
    );
    yield r'recorded_by_user_id';
    yield object.recordedByUserId == null ? null : serializers.serialize(
      object.recordedByUserId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'notes';
    yield object.notes == null ? null : serializers.serialize(
      object.notes,
      specifiedType: const FullType.nullable(String),
    );
    yield r'corrected_by_user_id';
    yield object.correctedByUserId == null ? null : serializers.serialize(
      object.correctedByUserId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'correction_reason';
    yield object.correctionReason == null ? null : serializers.serialize(
      object.correctionReason,
      specifiedType: const FullType.nullable(String),
    );
    yield r'corrected_at';
    yield object.correctedAt == null ? null : serializers.serialize(
      object.correctedAt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'requires_review';
    yield serializers.serialize(
      object.requiresReview,
      specifiedType: const FullType(bool),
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
    yield r'receipts';
    yield serializers.serialize(
      object.receipts,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryReceipt)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceHistoryRecord object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceHistoryRecordBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'server_attendance_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serverAttendanceId = valueDes;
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
        case r'work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.workDate = valueDes;
          break;
        case r'timezone_at_event':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.timezoneAtEvent = valueDes;
          break;
        case r'check_in_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInAt = valueDes;
          break;
        case r'check_in_reported_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInReportedAt = valueDes;
          break;
        case r'check_in_received_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInReceivedAt = valueDes;
          break;
        case r'check_in_approved_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInApprovedAt = valueDes;
          break;
        case r'check_in_source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceHistoryRecordCheckInSourceEnum),
          ) as AttendanceHistoryRecordCheckInSourceEnum;
          result.checkInSource = valueDes;
          break;
        case r'check_in_time_trusted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.checkInTimeTrusted = valueDes;
          break;
        case r'check_in_approval_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceHistoryRecordCheckInApprovalStatusEnum),
          ) as AttendanceHistoryRecordCheckInApprovalStatusEnum;
          result.checkInApprovalStatus = valueDes;
          break;
        case r'check_in_approved_by_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInApprovedByUserId = valueDes;
          break;
        case r'check_in_approval_reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkInApprovalReason = valueDes;
          break;
        case r'check_out_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutAt = valueDes;
          break;
        case r'check_out_reported_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutReportedAt = valueDes;
          break;
        case r'check_out_received_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutReceivedAt = valueDes;
          break;
        case r'check_out_approved_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutApprovedAt = valueDes;
          break;
        case r'check_out_source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AttendanceHistoryRecordCheckOutSourceEnum),
          ) as AttendanceHistoryRecordCheckOutSourceEnum?;
          if (valueDes == null) continue;
          result.checkOutSource = valueDes;
          break;
        case r'check_out_time_trusted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.checkOutTimeTrusted = valueDes;
          break;
        case r'check_out_approval_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceHistoryRecordCheckOutApprovalStatusEnum),
          ) as AttendanceHistoryRecordCheckOutApprovalStatusEnum;
          result.checkOutApprovalStatus = valueDes;
          break;
        case r'check_out_approved_by_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutApprovedByUserId = valueDes;
          break;
        case r'check_out_approval_reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.checkOutApprovalReason = valueDes;
          break;
        case r'recorded_by_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recordedByUserId = valueDes;
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.notes = valueDes;
          break;
        case r'corrected_by_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.correctedByUserId = valueDes;
          break;
        case r'correction_reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.correctionReason = valueDes;
          break;
        case r'corrected_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.correctedAt = valueDes;
          break;
        case r'requires_review':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.requiresReview = valueDes;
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
        case r'receipts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryReceipt)]),
          ) as BuiltList<AttendanceHistoryReceipt>;
          result.receipts.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceHistoryRecord deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceHistoryRecordBuilder();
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

class AttendanceHistoryRecordCheckInSourceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mobile')
  static const AttendanceHistoryRecordCheckInSourceEnum mobile = _$attendanceHistoryRecordCheckInSourceEnum_mobile;
  @BuiltValueEnumConst(wireName: r'kiosk')
  static const AttendanceHistoryRecordCheckInSourceEnum kiosk = _$attendanceHistoryRecordCheckInSourceEnum_kiosk;
  @BuiltValueEnumConst(wireName: r'manager')
  static const AttendanceHistoryRecordCheckInSourceEnum manager = _$attendanceHistoryRecordCheckInSourceEnum_manager;
  @BuiltValueEnumConst(wireName: r'auto')
  static const AttendanceHistoryRecordCheckInSourceEnum auto = _$attendanceHistoryRecordCheckInSourceEnum_auto;

  static Serializer<AttendanceHistoryRecordCheckInSourceEnum> get serializer => _$attendanceHistoryRecordCheckInSourceEnumSerializer;

  const AttendanceHistoryRecordCheckInSourceEnum._(String name): super(name);

  static BuiltSet<AttendanceHistoryRecordCheckInSourceEnum> get values => _$attendanceHistoryRecordCheckInSourceEnumValues;
  static AttendanceHistoryRecordCheckInSourceEnum valueOf(String name) => _$attendanceHistoryRecordCheckInSourceEnumValueOf(name);
}

class AttendanceHistoryRecordCheckInApprovalStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const AttendanceHistoryRecordCheckInApprovalStatusEnum pending = _$attendanceHistoryRecordCheckInApprovalStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const AttendanceHistoryRecordCheckInApprovalStatusEnum approved = _$attendanceHistoryRecordCheckInApprovalStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AttendanceHistoryRecordCheckInApprovalStatusEnum rejected = _$attendanceHistoryRecordCheckInApprovalStatusEnum_rejected;

  static Serializer<AttendanceHistoryRecordCheckInApprovalStatusEnum> get serializer => _$attendanceHistoryRecordCheckInApprovalStatusEnumSerializer;

  const AttendanceHistoryRecordCheckInApprovalStatusEnum._(String name): super(name);

  static BuiltSet<AttendanceHistoryRecordCheckInApprovalStatusEnum> get values => _$attendanceHistoryRecordCheckInApprovalStatusEnumValues;
  static AttendanceHistoryRecordCheckInApprovalStatusEnum valueOf(String name) => _$attendanceHistoryRecordCheckInApprovalStatusEnumValueOf(name);
}

class AttendanceHistoryRecordCheckOutSourceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mobile')
  static const AttendanceHistoryRecordCheckOutSourceEnum mobile = _$attendanceHistoryRecordCheckOutSourceEnum_mobile;
  @BuiltValueEnumConst(wireName: r'kiosk')
  static const AttendanceHistoryRecordCheckOutSourceEnum kiosk = _$attendanceHistoryRecordCheckOutSourceEnum_kiosk;
  @BuiltValueEnumConst(wireName: r'manager')
  static const AttendanceHistoryRecordCheckOutSourceEnum manager = _$attendanceHistoryRecordCheckOutSourceEnum_manager;
  @BuiltValueEnumConst(wireName: r'auto')
  static const AttendanceHistoryRecordCheckOutSourceEnum auto = _$attendanceHistoryRecordCheckOutSourceEnum_auto;

  static Serializer<AttendanceHistoryRecordCheckOutSourceEnum> get serializer => _$attendanceHistoryRecordCheckOutSourceEnumSerializer;

  const AttendanceHistoryRecordCheckOutSourceEnum._(String name): super(name);

  static BuiltSet<AttendanceHistoryRecordCheckOutSourceEnum> get values => _$attendanceHistoryRecordCheckOutSourceEnumValues;
  static AttendanceHistoryRecordCheckOutSourceEnum valueOf(String name) => _$attendanceHistoryRecordCheckOutSourceEnumValueOf(name);
}

class AttendanceHistoryRecordCheckOutApprovalStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const AttendanceHistoryRecordCheckOutApprovalStatusEnum pending = _$attendanceHistoryRecordCheckOutApprovalStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const AttendanceHistoryRecordCheckOutApprovalStatusEnum approved = _$attendanceHistoryRecordCheckOutApprovalStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AttendanceHistoryRecordCheckOutApprovalStatusEnum rejected = _$attendanceHistoryRecordCheckOutApprovalStatusEnum_rejected;

  static Serializer<AttendanceHistoryRecordCheckOutApprovalStatusEnum> get serializer => _$attendanceHistoryRecordCheckOutApprovalStatusEnumSerializer;

  const AttendanceHistoryRecordCheckOutApprovalStatusEnum._(String name): super(name);

  static BuiltSet<AttendanceHistoryRecordCheckOutApprovalStatusEnum> get values => _$attendanceHistoryRecordCheckOutApprovalStatusEnumValues;
  static AttendanceHistoryRecordCheckOutApprovalStatusEnum valueOf(String name) => _$attendanceHistoryRecordCheckOutApprovalStatusEnumValueOf(name);
}

