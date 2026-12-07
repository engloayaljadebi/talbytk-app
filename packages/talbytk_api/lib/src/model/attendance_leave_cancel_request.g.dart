// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_leave_cancel_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttendanceLeaveCancelRequest extends AttendanceLeaveCancelRequest {
  @override
  final int expectedVersion;

  factory _$AttendanceLeaveCancelRequest(
          [void Function(AttendanceLeaveCancelRequestBuilder)? updates]) =>
      (AttendanceLeaveCancelRequestBuilder()..update(updates))._build();

  _$AttendanceLeaveCancelRequest._({required this.expectedVersion}) : super._();
  @override
  AttendanceLeaveCancelRequest rebuild(
          void Function(AttendanceLeaveCancelRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceLeaveCancelRequestBuilder toBuilder() =>
      AttendanceLeaveCancelRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceLeaveCancelRequest &&
        expectedVersion == other.expectedVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expectedVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceLeaveCancelRequest')
          ..add('expectedVersion', expectedVersion))
        .toString();
  }
}

class AttendanceLeaveCancelRequestBuilder
    implements
        Builder<AttendanceLeaveCancelRequest,
            AttendanceLeaveCancelRequestBuilder> {
  _$AttendanceLeaveCancelRequest? _$v;

  int? _expectedVersion;
  int? get expectedVersion => _$this._expectedVersion;
  set expectedVersion(int? expectedVersion) =>
      _$this._expectedVersion = expectedVersion;

  AttendanceLeaveCancelRequestBuilder() {
    AttendanceLeaveCancelRequest._defaults(this);
  }

  AttendanceLeaveCancelRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expectedVersion = $v.expectedVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceLeaveCancelRequest other) {
    _$v = other as _$AttendanceLeaveCancelRequest;
  }

  @override
  void update(void Function(AttendanceLeaveCancelRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceLeaveCancelRequest build() => _build();

  _$AttendanceLeaveCancelRequest _build() {
    final _$result = _$v ??
        _$AttendanceLeaveCancelRequest._(
          expectedVersion: BuiltValueNullFieldError.checkNotNull(
              expectedVersion,
              r'AttendanceLeaveCancelRequest',
              'expectedVersion'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
