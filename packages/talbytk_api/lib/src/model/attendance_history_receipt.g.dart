// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_history_receipt.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceHistoryReceiptOperationEnum
    _$attendanceHistoryReceiptOperationEnum_checkIn =
    const AttendanceHistoryReceiptOperationEnum._('checkIn');
const AttendanceHistoryReceiptOperationEnum
    _$attendanceHistoryReceiptOperationEnum_checkOut =
    const AttendanceHistoryReceiptOperationEnum._('checkOut');

AttendanceHistoryReceiptOperationEnum
    _$attendanceHistoryReceiptOperationEnumValueOf(String name) {
  switch (name) {
    case 'checkIn':
      return _$attendanceHistoryReceiptOperationEnum_checkIn;
    case 'checkOut':
      return _$attendanceHistoryReceiptOperationEnum_checkOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceHistoryReceiptOperationEnum>
    _$attendanceHistoryReceiptOperationEnumValues = BuiltSet<
        AttendanceHistoryReceiptOperationEnum>(const <AttendanceHistoryReceiptOperationEnum>[
  _$attendanceHistoryReceiptOperationEnum_checkIn,
  _$attendanceHistoryReceiptOperationEnum_checkOut,
]);

Serializer<AttendanceHistoryReceiptOperationEnum>
    _$attendanceHistoryReceiptOperationEnumSerializer =
    _$AttendanceHistoryReceiptOperationEnumSerializer();

class _$AttendanceHistoryReceiptOperationEnumSerializer
    implements PrimitiveSerializer<AttendanceHistoryReceiptOperationEnum> {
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
    AttendanceHistoryReceiptOperationEnum
  ];
  @override
  final String wireName = 'AttendanceHistoryReceiptOperationEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceHistoryReceiptOperationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceHistoryReceiptOperationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceHistoryReceiptOperationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceHistoryReceipt extends AttendanceHistoryReceipt {
  @override
  final String idempotencyKey;
  @override
  final String clientAttendanceId;
  @override
  final AttendanceHistoryReceiptOperationEnum operation;
  @override
  final int acceptedVersion;
  @override
  final String acceptedAt;
  @override
  final String serverEventId;
  @override
  final int sequence;
  @override
  final String payloadSha256;

  factory _$AttendanceHistoryReceipt(
          [void Function(AttendanceHistoryReceiptBuilder)? updates]) =>
      (AttendanceHistoryReceiptBuilder()..update(updates))._build();

  _$AttendanceHistoryReceipt._(
      {required this.idempotencyKey,
      required this.clientAttendanceId,
      required this.operation,
      required this.acceptedVersion,
      required this.acceptedAt,
      required this.serverEventId,
      required this.sequence,
      required this.payloadSha256})
      : super._();
  @override
  AttendanceHistoryReceipt rebuild(
          void Function(AttendanceHistoryReceiptBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceHistoryReceiptBuilder toBuilder() =>
      AttendanceHistoryReceiptBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceHistoryReceipt &&
        idempotencyKey == other.idempotencyKey &&
        clientAttendanceId == other.clientAttendanceId &&
        operation == other.operation &&
        acceptedVersion == other.acceptedVersion &&
        acceptedAt == other.acceptedAt &&
        serverEventId == other.serverEventId &&
        sequence == other.sequence &&
        payloadSha256 == other.payloadSha256;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, clientAttendanceId.hashCode);
    _$hash = $jc(_$hash, operation.hashCode);
    _$hash = $jc(_$hash, acceptedVersion.hashCode);
    _$hash = $jc(_$hash, acceptedAt.hashCode);
    _$hash = $jc(_$hash, serverEventId.hashCode);
    _$hash = $jc(_$hash, sequence.hashCode);
    _$hash = $jc(_$hash, payloadSha256.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceHistoryReceipt')
          ..add('idempotencyKey', idempotencyKey)
          ..add('clientAttendanceId', clientAttendanceId)
          ..add('operation', operation)
          ..add('acceptedVersion', acceptedVersion)
          ..add('acceptedAt', acceptedAt)
          ..add('serverEventId', serverEventId)
          ..add('sequence', sequence)
          ..add('payloadSha256', payloadSha256))
        .toString();
  }
}

class AttendanceHistoryReceiptBuilder
    implements
        Builder<AttendanceHistoryReceipt, AttendanceHistoryReceiptBuilder> {
  _$AttendanceHistoryReceipt? _$v;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  String? _clientAttendanceId;
  String? get clientAttendanceId => _$this._clientAttendanceId;
  set clientAttendanceId(String? clientAttendanceId) =>
      _$this._clientAttendanceId = clientAttendanceId;

  AttendanceHistoryReceiptOperationEnum? _operation;
  AttendanceHistoryReceiptOperationEnum? get operation => _$this._operation;
  set operation(AttendanceHistoryReceiptOperationEnum? operation) =>
      _$this._operation = operation;

  int? _acceptedVersion;
  int? get acceptedVersion => _$this._acceptedVersion;
  set acceptedVersion(int? acceptedVersion) =>
      _$this._acceptedVersion = acceptedVersion;

  String? _acceptedAt;
  String? get acceptedAt => _$this._acceptedAt;
  set acceptedAt(String? acceptedAt) => _$this._acceptedAt = acceptedAt;

  String? _serverEventId;
  String? get serverEventId => _$this._serverEventId;
  set serverEventId(String? serverEventId) =>
      _$this._serverEventId = serverEventId;

  int? _sequence;
  int? get sequence => _$this._sequence;
  set sequence(int? sequence) => _$this._sequence = sequence;

  String? _payloadSha256;
  String? get payloadSha256 => _$this._payloadSha256;
  set payloadSha256(String? payloadSha256) =>
      _$this._payloadSha256 = payloadSha256;

  AttendanceHistoryReceiptBuilder() {
    AttendanceHistoryReceipt._defaults(this);
  }

  AttendanceHistoryReceiptBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idempotencyKey = $v.idempotencyKey;
      _clientAttendanceId = $v.clientAttendanceId;
      _operation = $v.operation;
      _acceptedVersion = $v.acceptedVersion;
      _acceptedAt = $v.acceptedAt;
      _serverEventId = $v.serverEventId;
      _sequence = $v.sequence;
      _payloadSha256 = $v.payloadSha256;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceHistoryReceipt other) {
    _$v = other as _$AttendanceHistoryReceipt;
  }

  @override
  void update(void Function(AttendanceHistoryReceiptBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceHistoryReceipt build() => _build();

  _$AttendanceHistoryReceipt _build() {
    final _$result = _$v ??
        _$AttendanceHistoryReceipt._(
          idempotencyKey: BuiltValueNullFieldError.checkNotNull(
              idempotencyKey, r'AttendanceHistoryReceipt', 'idempotencyKey'),
          clientAttendanceId: BuiltValueNullFieldError.checkNotNull(
              clientAttendanceId,
              r'AttendanceHistoryReceipt',
              'clientAttendanceId'),
          operation: BuiltValueNullFieldError.checkNotNull(
              operation, r'AttendanceHistoryReceipt', 'operation'),
          acceptedVersion: BuiltValueNullFieldError.checkNotNull(
              acceptedVersion, r'AttendanceHistoryReceipt', 'acceptedVersion'),
          acceptedAt: BuiltValueNullFieldError.checkNotNull(
              acceptedAt, r'AttendanceHistoryReceipt', 'acceptedAt'),
          serverEventId: BuiltValueNullFieldError.checkNotNull(
              serverEventId, r'AttendanceHistoryReceipt', 'serverEventId'),
          sequence: BuiltValueNullFieldError.checkNotNull(
              sequence, r'AttendanceHistoryReceipt', 'sequence'),
          payloadSha256: BuiltValueNullFieldError.checkNotNull(
              payloadSha256, r'AttendanceHistoryReceipt', 'payloadSha256'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
