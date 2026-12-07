//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_leave_cancel_request.g.dart';

/// AttendanceLeaveCancelRequest
///
/// Properties:
/// * [expectedVersion] 
@BuiltValue()
abstract class AttendanceLeaveCancelRequest implements Built<AttendanceLeaveCancelRequest, AttendanceLeaveCancelRequestBuilder> {
  @BuiltValueField(wireName: r'expected_version')
  int get expectedVersion;

  AttendanceLeaveCancelRequest._();

  factory AttendanceLeaveCancelRequest([void updates(AttendanceLeaveCancelRequestBuilder b)]) = _$AttendanceLeaveCancelRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceLeaveCancelRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceLeaveCancelRequest> get serializer => _$AttendanceLeaveCancelRequestSerializer();
}

class _$AttendanceLeaveCancelRequestSerializer implements PrimitiveSerializer<AttendanceLeaveCancelRequest> {
  @override
  final Iterable<Type> types = const [AttendanceLeaveCancelRequest, _$AttendanceLeaveCancelRequest];

  @override
  final String wireName = r'AttendanceLeaveCancelRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceLeaveCancelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expected_version';
    yield serializers.serialize(
      object.expectedVersion,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceLeaveCancelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceLeaveCancelRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expected_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expectedVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceLeaveCancelRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceLeaveCancelRequestBuilder();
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

