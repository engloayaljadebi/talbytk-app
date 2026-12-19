//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_history_receipt.g.dart';

/// AttendanceHistoryReceipt
///
/// Properties:
/// * [idempotencyKey] 
/// * [clientAttendanceId] 
/// * [operation] 
/// * [acceptedVersion] 
/// * [acceptedAt] 
/// * [serverEventId] 
/// * [sequence] 
/// * [payloadSha256] 
@BuiltValue()
abstract class AttendanceHistoryReceipt implements Built<AttendanceHistoryReceipt, AttendanceHistoryReceiptBuilder> {
  @BuiltValueField(wireName: r'idempotency_key')
  String get idempotencyKey;

  @BuiltValueField(wireName: r'client_attendance_id')
  String get clientAttendanceId;

  @BuiltValueField(wireName: r'operation')
  AttendanceHistoryReceiptOperationEnum get operation;
  // enum operationEnum {  check_in,  check_out,  };

  @BuiltValueField(wireName: r'accepted_version')
  int get acceptedVersion;

  @BuiltValueField(wireName: r'accepted_at')
  String get acceptedAt;

  @BuiltValueField(wireName: r'server_event_id')
  String get serverEventId;

  @BuiltValueField(wireName: r'sequence')
  int get sequence;

  @BuiltValueField(wireName: r'payload_sha256')
  String get payloadSha256;

  AttendanceHistoryReceipt._();

  factory AttendanceHistoryReceipt([void updates(AttendanceHistoryReceiptBuilder b)]) = _$AttendanceHistoryReceipt;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceHistoryReceiptBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceHistoryReceipt> get serializer => _$AttendanceHistoryReceiptSerializer();
}

class _$AttendanceHistoryReceiptSerializer implements PrimitiveSerializer<AttendanceHistoryReceipt> {
  @override
  final Iterable<Type> types = const [AttendanceHistoryReceipt, _$AttendanceHistoryReceipt];

  @override
  final String wireName = r'AttendanceHistoryReceipt';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceHistoryReceipt object, {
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
      specifiedType: const FullType(AttendanceHistoryReceiptOperationEnum),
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
    yield r'server_event_id';
    yield serializers.serialize(
      object.serverEventId,
      specifiedType: const FullType(String),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceHistoryReceipt object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceHistoryReceiptBuilder result,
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
            specifiedType: const FullType(AttendanceHistoryReceiptOperationEnum),
          ) as AttendanceHistoryReceiptOperationEnum;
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
        case r'server_event_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serverEventId = valueDes;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceHistoryReceipt deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceHistoryReceiptBuilder();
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

class AttendanceHistoryReceiptOperationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in')
  static const AttendanceHistoryReceiptOperationEnum checkIn = _$attendanceHistoryReceiptOperationEnum_checkIn;
  @BuiltValueEnumConst(wireName: r'check_out')
  static const AttendanceHistoryReceiptOperationEnum checkOut = _$attendanceHistoryReceiptOperationEnum_checkOut;

  static Serializer<AttendanceHistoryReceiptOperationEnum> get serializer => _$attendanceHistoryReceiptOperationEnumSerializer;

  const AttendanceHistoryReceiptOperationEnum._(String name): super(name);

  static BuiltSet<AttendanceHistoryReceiptOperationEnum> get values => _$attendanceHistoryReceiptOperationEnumValues;
  static AttendanceHistoryReceiptOperationEnum valueOf(String name) => _$attendanceHistoryReceiptOperationEnumValueOf(name);
}

