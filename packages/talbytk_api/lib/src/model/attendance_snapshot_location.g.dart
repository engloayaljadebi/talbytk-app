// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot_location.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttendanceSnapshotLocation extends AttendanceSnapshotLocation {
  @override
  final String id;
  @override
  final String businessId;
  @override
  final String name;
  @override
  final String timezone;

  factory _$AttendanceSnapshotLocation(
          [void Function(AttendanceSnapshotLocationBuilder)? updates]) =>
      (AttendanceSnapshotLocationBuilder()..update(updates))._build();

  _$AttendanceSnapshotLocation._(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.timezone})
      : super._();
  @override
  AttendanceSnapshotLocation rebuild(
          void Function(AttendanceSnapshotLocationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshotLocationBuilder toBuilder() =>
      AttendanceSnapshotLocationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshotLocation &&
        id == other.id &&
        businessId == other.businessId &&
        name == other.name &&
        timezone == other.timezone;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceSnapshotLocation')
          ..add('id', id)
          ..add('businessId', businessId)
          ..add('name', name)
          ..add('timezone', timezone))
        .toString();
  }
}

class AttendanceSnapshotLocationBuilder
    implements
        Builder<AttendanceSnapshotLocation, AttendanceSnapshotLocationBuilder> {
  _$AttendanceSnapshotLocation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  AttendanceSnapshotLocationBuilder() {
    AttendanceSnapshotLocation._defaults(this);
  }

  AttendanceSnapshotLocationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _businessId = $v.businessId;
      _name = $v.name;
      _timezone = $v.timezone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshotLocation other) {
    _$v = other as _$AttendanceSnapshotLocation;
  }

  @override
  void update(void Function(AttendanceSnapshotLocationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshotLocation build() => _build();

  _$AttendanceSnapshotLocation _build() {
    final _$result = _$v ??
        _$AttendanceSnapshotLocation._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AttendanceSnapshotLocation', 'id'),
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'AttendanceSnapshotLocation', 'businessId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AttendanceSnapshotLocation', 'name'),
          timezone: BuiltValueNullFieldError.checkNotNull(
              timezone, r'AttendanceSnapshotLocation', 'timezone'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
