// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier_order_show200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SupplierOrderShow200Response extends SupplierOrderShow200Response {
  @override
  final OrderRecipientResource data;

  factory _$SupplierOrderShow200Response(
          [void Function(SupplierOrderShow200ResponseBuilder)? updates]) =>
      (SupplierOrderShow200ResponseBuilder()..update(updates))._build();

  _$SupplierOrderShow200Response._({required this.data}) : super._();
  @override
  SupplierOrderShow200Response rebuild(
          void Function(SupplierOrderShow200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SupplierOrderShow200ResponseBuilder toBuilder() =>
      SupplierOrderShow200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SupplierOrderShow200Response && data == other.data;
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
    return (newBuiltValueToStringHelper(r'SupplierOrderShow200Response')
          ..add('data', data))
        .toString();
  }
}

class SupplierOrderShow200ResponseBuilder
    implements
        Builder<SupplierOrderShow200Response,
            SupplierOrderShow200ResponseBuilder> {
  _$SupplierOrderShow200Response? _$v;

  OrderRecipientResourceBuilder? _data;
  OrderRecipientResourceBuilder get data =>
      _$this._data ??= OrderRecipientResourceBuilder();
  set data(OrderRecipientResourceBuilder? data) => _$this._data = data;

  SupplierOrderShow200ResponseBuilder() {
    SupplierOrderShow200Response._defaults(this);
  }

  SupplierOrderShow200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SupplierOrderShow200Response other) {
    _$v = other as _$SupplierOrderShow200Response;
  }

  @override
  void update(void Function(SupplierOrderShow200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SupplierOrderShow200Response build() => _build();

  _$SupplierOrderShow200Response _build() {
    _$SupplierOrderShow200Response _$result;
    try {
      _$result = _$v ??
          _$SupplierOrderShow200Response._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SupplierOrderShow200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
