// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_event_receipt.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventReceiptOperationEnum
    _$attendanceEventReceiptOperationEnum_checkIn =
    const AttendanceEventReceiptOperationEnum._('checkIn');
const AttendanceEventReceiptOperationEnum
    _$attendanceEventReceiptOperationEnum_checkOut =
    const AttendanceEventReceiptOperationEnum._('checkOut');

AttendanceEventReceiptOperationEnum
    _$attendanceEventReceiptOperationEnumValueOf(String name) {
  switch (name) {
    case 'checkIn':
      return _$attendanceEventReceiptOperationEnum_checkIn;
    case 'checkOut':
      return _$attendanceEventReceiptOperationEnum_checkOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventReceiptOperationEnum>
    _$attendanceEventReceiptOperationEnumValues = BuiltSet<
        AttendanceEventReceiptOperationEnum>(const <AttendanceEventReceiptOperationEnum>[
  _$attendanceEventReceiptOperationEnum_checkIn,
  _$attendanceEventReceiptOperationEnum_checkOut,
]);

Serializer<AttendanceEventReceiptOperationEnum>
    _$attendanceEventReceiptOperationEnumSerializer =
    _$AttendanceEventReceiptOperationEnumSerializer();

class _$AttendanceEventReceiptOperationEnumSerializer
    implements PrimitiveSerializer<AttendanceEventReceiptOperationEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'checkIn': 'check_in',
    'checkOut': 'check_out',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'check_in': 'checkIn',
    'check_out': 'checkOut',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventReceiptOperationEnum
  ];
  @override
  final String wireName = 'AttendanceEventReceiptOperationEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceEventReceiptOperationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventReceiptOperationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventReceiptOperationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventReceipt extends AttendanceEventReceipt {
  @override
  final String idempotencyKey;
  @override
  final String clientAttendanceId;
  @override
  final AttendanceEventReceiptOperationEnum operation;
  @override
  final int acceptedVersion;
  @override
  final String acceptedAt;
  @override
  final String serverAttendanceId;
  @override
  final bool replayed;

  factory _$AttendanceEventReceipt(
          [void Function(AttendanceEventReceiptBuilder)? updates]) =>
      (AttendanceEventReceiptBuilder()..update(updates))._build();

  _$AttendanceEventReceipt._(
      {required this.idempotencyKey,
      required this.clientAttendanceId,
      required this.operation,
      required this.acceptedVersion,
      required this.acceptedAt,
      required this.serverAttendanceId,
      required this.replayed})
      : super._();
  @override
  AttendanceEventReceipt rebuild(
          void Function(AttendanceEventReceiptBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventReceiptBuilder toBuilder() =>
      AttendanceEventReceiptBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventReceipt &&
        idempotencyKey == other.idempotencyKey &&
        clientAttendanceId == other.clientAttendanceId &&
        operation == other.operation &&
        acceptedVersion == other.acceptedVersion &&
        acceptedAt == other.acceptedAt &&
        serverAttendanceId == other.serverAttendanceId &&
        replayed == other.replayed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, clientAttendanceId.hashCode);
    _$hash = $jc(_$hash, operation.hashCode);
    _$hash = $jc(_$hash, acceptedVersion.hashCode);
    _$hash = $jc(_$hash, acceptedAt.hashCode);
    _$hash = $jc(_$hash, serverAttendanceId.hashCode);
    _$hash = $jc(_$hash, replayed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceEventReceipt')
          ..add('idempotencyKey', idempotencyKey)
          ..add('clientAttendanceId', clientAttendanceId)
          ..add('operation', operation)
          ..add('acceptedVersion', acceptedVersion)
          ..add('acceptedAt', acceptedAt)
          ..add('serverAttendanceId', serverAttendanceId)
          ..add('replayed', replayed))
        .toString();
  }
}

class AttendanceEventReceiptBuilder
    implements Builder<AttendanceEventReceipt, AttendanceEventReceiptBuilder> {
  _$AttendanceEventReceipt? _$v;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  String? _clientAttendanceId;
  String? get clientAttendanceId => _$this._clientAttendanceId;
  set clientAttendanceId(String? clientAttendanceId) =>
      _$this._clientAttendanceId = clientAttendanceId;

  AttendanceEventReceiptOperationEnum? _operation;
  AttendanceEventReceiptOperationEnum? get operation => _$this._operation;
  set operation(AttendanceEventReceiptOperationEnum? operation) =>
      _$this._operation = operation;

  int? _acceptedVersion;
  int? get acceptedVersion => _$this._acceptedVersion;
  set acceptedVersion(int? acceptedVersion) =>
      _$this._acceptedVersion = acceptedVersion;

  String? _acceptedAt;
  String? get acceptedAt => _$this._acceptedAt;
  set acceptedAt(String? acceptedAt) => _$this._acceptedAt = acceptedAt;

  String? _serverAttendanceId;
  String? get serverAttendanceId => _$this._serverAttendanceId;
  set serverAttendanceId(String? serverAttendanceId) =>
      _$this._serverAttendanceId = serverAttendanceId;

  bool? _replayed;
  bool? get replayed => _$this._replayed;
  set replayed(bool? replayed) => _$this._replayed = replayed;

  AttendanceEventReceiptBuilder() {
    AttendanceEventReceipt._defaults(this);
  }

  AttendanceEventReceiptBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idempotencyKey = $v.idempotencyKey;
      _clientAttendanceId = $v.clientAttendanceId;
      _operation = $v.operation;
      _acceptedVersion = $v.acceptedVersion;
      _acceptedAt = $v.acceptedAt;
      _serverAttendanceId = $v.serverAttendanceId;
      _replayed = $v.replayed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventReceipt other) {
    _$v = other as _$AttendanceEventReceipt;
  }

  @override
  void update(void Function(AttendanceEventReceiptBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventReceipt build() => _build();

  _$AttendanceEventReceipt _build() {
    final _$result = _$v ??
        _$AttendanceEventReceipt._(
          idempotencyKey: BuiltValueNullFieldError.checkNotNull(
              idempotencyKey, r'AttendanceEventReceipt', 'idempotencyKey'),
          clientAttendanceId: BuiltValueNullFieldError.checkNotNull(
              clientAttendanceId,
              r'AttendanceEventReceipt',
              'clientAttendanceId'),
          operation: BuiltValueNullFieldError.checkNotNull(
              operation, r'AttendanceEventReceipt', 'operation'),
          acceptedVersion: BuiltValueNullFieldError.checkNotNull(
              acceptedVersion, r'AttendanceEventReceipt', 'acceptedVersion'),
          acceptedAt: BuiltValueNullFieldError.checkNotNull(
              acceptedAt, r'AttendanceEventReceipt', 'acceptedAt'),
          serverAttendanceId: BuiltValueNullFieldError.checkNotNull(
              serverAttendanceId,
              r'AttendanceEventReceipt',
              'serverAttendanceId'),
          replayed: BuiltValueNullFieldError.checkNotNull(
              replayed, r'AttendanceEventReceipt', 'replayed'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
