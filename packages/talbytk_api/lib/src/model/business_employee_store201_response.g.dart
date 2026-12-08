// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_employee_store201_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessEmployeeStore201Response
    extends BusinessEmployeeStore201Response {
  @override
  final BusinessEmployeeResource data;

  factory _$BusinessEmployeeStore201Response(
          [void Function(BusinessEmployeeStore201ResponseBuilder)? updates]) =>
      (BusinessEmployeeStore201ResponseBuilder()..update(updates))._build();

  _$BusinessEmployeeStore201Response._({required this.data}) : super._();
  @override
  BusinessEmployeeStore201Response rebuild(
          void Function(BusinessEmployeeStore201ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessEmployeeStore201ResponseBuilder toBuilder() =>
      BusinessEmployeeStore201ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessEmployeeStore201Response && data == other.data;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessEmployeeStore201Response')
          ..add('data', data))
        .toString();
  }
}

class BusinessEmployeeStore201ResponseBuilder
    implements
        Builder<BusinessEmployeeStore201Response,
            BusinessEmployeeStore201ResponseBuilder> {
  _$BusinessEmployeeStore201Response? _$v;

  BusinessEmployeeResourceBuilder? _data;
  BusinessEmployeeResourceBuilder get data =>
      _$this._data ??= BusinessEmployeeResourceBuilder();
  set data(BusinessEmployeeResourceBuilder? data) => _$this._data = data;

  BusinessEmployeeStore201ResponseBuilder() {
    BusinessEmployeeStore201Response._defaults(this);
  }

  BusinessEmployeeStore201ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessEmployeeStore201Response other) {
    _$v = other as _$BusinessEmployeeStore201Response;
  }

  @override
  void update(void Function(BusinessEmployeeStore201ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessEmployeeStore201Response build() => _build();

  _$BusinessEmployeeStore201Response _build() {
    _$BusinessEmployeeStore201Response _$result;
    try {
      _$result = _$v ??
          _$BusinessEmployeeStore201Response._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BusinessEmployeeStore201Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
