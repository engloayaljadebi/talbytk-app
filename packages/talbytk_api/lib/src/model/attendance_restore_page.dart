//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:talbytk_api/src/model/attendance_history_record.dart';
import 'package:talbytk_api/src/model/attendance_restore_event.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_restore_page.g.dart';

/// AttendanceRestorePage
///
/// Properties:
/// * [schemaVersion] 
/// * [complete] 
/// * [businessId] 
/// * [ownerUserId] 
/// * [generatedAt] 
/// * [fromWorkDate] 
/// * [toWorkDate] 
/// * [pageSize] 
/// * [hasMore] 
/// * [nextCursor] 
/// * [events] 
/// * [records] 
@BuiltValue()
abstract class AttendanceRestorePage implements Built<AttendanceRestorePage, AttendanceRestorePageBuilder> {
  @BuiltValueField(wireName: r'schema_version')
  AttendanceRestorePageSchemaVersionEnum get schemaVersion;
  // enum schemaVersionEnum {  1,  };

  @BuiltValueField(wireName: r'complete')
  bool get complete;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'owner_user_id')
  String get ownerUserId;

  @BuiltValueField(wireName: r'generated_at')
  String get generatedAt;

  @BuiltValueField(wireName: r'from_work_date')
  String? get fromWorkDate;

  @BuiltValueField(wireName: r'to_work_date')
  String? get toWorkDate;

  @BuiltValueField(wireName: r'page_size')
  int get pageSize;

  @BuiltValueField(wireName: r'has_more')
  bool get hasMore;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  @BuiltValueField(wireName: r'events')
  BuiltList<AttendanceRestoreEvent> get events;

  @BuiltValueField(wireName: r'records')
  BuiltList<AttendanceHistoryRecord> get records;

  AttendanceRestorePage._();

  factory AttendanceRestorePage([void updates(AttendanceRestorePageBuilder b)]) = _$AttendanceRestorePage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceRestorePageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceRestorePage> get serializer => _$AttendanceRestorePageSerializer();
}

class _$AttendanceRestorePageSerializer implements PrimitiveSerializer<AttendanceRestorePage> {
  @override
  final Iterable<Type> types = const [AttendanceRestorePage, _$AttendanceRestorePage];

  @override
  final String wireName = r'AttendanceRestorePage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceRestorePage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'schema_version';
    yield serializers.serialize(
      object.schemaVersion,
      specifiedType: const FullType(AttendanceRestorePageSchemaVersionEnum),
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
    yield r'from_work_date';
    yield object.fromWorkDate == null ? null : serializers.serialize(
      object.fromWorkDate,
      specifiedType: const FullType.nullable(String),
    );
    yield r'to_work_date';
    yield object.toWorkDate == null ? null : serializers.serialize(
      object.toWorkDate,
      specifiedType: const FullType.nullable(String),
    );
    yield r'page_size';
    yield serializers.serialize(
      object.pageSize,
      specifiedType: const FullType(int),
    );
    yield r'has_more';
    yield serializers.serialize(
      object.hasMore,
      specifiedType: const FullType(bool),
    );
    yield r'next_cursor';
    yield object.nextCursor == null ? null : serializers.serialize(
      object.nextCursor,
      specifiedType: const FullType.nullable(String),
    );
    yield r'events';
    yield serializers.serialize(
      object.events,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceRestoreEvent)]),
    );
    yield r'records';
    yield serializers.serialize(
      object.records,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryRecord)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceRestorePage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceRestorePageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'schema_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceRestorePageSchemaVersionEnum),
          ) as AttendanceRestorePageSchemaVersionEnum;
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
        case r'from_work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.fromWorkDate = valueDes;
          break;
        case r'to_work_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.toWorkDate = valueDes;
          break;
        case r'page_size':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pageSize = valueDes;
          break;
        case r'has_more':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasMore = valueDes;
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        case r'events':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceRestoreEvent)]),
          ) as BuiltList<AttendanceRestoreEvent>;
          result.events.replace(valueDes);
          break;
        case r'records':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceHistoryRecord)]),
          ) as BuiltList<AttendanceHistoryRecord>;
          result.records.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceRestorePage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceRestorePageBuilder();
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

class AttendanceRestorePageSchemaVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceRestorePageSchemaVersionEnum number1 = _$attendanceRestorePageSchemaVersionEnum_number1;

  static Serializer<AttendanceRestorePageSchemaVersionEnum> get serializer => _$attendanceRestorePageSchemaVersionEnumSerializer;

  const AttendanceRestorePageSchemaVersionEnum._(String name): super(name);

  static BuiltSet<AttendanceRestorePageSchemaVersionEnum> get values => _$attendanceRestorePageSchemaVersionEnumValues;
  static AttendanceRestorePageSchemaVersionEnum valueOf(String name) => _$attendanceRestorePageSchemaVersionEnumValueOf(name);
}

