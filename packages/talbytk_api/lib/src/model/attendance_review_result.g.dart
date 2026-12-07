// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_review_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceReviewResultCheckInApprovalStatusEnum
    _$attendanceReviewResultCheckInApprovalStatusEnum_pending =
    const AttendanceReviewResultCheckInApprovalStatusEnum._('pending');
const AttendanceReviewResultCheckInApprovalStatusEnum
    _$attendanceReviewResultCheckInApprovalStatusEnum_approved =
    const AttendanceReviewResultCheckInApprovalStatusEnum._('approved');
const AttendanceReviewResultCheckInApprovalStatusEnum
    _$attendanceReviewResultCheckInApprovalStatusEnum_rejected =
    const AttendanceReviewResultCheckInApprovalStatusEnum._('rejected');

AttendanceReviewResultCheckInApprovalStatusEnum
    _$attendanceReviewResultCheckInApprovalStatusEnumValueOf(String name) {
  switch (name) {
    case 'pending':
      return _$attendanceReviewResultCheckInApprovalStatusEnum_pending;
    case 'approved':
      return _$attendanceReviewResultCheckInApprovalStatusEnum_approved;
    case 'rejected':
      return _$attendanceReviewResultCheckInApprovalStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceReviewResultCheckInApprovalStatusEnum>
    _$attendanceReviewResultCheckInApprovalStatusEnumValues = BuiltSet<
        AttendanceReviewResultCheckInApprovalStatusEnum>(const <AttendanceReviewResultCheckInApprovalStatusEnum>[
  _$attendanceReviewResultCheckInApprovalStatusEnum_pending,
  _$attendanceReviewResultCheckInApprovalStatusEnum_approved,
  _$attendanceReviewResultCheckInApprovalStatusEnum_rejected,
]);

const AttendanceReviewResultCheckOutApprovalStatusEnum
    _$attendanceReviewResultCheckOutApprovalStatusEnum_pending =
    const AttendanceReviewResultCheckOutApprovalStatusEnum._('pending');
const AttendanceReviewResultCheckOutApprovalStatusEnum
    _$attendanceReviewResultCheckOutApprovalStatusEnum_approved =
    const AttendanceReviewResultCheckOutApprovalStatusEnum._('approved');
const AttendanceReviewResultCheckOutApprovalStatusEnum
    _$attendanceReviewResultCheckOutApprovalStatusEnum_rejected =
    const AttendanceReviewResultCheckOutApprovalStatusEnum._('rejected');

AttendanceReviewResultCheckOutApprovalStatusEnum
    _$attendanceReviewResultCheckOutApprovalStatusEnumValueOf(String name) {
  switch (name) {
    case 'pending':
      return _$attendanceReviewResultCheckOutApprovalStatusEnum_pending;
    case 'approved':
      return _$attendanceReviewResultCheckOutApprovalStatusEnum_approved;
    case 'rejected':
      return _$attendanceReviewResultCheckOutApprovalStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceReviewResultCheckOutApprovalStatusEnum>
    _$attendanceReviewResultCheckOutApprovalStatusEnumValues = BuiltSet<
        AttendanceReviewResultCheckOutApprovalStatusEnum>(const <AttendanceReviewResultCheckOutApprovalStatusEnum>[
  _$attendanceReviewResultCheckOutApprovalStatusEnum_pending,
  _$attendanceReviewResultCheckOutApprovalStatusEnum_approved,
  _$attendanceReviewResultCheckOutApprovalStatusEnum_rejected,
]);

Serializer<AttendanceReviewResultCheckInApprovalStatusEnum>
    _$attendanceReviewResultCheckInApprovalStatusEnumSerializer =
    _$AttendanceReviewResultCheckInApprovalStatusEnumSerializer();
Serializer<AttendanceReviewResultCheckOutApprovalStatusEnum>
    _$attendanceReviewResultCheckOutApprovalStatusEnumSerializer =
    _$AttendanceReviewResultCheckOutApprovalStatusEnumSerializer();

class _$AttendanceReviewResultCheckInApprovalStatusEnumSerializer
    implements
        PrimitiveSerializer<AttendanceReviewResultCheckInApprovalStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceReviewResultCheckInApprovalStatusEnum
  ];
  @override
  final String wireName = 'AttendanceReviewResultCheckInApprovalStatusEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceReviewResultCheckInApprovalStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceReviewResultCheckInApprovalStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceReviewResultCheckInApprovalStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceReviewResultCheckOutApprovalStatusEnumSerializer
    implements
        PrimitiveSerializer<AttendanceReviewResultCheckOutApprovalStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceReviewResultCheckOutApprovalStatusEnum
  ];
  @override
  final String wireName = 'AttendanceReviewResultCheckOutApprovalStatusEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceReviewResultCheckOutApprovalStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceReviewResultCheckOutApprovalStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceReviewResultCheckOutApprovalStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceReviewResult extends AttendanceReviewResult {
  @override
  final String serverAttendanceId;
  @override
  final int version;
  @override
  final AttendanceReviewResultCheckInApprovalStatusEnum checkInApprovalStatus;
  @override
  final AttendanceReviewResultCheckOutApprovalStatusEnum checkOutApprovalStatus;
  @override
  final bool requiresReview;

  factory _$AttendanceReviewResult(
          [void Function(AttendanceReviewResultBuilder)? updates]) =>
      (AttendanceReviewResultBuilder()..update(updates))._build();

  _$AttendanceReviewResult._(
      {required this.serverAttendanceId,
      required this.version,
      required this.checkInApprovalStatus,
      required this.checkOutApprovalStatus,
      required this.requiresReview})
      : super._();
  @override
  AttendanceReviewResult rebuild(
          void Function(AttendanceReviewResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceReviewResultBuilder toBuilder() =>
      AttendanceReviewResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceReviewResult &&
        serverAttendanceId == other.serverAttendanceId &&
        version == other.version &&
        checkInApprovalStatus == other.checkInApprovalStatus &&
        checkOutApprovalStatus == other.checkOutApprovalStatus &&
        requiresReview == other.requiresReview;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, serverAttendanceId.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, checkInApprovalStatus.hashCode);
    _$hash = $jc(_$hash, checkOutApprovalStatus.hashCode);
    _$hash = $jc(_$hash, requiresReview.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceReviewResult')
          ..add('serverAttendanceId', serverAttendanceId)
          ..add('version', version)
          ..add('checkInApprovalStatus', checkInApprovalStatus)
          ..add('checkOutApprovalStatus', checkOutApprovalStatus)
          ..add('requiresReview', requiresReview))
        .toString();
  }
}

class AttendanceReviewResultBuilder
    implements Builder<AttendanceReviewResult, AttendanceReviewResultBuilder> {
  _$AttendanceReviewResult? _$v;

  String? _serverAttendanceId;
  String? get serverAttendanceId => _$this._serverAttendanceId;
  set serverAttendanceId(String? serverAttendanceId) =>
      _$this._serverAttendanceId = serverAttendanceId;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  AttendanceReviewResultCheckInApprovalStatusEnum? _checkInApprovalStatus;
  AttendanceReviewResultCheckInApprovalStatusEnum? get checkInApprovalStatus =>
      _$this._checkInApprovalStatus;
  set checkInApprovalStatus(
          AttendanceReviewResultCheckInApprovalStatusEnum?
              checkInApprovalStatus) =>
      _$this._checkInApprovalStatus = checkInApprovalStatus;

  AttendanceReviewResultCheckOutApprovalStatusEnum? _checkOutApprovalStatus;
  AttendanceReviewResultCheckOutApprovalStatusEnum?
      get checkOutApprovalStatus => _$this._checkOutApprovalStatus;
  set checkOutApprovalStatus(
          AttendanceReviewResultCheckOutApprovalStatusEnum?
              checkOutApprovalStatus) =>
      _$this._checkOutApprovalStatus = checkOutApprovalStatus;

  bool? _requiresReview;
  bool? get requiresReview => _$this._requiresReview;
  set requiresReview(bool? requiresReview) =>
      _$this._requiresReview = requiresReview;

  AttendanceReviewResultBuilder() {
    AttendanceReviewResult._defaults(this);
  }

  AttendanceReviewResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _serverAttendanceId = $v.serverAttendanceId;
      _version = $v.version;
      _checkInApprovalStatus = $v.checkInApprovalStatus;
      _checkOutApprovalStatus = $v.checkOutApprovalStatus;
      _requiresReview = $v.requiresReview;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceReviewResult other) {
    _$v = other as _$AttendanceReviewResult;
  }

  @override
  void update(void Function(AttendanceReviewResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceReviewResult build() => _build();

  _$AttendanceReviewResult _build() {
    final _$result = _$v ??
        _$AttendanceReviewResult._(
          serverAttendanceId: BuiltValueNullFieldError.checkNotNull(
              serverAttendanceId,
              r'AttendanceReviewResult',
              'serverAttendanceId'),
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AttendanceReviewResult', 'version'),
          checkInApprovalStatus: BuiltValueNullFieldError.checkNotNull(
              checkInApprovalStatus,
              r'AttendanceReviewResult',
              'checkInApprovalStatus'),
          checkOutApprovalStatus: BuiltValueNullFieldError.checkNotNull(
              checkOutApprovalStatus,
              r'AttendanceReviewResult',
              'checkOutApprovalStatus'),
          requiresReview: BuiltValueNullFieldError.checkNotNull(
              requiresReview, r'AttendanceReviewResult', 'requiresReview'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
