// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AttendancePinRequest extends AttendancePinRequest {
  @override
  final String pin;

  factory _$AttendancePinRequest(
          [void Function(AttendancePinRequestBuilder)? updates]) =>
      (AttendancePinRequestBuilder()..update(updates))._build();

  _$AttendancePinRequest._({required this.pin}) : super._();
  @override
  AttendancePinRequest rebuild(
          void Function(AttendancePinRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinRequestBuilder toBuilder() =>
      AttendancePinRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinRequest && pin == other.pin;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, pin.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendancePinRequest')
          ..add('pin', pin))
        .toString();
  }
}

class AttendancePinRequestBuilder
    implements Builder<AttendancePinRequest, AttendancePinRequestBuilder> {
  _$AttendancePinRequest? _$v;

  String? _pin;
  String? get pin => _$this._pin;
  set pin(String? pin) => _$this._pin = pin;

  AttendancePinRequestBuilder() {
    AttendancePinRequest._defaults(this);
  }

  AttendancePinRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _pin = $v.pin;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinRequest other) {
    _$v = other as _$AttendancePinRequest;
  }

  @override
  void update(void Function(AttendancePinRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinRequest build() => _build();

  _$AttendancePinRequest _build() {
    final _$result = _$v ??
        _$AttendancePinRequest._(
          pin: BuiltValueNullFieldError.checkNotNull(
              pin, r'AttendancePinRequest', 'pin'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
