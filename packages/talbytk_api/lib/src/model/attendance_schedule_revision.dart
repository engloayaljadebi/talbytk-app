//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_schedule_revision.g.dart';

/// AttendanceScheduleRevision
///
/// Properties:
/// * [id] 
/// * [version] 
/// * [previousId] 
/// * [previousVersion] 
@BuiltValue()
abstract class AttendanceScheduleRevision implements Built<AttendanceScheduleRevision, AttendanceScheduleRevisionBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'version')
  AttendanceScheduleRevisionVersionEnum get version;
  // enum versionEnum {  1,  };

  @BuiltValueField(wireName: r'previous_id')
  String get previousId;

  @BuiltValueField(wireName: r'previous_version')
  int get previousVersion;

  AttendanceScheduleRevision._();

  factory AttendanceScheduleRevision([void updates(AttendanceScheduleRevisionBuilder b)]) = _$AttendanceScheduleRevision;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceScheduleRevisionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceScheduleRevision> get serializer => _$AttendanceScheduleRevisionSerializer();
}

class _$AttendanceScheduleRevisionSerializer implements PrimitiveSerializer<AttendanceScheduleRevision> {
  @override
  final Iterable<Type> types = const [AttendanceScheduleRevision, _$AttendanceScheduleRevision];

  @override
  final String wireName = r'AttendanceScheduleRevision';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceScheduleRevision object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(AttendanceScheduleRevisionVersionEnum),
    );
    yield r'previous_id';
    yield serializers.serialize(
      object.previousId,
      specifiedType: const FullType(String),
    );
    yield r'previous_version';
    yield serializers.serialize(
      object.previousVersion,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceScheduleRevision object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceScheduleRevisionBuilder result,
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
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceScheduleRevisionVersionEnum),
          ) as AttendanceScheduleRevisionVersionEnum;
          result.version = valueDes;
          break;
        case r'previous_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.previousId = valueDes;
          break;
        case r'previous_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.previousVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceScheduleRevision deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceScheduleRevisionBuilder();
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

class AttendanceScheduleRevisionVersionEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendanceScheduleRevisionVersionEnum number1 = _$attendanceScheduleRevisionVersionEnum_number1;

  static Serializer<AttendanceScheduleRevisionVersionEnum> get serializer => _$attendanceScheduleRevisionVersionEnumSerializer;

  const AttendanceScheduleRevisionVersionEnum._(String name): super(name);

  static BuiltSet<AttendanceScheduleRevisionVersionEnum> get values => _$attendanceScheduleRevisionVersionEnumValues;
  static AttendanceScheduleRevisionVersionEnum valueOf(String name) => _$attendanceScheduleRevisionVersionEnumValueOf(name);
}

