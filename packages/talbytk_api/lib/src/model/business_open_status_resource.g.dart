// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_open_status_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessOpenStatusResource extends BusinessOpenStatusResource {
  @override
  final bool? isOpen;
  @override
  final bool hasHours;
  @override
  final String timezone;

  factory _$BusinessOpenStatusResource(
          [void Function(BusinessOpenStatusResourceBuilder)? updates]) =>
      (BusinessOpenStatusResourceBuilder()..update(updates))._build();

  _$BusinessOpenStatusResource._(
      {this.isOpen, required this.hasHours, required this.timezone})
      : super._();
  @override
  BusinessOpenStatusResource rebuild(
          void Function(BusinessOpenStatusResourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessOpenStatusResourceBuilder toBuilder() =>
      BusinessOpenStatusResourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessOpenStatusResource &&
        isOpen == other.isOpen &&
        hasHours == other.hasHours &&
        timezone == other.timezone;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, isOpen.hashCode);
    _$hash = $jc(_$hash, hasHours.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessOpenStatusResource')
          ..add('isOpen', isOpen)
          ..add('hasHours', hasHours)
          ..add('timezone', timezone))
        .toString();
  }
}

class BusinessOpenStatusResourceBuilder
    implements
        Builder<BusinessOpenStatusResource, BusinessOpenStatusResourceBuilder> {
  _$BusinessOpenStatusResource? _$v;

  bool? _isOpen;
  bool? get isOpen => _$this._isOpen;
  set isOpen(bool? isOpen) => _$this._isOpen = isOpen;

  bool? _hasHours;
  bool? get hasHours => _$this._hasHours;
  set hasHours(bool? hasHours) => _$this._hasHours = hasHours;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  BusinessOpenStatusResourceBuilder() {
    BusinessOpenStatusResource._defaults(this);
  }

  BusinessOpenStatusResourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _isOpen = $v.isOpen;
      _hasHours = $v.hasHours;
      _timezone = $v.timezone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessOpenStatusResource other) {
    _$v = other as _$BusinessOpenStatusResource;
  }

  @override
  void update(void Function(BusinessOpenStatusResourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessOpenStatusResource build() => _build();

  _$BusinessOpenStatusResource _build() {
    final _$result = _$v ??
        _$BusinessOpenStatusResource._(
          isOpen: isOpen,
          hasHours: BuiltValueNullFieldError.checkNotNull(
              hasHours, r'BusinessOpenStatusResource', 'hasHours'),
          timezone: BuiltValueNullFieldError.checkNotNull(
              timezone, r'BusinessOpenStatusResource', 'timezone'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
