// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_review_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceReviewRequestEventEnum
    _$attendanceReviewRequestEventEnum_checkIn =
    const AttendanceReviewRequestEventEnum._('checkIn');
const AttendanceReviewRequestEventEnum
    _$attendanceReviewRequestEventEnum_checkOut =
    const AttendanceReviewRequestEventEnum._('checkOut');

AttendanceReviewRequestEventEnum _$attendanceReviewRequestEventEnumValueOf(
    String name) {
  switch (name) {
    case 'checkIn':
      return _$attendanceReviewRequestEventEnum_checkIn;
    case 'checkOut':
      return _$attendanceReviewRequestEventEnum_checkOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceReviewRequestEventEnum>
    _$attendanceReviewRequestEventEnumValues = BuiltSet<
        AttendanceReviewRequestEventEnum>(const <AttendanceReviewRequestEventEnum>[
  _$attendanceReviewRequestEventEnum_checkIn,
  _$attendanceReviewRequestEventEnum_checkOut,
]);

const AttendanceReviewRequestDecisionEnum
    _$attendanceReviewRequestDecisionEnum_approve =
    const AttendanceReviewRequestDecisionEnum._('approve');
const AttendanceReviewRequestDecisionEnum
    _$attendanceReviewRequestDecisionEnum_reject =
    const AttendanceReviewRequestDecisionEnum._('reject');
const AttendanceReviewRequestDecisionEnum
    _$attendanceReviewRequestDecisionEnum_correct =
    const AttendanceReviewRequestDecisionEnum._('correct');

AttendanceReviewRequestDecisionEnum
    _$attendanceReviewRequestDecisionEnumValueOf(String name) {
  switch (name) {
    case 'approve':
      return _$attendanceReviewRequestDecisionEnum_approve;
    case 'reject':
      return _$attendanceReviewRequestDecisionEnum_reject;
    case 'correct':
      return _$attendanceReviewRequestDecisionEnum_correct;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceReviewRequestDecisionEnum>
    _$attendanceReviewRequestDecisionEnumValues = BuiltSet<
        AttendanceReviewRequestDecisionEnum>(const <AttendanceReviewRequestDecisionEnum>[
  _$attendanceReviewRequestDecisionEnum_approve,
  _$attendanceReviewRequestDecisionEnum_reject,
  _$attendanceReviewRequestDecisionEnum_correct,
]);

Serializer<AttendanceReviewRequestEventEnum>
    _$attendanceReviewRequestEventEnumSerializer =
    _$AttendanceReviewRequestEventEnumSerializer();
Serializer<AttendanceReviewRequestDecisionEnum>
    _$attendanceReviewRequestDecisionEnumSerializer =
    _$AttendanceReviewRequestDecisionEnumSerializer();

class _$AttendanceReviewRequestEventEnumSerializer
    implements PrimitiveSerializer<AttendanceReviewRequestEventEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'checkIn': 'check_in',
    'checkOut': 'check_out',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'check_in': 'checkIn',
    'check_out': 'checkOut',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceReviewRequestEventEnum];
  @override
  final String wireName = 'AttendanceReviewRequestEventEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceReviewRequestEventEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceReviewRequestEventEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceReviewRequestEventEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceReviewRequestDecisionEnumSerializer
    implements PrimitiveSerializer<AttendanceReviewRequestDecisionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'approve': 'approve',
    'reject': 'reject',
    'correct': 'correct',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'approve': 'approve',
    'reject': 'reject',
    'correct': 'correct',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceReviewRequestDecisionEnum
  ];
  @override
  final String wireName = 'AttendanceReviewRequestDecisionEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceReviewRequestDecisionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceReviewRequestDecisionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceReviewRequestDecisionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceReviewRequest extends AttendanceReviewRequest {
  @override
  final AttendanceReviewRequestEventEnum event;
  @override
  final AttendanceReviewRequestDecisionEnum decision;
  @override
  final int expectedVersion;
  @override
  final String? reason;
  @override
  final String? officialAt;

  factory _$AttendanceReviewRequest(
          [void Function(AttendanceReviewRequestBuilder)? updates]) =>
      (AttendanceReviewRequestBuilder()..update(updates))._build();

  _$AttendanceReviewRequest._(
      {required this.event,
      required this.decision,
      required this.expectedVersion,
      this.reason,
      this.officialAt})
      : super._();
  @override
  AttendanceReviewRequest rebuild(
          void Function(AttendanceReviewRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceReviewRequestBuilder toBuilder() =>
      AttendanceReviewRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceReviewRequest &&
        event == other.event &&
        decision == other.decision &&
        expectedVersion == other.expectedVersion &&
        reason == other.reason &&
        officialAt == other.officialAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, event.hashCode);
    _$hash = $jc(_$hash, decision.hashCode);
    _$hash = $jc(_$hash, expectedVersion.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, officialAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceReviewRequest')
          ..add('event', event)
          ..add('decision', decision)
          ..add('expectedVersion', expectedVersion)
          ..add('reason', reason)
          ..add('officialAt', officialAt))
        .toString();
  }
}

class AttendanceReviewRequestBuilder
    implements
        Builder<AttendanceReviewRequest, AttendanceReviewRequestBuilder> {
  _$AttendanceReviewRequest? _$v;

  AttendanceReviewRequestEventEnum? _event;
  AttendanceReviewRequestEventEnum? get event => _$this._event;
  set event(AttendanceReviewRequestEventEnum? event) => _$this._event = event;

  AttendanceReviewRequestDecisionEnum? _decision;
  AttendanceReviewRequestDecisionEnum? get decision => _$this._decision;
  set decision(AttendanceReviewRequestDecisionEnum? decision) =>
      _$this._decision = decision;

  int? _expectedVersion;
  int? get expectedVersion => _$this._expectedVersion;
  set expectedVersion(int? expectedVersion) =>
      _$this._expectedVersion = expectedVersion;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  String? _officialAt;
  String? get officialAt => _$this._officialAt;
  set officialAt(String? officialAt) => _$this._officialAt = officialAt;

  AttendanceReviewRequestBuilder() {
    AttendanceReviewRequest._defaults(this);
  }

  AttendanceReviewRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _event = $v.event;
      _decision = $v.decision;
      _expectedVersion = $v.expectedVersion;
      _reason = $v.reason;
      _officialAt = $v.officialAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceReviewRequest other) {
    _$v = other as _$AttendanceReviewRequest;
  }

  @override
  void update(void Function(AttendanceReviewRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceReviewRequest build() => _build();

  _$AttendanceReviewRequest _build() {
    final _$result = _$v ??
        _$AttendanceReviewRequest._(
          event: BuiltValueNullFieldError.checkNotNull(
              event, r'AttendanceReviewRequest', 'event'),
          decision: BuiltValueNullFieldError.checkNotNull(
              decision, r'AttendanceReviewRequest', 'decision'),
          expectedVersion: BuiltValueNullFieldError.checkNotNull(
              expectedVersion, r'AttendanceReviewRequest', 'expectedVersion'),
          reason: reason,
          officialAt: officialAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
