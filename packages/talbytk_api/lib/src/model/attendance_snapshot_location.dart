//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_snapshot_location.g.dart';

/// AttendanceSnapshotLocation
///
/// Properties:
/// * [id] 
/// * [businessId] 
/// * [name] 
/// * [timezone] 
@BuiltValue()
abstract class AttendanceSnapshotLocation implements Built<AttendanceSnapshotLocation, AttendanceSnapshotLocationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  AttendanceSnapshotLocation._();

  factory AttendanceSnapshotLocation([void updates(AttendanceSnapshotLocationBuilder b)]) = _$AttendanceSnapshotLocation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceSnapshotLocationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceSnapshotLocation> get serializer => _$AttendanceSnapshotLocationSerializer();
}

class _$AttendanceSnapshotLocationSerializer implements PrimitiveSerializer<AttendanceSnapshotLocation> {
  @override
  final Iterable<Type> types = const [AttendanceSnapshotLocation, _$AttendanceSnapshotLocation];

  @override
  final String wireName = r'AttendanceSnapshotLocation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceSnapshotLocation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceSnapshotLocation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceSnapshotLocationBuilder result,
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
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceSnapshotLocation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceSnapshotLocationBuilder();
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

