// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_version.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttendancePinVersion extends AttendancePinVersion {
  @override
  final int pinVersion;

  factory _$AttendancePinVersion(
          [void Function(AttendancePinVersionBuilder)? updates]) =>
      (AttendancePinVersionBuilder()..update(updates))._build();

  _$AttendancePinVersion._({required this.pinVersion}) : super._();
  @override
  AttendancePinVersion rebuild(
          void Function(AttendancePinVersionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinVersionBuilder toBuilder() =>
      AttendancePinVersionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinVersion && pinVersion == other.pinVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, pinVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendancePinVersion')
          ..add('pinVersion', pinVersion))
        .toString();
  }
}

class AttendancePinVersionBuilder
    implements Builder<AttendancePinVersion, AttendancePinVersionBuilder> {
  _$AttendancePinVersion? _$v;

  int? _pinVersion;
  int? get pinVersion => _$this._pinVersion;
  set pinVersion(int? pinVersion) => _$this._pinVersion = pinVersion;

  AttendancePinVersionBuilder() {
    AttendancePinVersion._defaults(this);
  }

  AttendancePinVersionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _pinVersion = $v.pinVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinVersion other) {
    _$v = other as _$AttendancePinVersion;
  }

  @override
  void update(void Function(AttendancePinVersionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinVersion build() => _build();

  _$AttendancePinVersion _build() {
    final _$result = _$v ??
        _$AttendancePinVersion._(
          pinVersion: BuiltValueNullFieldError.checkNotNull(
              pinVersion, r'AttendancePinVersion', 'pinVersion'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
