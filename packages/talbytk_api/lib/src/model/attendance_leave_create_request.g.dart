// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_leave_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceLeaveCreateRequestTypeEnum
    _$attendanceLeaveCreateRequestTypeEnum_annual =
    const AttendanceLeaveCreateRequestTypeEnum._('annual');
const AttendanceLeaveCreateRequestTypeEnum
    _$attendanceLeaveCreateRequestTypeEnum_sick =
    const AttendanceLeaveCreateRequestTypeEnum._('sick');
const AttendanceLeaveCreateRequestTypeEnum
    _$attendanceLeaveCreateRequestTypeEnum_unpaid =
    const AttendanceLeaveCreateRequestTypeEnum._('unpaid');
const AttendanceLeaveCreateRequestTypeEnum
    _$attendanceLeaveCreateRequestTypeEnum_other =
    const AttendanceLeaveCreateRequestTypeEnum._('other');

AttendanceLeaveCreateRequestTypeEnum
    _$attendanceLeaveCreateRequestTypeEnumValueOf(String name) {
  switch (name) {
    case 'annual':
      return _$attendanceLeaveCreateRequestTypeEnum_annual;
    case 'sick':
      return _$attendanceLeaveCreateRequestTypeEnum_sick;
    case 'unpaid':
      return _$attendanceLeaveCreateRequestTypeEnum_unpaid;
    case 'other':
      return _$attendanceLeaveCreateRequestTypeEnum_other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceLeaveCreateRequestTypeEnum>
    _$attendanceLeaveCreateRequestTypeEnumValues = BuiltSet<
        AttendanceLeaveCreateRequestTypeEnum>(const <AttendanceLeaveCreateRequestTypeEnum>[
  _$attendanceLeaveCreateRequestTypeEnum_annual,
  _$attendanceLeaveCreateRequestTypeEnum_sick,
  _$attendanceLeaveCreateRequestTypeEnum_unpaid,
  _$attendanceLeaveCreateRequestTypeEnum_other,
]);

Serializer<AttendanceLeaveCreateRequestTypeEnum>
    _$attendanceLeaveCreateRequestTypeEnumSerializer =
    _$AttendanceLeaveCreateRequestTypeEnumSerializer();

class _$AttendanceLeaveCreateRequestTypeEnumSerializer
    implements PrimitiveSerializer<AttendanceLeaveCreateRequestTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'annual': 'annual',
    'sick': 'sick',
    'unpaid': 'unpaid',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'annual': 'annual',
    'sick': 'sick',
    'unpaid': 'unpaid',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceLeaveCreateRequestTypeEnum
  ];
  @override
  final String wireName = 'AttendanceLeaveCreateRequestTypeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceLeaveCreateRequestTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceLeaveCreateRequestTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceLeaveCreateRequestTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceLeaveCreateRequest extends AttendanceLeaveCreateRequest {
  @override
  final AttendanceLeaveCreateRequestTypeEnum type;
  @override
  final String startsOn;
  @override
  final String endsOn;
  @override
  final String? reason;

  factory _$AttendanceLeaveCreateRequest(
          [void Function(AttendanceLeaveCreateRequestBuilder)? updates]) =>
      (AttendanceLeaveCreateRequestBuilder()..update(updates))._build();

  _$AttendanceLeaveCreateRequest._(
      {required this.type,
      required this.startsOn,
      required this.endsOn,
      this.reason})
      : super._();
  @override
  AttendanceLeaveCreateRequest rebuild(
          void Function(AttendanceLeaveCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceLeaveCreateRequestBuilder toBuilder() =>
      AttendanceLeaveCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceLeaveCreateRequest &&
        type == other.type &&
        startsOn == other.startsOn &&
        endsOn == other.endsOn &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, startsOn.hashCode);
    _$hash = $jc(_$hash, endsOn.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceLeaveCreateRequest')
          ..add('type', type)
          ..add('startsOn', startsOn)
          ..add('endsOn', endsOn)
          ..add('reason', reason))
        .toString();
  }
}

class AttendanceLeaveCreateRequestBuilder
    implements
        Builder<AttendanceLeaveCreateRequest,
            AttendanceLeaveCreateRequestBuilder> {
  _$AttendanceLeaveCreateRequest? _$v;

  AttendanceLeaveCreateRequestTypeEnum? _type;
  AttendanceLeaveCreateRequestTypeEnum? get type => _$this._type;
  set type(AttendanceLeaveCreateRequestTypeEnum? type) => _$this._type = type;

  String? _startsOn;
  String? get startsOn => _$this._startsOn;
  set startsOn(String? startsOn) => _$this._startsOn = startsOn;

  String? _endsOn;
  String? get endsOn => _$this._endsOn;
  set endsOn(String? endsOn) => _$this._endsOn = endsOn;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  AttendanceLeaveCreateRequestBuilder() {
    AttendanceLeaveCreateRequest._defaults(this);
  }

  AttendanceLeaveCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _startsOn = $v.startsOn;
      _endsOn = $v.endsOn;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceLeaveCreateRequest other) {
    _$v = other as _$AttendanceLeaveCreateRequest;
  }

  @override
  void update(void Function(AttendanceLeaveCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceLeaveCreateRequest build() => _build();

  _$AttendanceLeaveCreateRequest _build() {
    final _$result = _$v ??
        _$AttendanceLeaveCreateRequest._(
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'AttendanceLeaveCreateRequest', 'type'),
          startsOn: BuiltValueNullFieldError.checkNotNull(
              startsOn, r'AttendanceLeaveCreateRequest', 'startsOn'),
          endsOn: BuiltValueNullFieldError.checkNotNull(
              endsOn, r'AttendanceLeaveCreateRequest', 'endsOn'),
          reason: reason,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
