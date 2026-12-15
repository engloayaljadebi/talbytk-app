// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_index200_response_meta_links_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationIndex200ResponseMetaLinksInner
    extends NotificationIndex200ResponseMetaLinksInner {
  @override
  final String? url;
  @override
  final String label;
  @override
  final bool active;

  factory _$NotificationIndex200ResponseMetaLinksInner(
          [void Function(NotificationIndex200ResponseMetaLinksInnerBuilder)?
              updates]) =>
      (NotificationIndex200ResponseMetaLinksInnerBuilder()..update(updates))
          ._build();

  _$NotificationIndex200ResponseMetaLinksInner._(
      {this.url, required this.label, required this.active})
      : super._();
  @override
  NotificationIndex200ResponseMetaLinksInner rebuild(
          void Function(NotificationIndex200ResponseMetaLinksInnerBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationIndex200ResponseMetaLinksInnerBuilder toBuilder() =>
      NotificationIndex200ResponseMetaLinksInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationIndex200ResponseMetaLinksInner &&
        url == other.url &&
        label == other.label &&
        active == other.active;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'NotificationIndex200ResponseMetaLinksInner')
          ..add('url', url)
          ..add('label', label)
          ..add('active', active))
        .toString();
  }
}

class NotificationIndex200ResponseMetaLinksInnerBuilder
    implements
        Builder<NotificationIndex200ResponseMetaLinksInner,
            NotificationIndex200ResponseMetaLinksInnerBuilder> {
  _$NotificationIndex200ResponseMetaLinksInner? _$v;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  NotificationIndex200ResponseMetaLinksInnerBuilder() {
    NotificationIndex200ResponseMetaLinksInner._defaults(this);
  }

  NotificationIndex200ResponseMetaLinksInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _url = $v.url;
      _label = $v.label;
      _active = $v.active;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationIndex200ResponseMetaLinksInner other) {
    _$v = other as _$NotificationIndex200ResponseMetaLinksInner;
  }

  @override
  void update(
      void Function(NotificationIndex200ResponseMetaLinksInnerBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationIndex200ResponseMetaLinksInner build() => _build();

  _$NotificationIndex200ResponseMetaLinksInner _build() {
    final _$result = _$v ??
        _$NotificationIndex200ResponseMetaLinksInner._(
          url: url,
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'NotificationIndex200ResponseMetaLinksInner', 'label'),
          active: BuiltValueNullFieldError.checkNotNull(
              active, r'NotificationIndex200ResponseMetaLinksInner', 'active'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
