//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_restore_event.g.dart';

/// AttendanceRestoreEvent
///
/// Properties:
/// * [sequence] 
/// * [serverEventId] 
/// * [idempotencyKey] 
/// * [clientAttendanceId] 
/// * [businessMembershipId] 
/// * [businessLocationId] 
/// * [timezoneAtEvent] 
/// * [workDate] 
/// * [operation] 
/// * [reportedAt] 
/// * [source_] 
/// * [payloadSha256] 
/// * [acceptedVersion] 
/// * [acceptedAt] 
/// * [serverAttendanceIdAtAccept] 
/// * [attendanceRecordId] 
@BuiltValue()
abstract class AttendanceRestoreEvent implements Built<AttendanceRestoreEvent, AttendanceRestoreEventBuilder> {
  @BuiltValueField(wireName: r'sequence')
  int get sequence;

  @BuiltValueField(wireName: r'server_event_id')
  String get serverEventId;

  @BuiltValueField(wireName: r'idempotency_key')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'client_attendance_id')
  String get clientAttendanceId;

  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'business_location_id')
  String get businessLocationId;

  @BuiltValueField(wireName: r'timezone_at_event')
  String get timezoneAtEvent;

  @BuiltValueField(wireName: r'work_date')
  String get workDate;

  @BuiltValueField(wireName: r'operation')
  AttendanceRestoreEventOperationEnum get operation;
  // enum operationEnum {  check_in,  check_out,  };

  @BuiltValueField(wireName: r'reported_at')
  String get reportedAt;

  @BuiltValueField(wireName: r'source')
  AttendanceRestoreEventSource_Enum get source_;
  // enum source_Enum {  kiosk,  };

  @BuiltValueField(wireName: r'payload_sha256')
  String get payloadSha256;

  @BuiltValueField(wireName: r'accepted_version')
  int get acceptedVersion;

  @BuiltValueField(wireName: r'accepted_at')
  String get acceptedAt;

  @BuiltValueField(wireName: r'server_attendance_id_at_accept')
  String? get serverAttendanceIdAtAccept;

  @BuiltValueField(wireName: r'attendance_record_id')
  String? get attendanceRecordId;

  AttendanceRestoreEvent._();

  factory AttendanceRestoreEvent([void updates(AttendanceRestoreEventBuilder b)]) = _$AttendanceRestoreEvent;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestoreEventBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestoreEvent> get serializer => _$AttendanceRestoreEventSerializer();
}

class _$AttendanceRestoreEventSerializer implements PrimitiveSerializer<AttendanceRestoreEvent> {
  @override
  final Iterable<Type> types = const [AttendanceRestoreEvent, _$AttendanceRestoreEvent];

  @override
  final String wireName = r'AttendanceRestoreEvent';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestoreEvent object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'sequence';
    yield serializers.serialize(
      object.sequence,
      specifiedType: const FullType(int),
    );
    yield r'server_event_id';
    yield serializers.serialize(
      object.serverEventId,
      specifiedType: const FullType(String),
    );
    yield r'idempotency_key';
    yield serializers.serialize(
      object.idempotencyKey,
      specifiedType: const FullType(String),
    );
    yield r'client_attendance_id';
    yield serializers.serialize(
      object.clientAttendanceId,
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
    yield r'timezone_at_event';
    yield serializers.serialize(
      object.timezoneAtEvent,
      specifiedType: const FullType(String),
    );
    yield r'work_date';
    yield serializers.serialize(
      object.workDate,
      specifiedType: const FullType(String),
    );
    yield r'operation';
    yield serializers.serialize(
      object.operation,
      specifiedType: const FullType(AttendanceRestoreEventOperationEnum),
    );
    yield r'reported_at';
    yield serializers.serialize(
      object.reportedAt,
      specifiedType: const FullType(String),
    );
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(AttendanceRestoreEventSource_Enum),
    );
    yield r'payload_sha256';
    yield serializers.serialize(
      object.payloadSha256,
      specifiedType: const FullType(String),
    );
    yield r'accepted_version';
    yield serializers.serialize(
      object.acceptedVersion,
      specifiedType: const FullType(int),
    );
    yield r'accepted_at';
    yield serializers.serialize(
      object.acceptedAt,
      specifiedType: const FullType(String),
    );
    yield r'server_attendance_id_at_accept';
    yield object.serverAttendanceIdAtAccept == null ? null : serializers.serialize(
      object.serverAttendanceIdAtAccept,
      specifiedType: const FullType.nullable(String),
    );
    yield r'attendance_record_id';
    yield object.attendanceRecordId == null ? null : serializers.serialize(
      object.attendanceRecordId,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestoreEvent object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceRestoreEventBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'sequence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sequence = valueDes;
          break;
        case r'server_event_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serverEventId = valueDes;
          break;
        case r'idempotency_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idempotencyKey = valueDes;
          break;
        case r'client_attendance_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientAttendanceId = valueDes;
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
        case r'timezone_at_event':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezoneAtEvent = valueDes;
          break;
        case r'work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.workDate = valueDes;
          break;
        case r'operation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestoreEventOperationEnum),
          ) as AttendanceRestoreEventOperationEnum;
          result.operation = valueDes;
          break;
        case r'reported_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reportedAt = valueDes;
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestoreEventSource_Enum),
          ) as AttendanceRestoreEventSource_Enum;
          result.source_ = valueDes;
          break;
        case r'payload_sha256':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.payloadSha256 = valueDes;
          break;
        case r'accepted_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.acceptedVersion = valueDes;
          break;
        case r'accepted_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.acceptedAt = valueDes;
          break;
        case r'server_attendance_id_at_accept':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.serverAttendanceIdAtAccept = valueDes;
          break;
        case r'attendance_record_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.attendanceRecordId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceRestoreEvent deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestoreEventBuilder();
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

class AttendanceRestoreEventOperationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in')
  static const AttendanceRestoreEventOperationEnum checkIn = _$attendanceRestoreEventOperationEnum_checkIn;
  @BuiltValueEnumConst(wireName: r'check_out')
  static const AttendanceRestoreEventOperationEnum checkOut = _$attendanceRestoreEventOperationEnum_checkOut;

  static Serializer<AttendanceRestoreEventOperationEnum> get serializer => _$attendanceRestoreEventOperationEnumSerializer;

  const AttendanceRestoreEventOperationEnum._(String name): super(name);

  static BuiltSet<AttendanceRestoreEventOperationEnum> get values => _$attendanceRestoreEventOperationEnumValues;
  static AttendanceRestoreEventOperationEnum valueOf(String name) => _$attendanceRestoreEventOperationEnumValueOf(name);
}

class AttendanceRestoreEventSource_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'kiosk')
  static const AttendanceRestoreEventSource_Enum kiosk = _$attendanceRestoreEventSourceEnum_kiosk;

  static Serializer<AttendanceRestoreEventSource_Enum> get serializer => _$attendanceRestoreEventSourceEnumSerializer;

  const AttendanceRestoreEventSource_Enum._(String name): super(name);

  static BuiltSet<AttendanceRestoreEventSource_Enum> get values => _$attendanceRestoreEventSourceEnumValues;
  static AttendanceRestoreEventSource_Enum valueOf(String name) => _$attendanceRestoreEventSourceEnumValueOf(name);
}

