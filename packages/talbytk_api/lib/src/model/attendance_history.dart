//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_history_record.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_history.g.dart';

/// AttendanceHistory
///
/// Properties:
/// * [schemaVersion] 
/// * [complete] - Must be true; false is not accepted by the attendance protocol.
/// * [businessId] 
/// * [ownerUserId] 
/// * [generatedAt] 
/// * [recordCount] 
/// * [records] 
/// * [fromWorkDate] 
/// * [toWorkDate] 
@BuiltValue()
abstract class AttendanceHistory implements Built<AttendanceHistory, AttendanceHistoryBuilder> {
  @BuiltValueField(wireName: r'schema_version')
  AttendanceHistorySchemaVersionEnum get schemaVersion;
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

  @BuiltValueField(wireName: r'record_count')
  int get recordCount;

  @BuiltValueField(wireName: r'records')
  BuiltList<AttendanceHistoryRecord> get records;

  @BuiltValueField(wireName: r'from_work_date')
  String get fromWorkDate;

  @BuiltValueField(wireName: r'to_work_date')
  String get toWorkDate;

  AttendanceHistory._();

  factory AttendanceHistory([void updates(AttendanceHistoryBuilder b)]) = _$AttendanceHistory;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceHistoryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceHistory> get serializer => _$AttendanceHistorySerializer();
}

class _$AttendanceHistorySerializer implements PrimitiveSerializer<AttendanceHistory> {
  @override
  final Iterable<Type> types = const [AttendanceHistory, _$AttendanceHistory];

  @override
  final String wireName = r'AttendanceHistory';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceHistory object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'schema_version';
    yield serializers.serialize(
      object.schemaVersion,
      specifiedType: const FullType(AttendanceHistorySchemaVersionEnum),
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
    yield r'record_count';
    yield serializers.serialize(
      object.recordCount,
      specifiedType: const FullType(int),
    );
    yield r'records';
    yield serializers.serialize(
      object.records,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryRecord)]),
    );
    yield r'from_work_date';
    yield serializers.serialize(
      object.fromWorkDate,
      specifiedType: const FullType(String),
    );
    yield r'to_work_date';
    yield serializers.serialize(
      object.toWorkDate,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceHistory object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceHistoryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'schema_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceHistorySchemaVersionEnum),
          ) as AttendanceHistorySchemaVersionEnum;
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
        case r'record_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.recordCount = valueDes;
          break;
        case r'records':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryRecord)]),
          ) as BuiltList<AttendanceHistoryRecord>;
          result.records.replace(valueDes);
          break;
        case r'from_work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fromWorkDate = valueDes;
          break;
        case r'to_work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.toWorkDate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceHistory deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceHistoryBuilder();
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

class AttendanceHistorySchemaVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceHistorySchemaVersionEnum number1 = _$attendanceHistorySchemaVersionEnum_number1;

  static Serializer<AttendanceHistorySchemaVersionEnum> get serializer => _$attendanceHistorySchemaVersionEnumSerializer;

  const AttendanceHistorySchemaVersionEnum._(String name): super(name);

  static BuiltSet<AttendanceHistorySchemaVersionEnum> get values => _$attendanceHistorySchemaVersionEnumValues;
  static AttendanceHistorySchemaVersionEnum valueOf(String name) => _$attendanceHistorySchemaVersionEnumValueOf(name);
}

