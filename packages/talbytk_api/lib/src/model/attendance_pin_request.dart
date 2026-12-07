//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_request.g.dart';

/// AttendancePinRequest
///
/// Properties:
/// * [pin] 
@BuiltValue()
abstract class AttendancePinRequest implements Built<AttendancePinRequest, AttendancePinRequestBuilder> {
  @BuiltValueField(wireName: r'pin')
  String get pin;

  AttendancePinRequest._();

  factory AttendancePinRequest([void updates(AttendancePinRequestBuilder b)]) = _$AttendancePinRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinRequest> get serializer => _$AttendancePinRequestSerializer();
}

class _$AttendancePinRequestSerializer implements PrimitiveSerializer<AttendancePinRequest> {
  @override
  final Iterable<Type> types = const [AttendancePinRequest, _$AttendancePinRequest];

  @override
  final String wireName = r'AttendancePinRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'pin';
    yield serializers.serialize(
      object.pin,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'pin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pin = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendancePinRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinRequestBuilder();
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

