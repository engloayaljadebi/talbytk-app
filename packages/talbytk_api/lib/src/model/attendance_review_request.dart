//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_review_request.g.dart';

/// AttendanceReviewRequest
///
/// Properties:
/// * [event] 
/// * [decision] 
/// * [expectedVersion] 
/// * [reason] 
/// * [officialAt] 
@BuiltValue()
abstract class AttendanceReviewRequest implements Built<AttendanceReviewRequest, AttendanceReviewRequestBuilder> {
  @BuiltValueField(wireName: r'event')
  AttendanceReviewRequestEventEnum get event;
  // enum eventEnum {  check_in,  check_out,  };

  @BuiltValueField(wireName: r'decision')
  AttendanceReviewRequestDecisionEnum get decision;
  // enum decisionEnum {  approve,  reject,  correct,  };

  @BuiltValueField(wireName: r'expected_version')
  int get expectedVersion;

  @BuiltValueField(wireName: r'reason')
  String? get reason;

  @BuiltValueField(wireName: r'official_at')
  String? get officialAt;

  AttendanceReviewRequest._();

  factory AttendanceReviewRequest([void updates(AttendanceReviewRequestBuilder b)]) = _$AttendanceReviewRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceReviewRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceReviewRequest> get serializer => _$AttendanceReviewRequestSerializer();
}

class _$AttendanceReviewRequestSerializer implements PrimitiveSerializer<AttendanceReviewRequest> {
  @override
  final Iterable<Type> types = const [AttendanceReviewRequest, _$AttendanceReviewRequest];

  @override
  final String wireName = r'AttendanceReviewRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceReviewRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'event';
    yield serializers.serialize(
      object.event,
      specifiedType: const FullType(AttendanceReviewRequestEventEnum),
    );
    yield r'decision';
    yield serializers.serialize(
      object.decision,
      specifiedType: const FullType(AttendanceReviewRequestDecisionEnum),
    );
    yield r'expected_version';
    yield serializers.serialize(
      object.expectedVersion,
      specifiedType: const FullType(int),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.officialAt != null) {
      yield r'official_at';
      yield serializers.serialize(
        object.officialAt,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendanceReviewRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceReviewRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'event':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceReviewRequestEventEnum),
          ) as AttendanceReviewRequestEventEnum;
          result.event = valueDes;
          break;
        case r'decision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceReviewRequestDecisionEnum),
          ) as AttendanceReviewRequestDecisionEnum;
          result.decision = valueDes;
          break;
        case r'expected_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expectedVersion = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        case r'official_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.officialAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendanceReviewRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceReviewRequestBuilder();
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

class AttendanceReviewRequestEventEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'check_in')
  static const AttendanceReviewRequestEventEnum checkIn = _$attendanceReviewRequestEventEnum_checkIn;
  @BuiltValueEnumConst(wireName: r'check_out')
  static const AttendanceReviewRequestEventEnum checkOut = _$attendanceReviewRequestEventEnum_checkOut;

  static Serializer<AttendanceReviewRequestEventEnum> get serializer => _$attendanceReviewRequestEventEnumSerializer;

  const AttendanceReviewRequestEventEnum._(String name): super(name);

  static BuiltSet<AttendanceReviewRequestEventEnum> get values => _$attendanceReviewRequestEventEnumValues;
  static AttendanceReviewRequestEventEnum valueOf(String name) => _$attendanceReviewRequestEventEnumValueOf(name);
}

class AttendanceReviewRequestDecisionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'approve')
  static const AttendanceReviewRequestDecisionEnum approve = _$attendanceReviewRequestDecisionEnum_approve;
  @BuiltValueEnumConst(wireName: r'reject')
  static const AttendanceReviewRequestDecisionEnum reject = _$attendanceReviewRequestDecisionEnum_reject;
  @BuiltValueEnumConst(wireName: r'correct')
  static const AttendanceReviewRequestDecisionEnum correct = _$attendanceReviewRequestDecisionEnum_correct;

  static Serializer<AttendanceReviewRequestDecisionEnum> get serializer => _$attendanceReviewRequestDecisionEnumSerializer;

  const AttendanceReviewRequestDecisionEnum._(String name): super(name);

  static BuiltSet<AttendanceReviewRequestDecisionEnum> get values => _$attendanceReviewRequestDecisionEnumValues;
  static AttendanceReviewRequestDecisionEnum valueOf(String name) => _$attendanceReviewRequestDecisionEnumValueOf(name);
}

