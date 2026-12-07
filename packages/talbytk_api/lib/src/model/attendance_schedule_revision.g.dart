// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_schedule_revision.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceScheduleRevisionVersionEnum
    _$attendanceScheduleRevisionVersionEnum_number1 =
    const AttendanceScheduleRevisionVersionEnum._('number1');

AttendanceScheduleRevisionVersionEnum
    _$attendanceScheduleRevisionVersionEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$attendanceScheduleRevisionVersionEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceScheduleRevisionVersionEnum>
    _$attendanceScheduleRevisionVersionEnumValues = BuiltSet<
        AttendanceScheduleRevisionVersionEnum>(const <AttendanceScheduleRevisionVersionEnum>[
  _$attendanceScheduleRevisionVersionEnum_number1,
]);

Serializer<AttendanceScheduleRevisionVersionEnum>
    _$attendanceScheduleRevisionVersionEnumSerializer =
    _$AttendanceScheduleRevisionVersionEnumSerializer();

class _$AttendanceScheduleRevisionVersionEnumSerializer
    implements PrimitiveSerializer<AttendanceScheduleRevisionVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceScheduleRevisionVersionEnum
  ];
  @override
  final String wireName = 'AttendanceScheduleRevisionVersionEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceScheduleRevisionVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceScheduleRevisionVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceScheduleRevisionVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceScheduleRevision extends AttendanceScheduleRevision {
  @override
  final String id;
  @override
  final AttendanceScheduleRevisionVersionEnum version;
  @override
  final String previousId;
  @override
  final int previousVersion;

  factory _$AttendanceScheduleRevision(
          [void Function(AttendanceScheduleRevisionBuilder)? updates]) =>
      (AttendanceScheduleRevisionBuilder()..update(updates))._build();

  _$AttendanceScheduleRevision._(
      {required this.id,
      required this.version,
      required this.previousId,
      required this.previousVersion})
      : super._();
  @override
  AttendanceScheduleRevision rebuild(
          void Function(AttendanceScheduleRevisionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceScheduleRevisionBuilder toBuilder() =>
      AttendanceScheduleRevisionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceScheduleRevision &&
        id == other.id &&
        version == other.version &&
        previousId == other.previousId &&
        previousVersion == other.previousVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, previousId.hashCode);
    _$hash = $jc(_$hash, previousVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceScheduleRevision')
          ..add('id', id)
          ..add('version', version)
          ..add('previousId', previousId)
          ..add('previousVersion', previousVersion))
        .toString();
  }
}

class AttendanceScheduleRevisionBuilder
    implements
        Builder<AttendanceScheduleRevision, AttendanceScheduleRevisionBuilder> {
  _$AttendanceScheduleRevision? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  AttendanceScheduleRevisionVersionEnum? _version;
  AttendanceScheduleRevisionVersionEnum? get version => _$this._version;
  set version(AttendanceScheduleRevisionVersionEnum? version) =>
      _$this._version = version;

  String? _previousId;
  String? get previousId => _$this._previousId;
  set previousId(String? previousId) => _$this._previousId = previousId;

  int? _previousVersion;
  int? get previousVersion => _$this._previousVersion;
  set previousVersion(int? previousVersion) =>
      _$this._previousVersion = previousVersion;

  AttendanceScheduleRevisionBuilder() {
    AttendanceScheduleRevision._defaults(this);
  }

  AttendanceScheduleRevisionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _version = $v.version;
      _previousId = $v.previousId;
      _previousVersion = $v.previousVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceScheduleRevision other) {
    _$v = other as _$AttendanceScheduleRevision;
  }

  @override
  void update(void Function(AttendanceScheduleRevisionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceScheduleRevision build() => _build();

  _$AttendanceScheduleRevision _build() {
    final _$result = _$v ??
        _$AttendanceScheduleRevision._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AttendanceScheduleRevision', 'id'),
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AttendanceScheduleRevision', 'version'),
          previousId: BuiltValueNullFieldError.checkNotNull(
              previousId, r'AttendanceScheduleRevision', 'previousId'),
          previousVersion: BuiltValueNullFieldError.checkNotNull(
              previousVersion,
              r'AttendanceScheduleRevision',
              'previousVersion'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
