//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_review_result.g.dart';

/// AttendanceReviewResult
///
/// Properties:
/// * [serverAttendanceId] 
/// * [version] 
/// * [checkInApprovalStatus] 
/// * [checkOutApprovalStatus] 
/// * [requiresReview] 
@BuiltValue()
abstract class AttendanceReviewResult implements Built<AttendanceReviewResult, AttendanceReviewResultBuilder> {
  @BuiltValueField(wireName: r'server_attendance_id')
  String get serverAttendanceId;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'check_in_approval_status')
  AttendanceReviewResultCheckInApprovalStatusEnum get checkInApprovalStatus;
  // enum checkInApprovalStatusEnum {  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'check_out_approval_status')
  AttendanceReviewResultCheckOutApprovalStatusEnum get checkOutApprovalStatus;
  // enum checkOutApprovalStatusEnum {  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'requires_review')
  bool get requiresReview;

  AttendanceReviewResult._();

  factory AttendanceReviewResult([void updates(AttendanceReviewResultBuilder b)]) = _$AttendanceReviewResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceReviewResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceReviewResult> get serializer => _$AttendanceReviewResultSerializer();
}

class _$AttendanceReviewResultSerializer implements PrimitiveSerializer<AttendanceReviewResult> {
  @override
  final Iterable<Type> types = const [AttendanceReviewResult, _$AttendanceReviewResult];

  @override
  final String wireName = r'AttendanceReviewResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceReviewResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'server_attendance_id';
    yield serializers.serialize(
      object.serverAttendanceId,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'check_in_approval_status';
    yield serializers.serialize(
      object.checkInApprovalStatus,
      specifiedType: const FullType(AttendanceReviewResultCheckInApprovalStatusEnum),
    );
    yield r'check_out_approval_status';
    yield serializers.serialize(
      object.checkOutApprovalStatus,
      specifiedType: const FullType(AttendanceReviewResultCheckOutApprovalStatusEnum),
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
    AttendanceReviewResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceReviewResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'server_attendance_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serverAttendanceId = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'check_in_approval_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceReviewResultCheckInApprovalStatusEnum),
          ) as AttendanceReviewResultCheckInApprovalStatusEnum;
          result.checkInApprovalStatus = valueDes;
          break;
        case r'check_out_approval_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceReviewResultCheckOutApprovalStatusEnum),
          ) as AttendanceReviewResultCheckOutApprovalStatusEnum;
          result.checkOutApprovalStatus = valueDes;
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
  AttendanceReviewResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceReviewResultBuilder();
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

class AttendanceReviewResultCheckInApprovalStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const AttendanceReviewResultCheckInApprovalStatusEnum pending = _$attendanceReviewResultCheckInApprovalStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const AttendanceReviewResultCheckInApprovalStatusEnum approved = _$attendanceReviewResultCheckInApprovalStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AttendanceReviewResultCheckInApprovalStatusEnum rejected = _$attendanceReviewResultCheckInApprovalStatusEnum_rejected;

  static Serializer<AttendanceReviewResultCheckInApprovalStatusEnum> get serializer => _$attendanceReviewResultCheckInApprovalStatusEnumSerializer;

  const AttendanceReviewResultCheckInApprovalStatusEnum._(String name): super(name);

  static BuiltSet<AttendanceReviewResultCheckInApprovalStatusEnum> get values => _$attendanceReviewResultCheckInApprovalStatusEnumValues;
  static AttendanceReviewResultCheckInApprovalStatusEnum valueOf(String name) => _$attendanceReviewResultCheckInApprovalStatusEnumValueOf(name);
}

class AttendanceReviewResultCheckOutApprovalStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const AttendanceReviewResultCheckOutApprovalStatusEnum pending = _$attendanceReviewResultCheckOutApprovalStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const AttendanceReviewResultCheckOutApprovalStatusEnum approved = _$attendanceReviewResultCheckOutApprovalStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AttendanceReviewResultCheckOutApprovalStatusEnum rejected = _$attendanceReviewResultCheckOutApprovalStatusEnum_rejected;

  static Serializer<AttendanceReviewResultCheckOutApprovalStatusEnum> get serializer => _$attendanceReviewResultCheckOutApprovalStatusEnumSerializer;

  const AttendanceReviewResultCheckOutApprovalStatusEnum._(String name): super(name);

  static BuiltSet<AttendanceReviewResultCheckOutApprovalStatusEnum> get values => _$attendanceReviewResultCheckOutApprovalStatusEnumValues;
  static AttendanceReviewResultCheckOutApprovalStatusEnum valueOf(String name) => _$attendanceReviewResultCheckOutApprovalStatusEnumValueOf(name);
}

