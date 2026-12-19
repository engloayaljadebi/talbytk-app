//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_event_receipt.g.dart';

/// AttendanceEventReceipt
///
/// Properties:
/// * [idempotencyKey] 
/// * [clientAttendanceId] 
/// * [operation] 
/// * [acceptedVersion] 
/// * [acceptedAt] 
/// * [serverAttendanceId] 
/// * [replayed] 
/// * [sequence] 
/// * [payloadSha256] 
/// * [serverEventId] 
@BuiltValue()
abstract class AttendanceEventReceipt implements Built<AttendanceEventReceipt, AttendanceEventReceiptBuilder> {
  @BuiltValueField(wireName: r'idempotency_key')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'client_attendance_id')
  String get clientAttendanceId;

  @BuiltValueField(wireName: r'operation')
  AttendanceEventReceiptOperationEnum get operation;
  // enum operationEnum {  check_in,  check_out,  };

  @BuiltValueField(wireName: r'accepted_version')
  int get acceptedVersion;

  @BuiltValueField(wireName: r'accepted_at')
  String get acceptedAt;

  @BuiltValueField(wireName: r'server_attendance_id')
  String? get serverAttendanceId;

  @BuiltValueField(wireName: r'replayed')
  bool get replayed;

  @BuiltValueField(wireName: r'sequence')
  int get sequence;

  @BuiltValueField(wireName: r'payload_sha256')
  String get payloadSha256;

  @BuiltValueField(wireName: r'server_event_id')
  String get serverEventId;

  AttendanceEventReceipt._();

  factory AttendanceEventReceipt([void updates(AttendanceEventReceiptBuilder b)]) = _$AttendanceEventReceipt;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceEventReceiptBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceEventReceipt> get serializer => _$AttendanceEventReceiptSerializer();
}

class _$AttendanceEventReceiptSerializer implements PrimitiveSerializer<AttendanceEventReceipt> {
  @override
  final Iterable<Type> types = const [AttendanceEventReceipt, _$AttendanceEventReceipt];

  @override
  final String wireName = r'AttendanceEventReceipt';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceEventReceipt object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'operation';
    yield serializers.serialize(
      object.operation,
      specifiedType: const FullType(AttendanceEventReceiptOperationEnum),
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
    yield r'server_attendance_id';
    yield object.serverAttendanceId == null ? null : serializers.serialize(
      object.serverAttendanceId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'replayed';
    yield serializers.serialize(
      object.replayed,
      specifiedType: const FullType(bool),
    );
    yield r'sequence';
    yield serializers.serialize(
      object.sequence,
      specifiedType: const FullType(int),
    );
    yield r'payload_sha256';
    yield serializers.serialize(
      object.payloadSha256,
      specifiedType: const FullType(String),
    );
    yield r'server_event_id';
    yield serializers.serialize(
      object.serverEventId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceEventReceipt object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceEventReceiptBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'operation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceEventReceiptOperationEnum),
          ) as AttendanceEventReceiptOperationEnum;
          result.operation = valueDes;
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
        case r'server_attendance_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.serverAttendanceId = valueDes;
          break;
        case r'replayed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.replayed = valueDes;
          break;
        case r'sequence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sequence = valueDes;
          break;
        case r'payload_sha256':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.payloadSha256 = valueDes;
          break;
        case r'server_event_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serverEventId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceEventReceipt deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceEventReceiptBuilder();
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

class AttendanceEventReceiptOperationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in')
  static const AttendanceEventReceiptOperationEnum checkIn = _$attendanceEventReceiptOperationEnum_checkIn;
  @BuiltValueEnumConst(wireName: r'check_out')
  static const AttendanceEventReceiptOperationEnum checkOut = _$attendanceEventReceiptOperationEnum_checkOut;

  static Serializer<AttendanceEventReceiptOperationEnum> get serializer => _$attendanceEventReceiptOperationEnumSerializer;

  const AttendanceEventReceiptOperationEnum._(String name): super(name);

  static BuiltSet<AttendanceEventReceiptOperationEnum> get values => _$attendanceEventReceiptOperationEnumValues;
  static AttendanceEventReceiptOperationEnum valueOf(String name) => _$attendanceEventReceiptOperationEnumValueOf(name);
}

