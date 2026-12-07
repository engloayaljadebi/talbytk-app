//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_event_request.g.dart';

/// AttendanceEventRequest
///
/// Properties:
/// * [schemaVersion] 
/// * [idempotencyKey] 
/// * [clientAttendanceId] 
/// * [businessMembershipId] 
/// * [businessLocationId] 
/// * [timezoneAtEvent] 
/// * [workDate] 
/// * [operation] 
/// * [reportedAt] 
/// * [source_] 
/// * [requiresReview] - Must be true; false is not accepted by the attendance protocol.
@BuiltValue()
abstract class AttendanceEventRequest implements Built<AttendanceEventRequest, AttendanceEventRequestBuilder> {
  @BuiltValueField(wireName: r'schema_version')
  AttendanceEventRequestSchemaVersionEnum get schemaVersion;
  // enum schemaVersionEnum {  1,  };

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
  AttendanceEventRequestOperationEnum get operation;
  // enum operationEnum {  check_in,  check_out,  };

  @BuiltValueField(wireName: r'reported_at')
  String get reportedAt;

  @BuiltValueField(wireName: r'source')
  AttendanceEventRequestSource_Enum get source_;
  // enum source_Enum {  kiosk,  };

  /// Must be true; false is not accepted by the attendance protocol.
  @BuiltValueField(wireName: r'requires_review')
  bool get requiresReview;

  AttendanceEventRequest._();

  factory AttendanceEventRequest([void updates(AttendanceEventRequestBuilder b)]) = _$AttendanceEventRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventRequest> get serializer => _$AttendanceEventRequestSerializer();
}

class _$AttendanceEventRequestSerializer implements PrimitiveSerializer<AttendanceEventRequest> {
  @override
  final Iterable<Type> types = const [AttendanceEventRequest, _$AttendanceEventRequest];

  @override
  final String wireName = r'AttendanceEventRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'schema_version';
    yield serializers.serialize(
      object.schemaVersion,
      specifiedType: const FullType(AttendanceEventRequestSchemaVersionEnum),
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
      specifiedType: const FullType(AttendanceEventRequestOperationEnum),
    );
    yield r'reported_at';
    yield serializers.serialize(
      object.reportedAt,
      specifiedType: const FullType(String),
    );
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(AttendanceEventRequestSource_Enum),
    );
    yield r'requires_review';
    yield serializers.serialize(
      object.requiresReview,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'schema_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventRequestSchemaVersionEnum),
          ) as AttendanceEventRequestSchemaVersionEnum;
          result.schemaVersion = valueDes;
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
            specifiedType: const FullType(AttendanceEventRequestOperationEnum),
          ) as AttendanceEventRequestOperationEnum;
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
            specifiedType: const FullType(AttendanceEventRequestSource_Enum),
          ) as AttendanceEventRequestSource_Enum;
          result.source_ = valueDes;
          break;
        case r'requires_review':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.requiresReview = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceEventRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventRequestBuilder();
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

class AttendanceEventRequestSchemaVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceEventRequestSchemaVersionEnum number1 = _$attendanceEventRequestSchemaVersionEnum_number1;

  static Serializer<AttendanceEventRequestSchemaVersionEnum> get serializer => _$attendanceEventRequestSchemaVersionEnumSerializer;

  const AttendanceEventRequestSchemaVersionEnum._(String name): super(name);

  static BuiltSet<AttendanceEventRequestSchemaVersionEnum> get values => _$attendanceEventRequestSchemaVersionEnumValues;
  static AttendanceEventRequestSchemaVersionEnum valueOf(String name) => _$attendanceEventRequestSchemaVersionEnumValueOf(name);
}

class AttendanceEventRequestOperationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in')
  static const AttendanceEventRequestOperationEnum checkIn = _$attendanceEventRequestOperationEnum_checkIn;
  @BuiltValueEnumConst(wireName: r'check_out')
  static const AttendanceEventRequestOperationEnum checkOut = _$attendanceEventRequestOperationEnum_checkOut;

  static Serializer<AttendanceEventRequestOperationEnum> get serializer => _$attendanceEventRequestOperationEnumSerializer;

  const AttendanceEventRequestOperationEnum._(String name): super(name);

  static BuiltSet<AttendanceEventRequestOperationEnum> get values => _$attendanceEventRequestOperationEnumValues;
  static AttendanceEventRequestOperationEnum valueOf(String name) => _$attendanceEventRequestOperationEnumValueOf(name);
}

class AttendanceEventRequestSource_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'kiosk')
  static const AttendanceEventRequestSource_Enum kiosk = _$attendanceEventRequestSourceEnum_kiosk;

  static Serializer<AttendanceEventRequestSource_Enum> get serializer => _$attendanceEventRequestSourceEnumSerializer;

  const AttendanceEventRequestSource_Enum._(String name): super(name);

  static BuiltSet<AttendanceEventRequestSource_Enum> get values => _$attendanceEventRequestSourceEnumValues;
  static AttendanceEventRequestSource_Enum valueOf(String name) => _$attendanceEventRequestSourceEnumValueOf(name);
}

