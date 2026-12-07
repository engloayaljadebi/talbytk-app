// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_versioned_id.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttendanceVersionedId extends AttendanceVersionedId {
  @override
  final String id;
  @override
  final int version;

  factory _$AttendanceVersionedId(
          [void Function(AttendanceVersionedIdBuilder)? updates]) =>
      (AttendanceVersionedIdBuilder()..update(updates))._build();

  _$AttendanceVersionedId._({required this.id, required this.version})
      : super._();
  @override
  AttendanceVersionedId rebuild(
          void Function(AttendanceVersionedIdBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceVersionedIdBuilder toBuilder() =>
      AttendanceVersionedIdBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceVersionedId &&
        id == other.id &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceVersionedId')
          ..add('id', id)
          ..add('version', version))
        .toString();
  }
}

class AttendanceVersionedIdBuilder
    implements Builder<AttendanceVersionedId, AttendanceVersionedIdBuilder> {
  _$AttendanceVersionedId? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  AttendanceVersionedIdBuilder() {
    AttendanceVersionedId._defaults(this);
  }

  AttendanceVersionedIdBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceVersionedId other) {
    _$v = other as _$AttendanceVersionedId;
  }

  @override
  void update(void Function(AttendanceVersionedIdBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceVersionedId build() => _build();

  _$AttendanceVersionedId _build() {
    final _$result = _$v ??
        _$AttendanceVersionedId._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AttendanceVersionedId', 'id'),
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AttendanceVersionedId', 'version'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
