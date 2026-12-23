import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/services/device_location_service.dart';
import '../../domain/entities/geocoding_failure.dart';
import '../../domain/entities/selected_location.dart';
import '../../domain/entities/yemen_governorates.dart';
import '../../domain/usecases/reverse_geocode_usecase.dart';

final class MapLocationPickerController extends ChangeNotifier {
  MapLocationPickerController({
    required this._reverseGeocodeUseCase,
    required this._deviceLocationService,
    double? initialLatitude,
    double? initialLongitude,
    this.debounceDuration = const Duration(milliseconds: 650),
  })  : _centerLatitude = initialLatitude ?? kSanaaLatitude,
        _centerLongitude = initialLongitude ?? kSanaaLongitude;

  final ReverseGeocodeUseCase _reverseGeocodeUseCase;
  final DeviceLocationService _deviceLocationService;
  final Duration debounceDuration;

  double _centerLatitude;
  double _centerLongitude;
  SelectedLocation? _resolvedLocation;
  bool _isResolving = false;
  bool _isDebouncing = false;
  bool _isLocating = false;
  bool _disposed = false;
  String? _errorMessage;
  GeocodingFailureKind? _errorKind;
  String? _noticeMessage;
  DeviceLocationStatus? _lastLocationStatus;
  int _requestSequence = 0;
  int _userGestureSequence = 0;
  Timer? _debounceTimer;

  double get centerLatitude => _centerLatitude;
  double get centerLongitude => _centerLongitude;
  SelectedLocation? get resolvedLocation => _resolvedLocation;
  bool get isResolving => _isResolving;
  bool get isDebouncing => _isDebouncing;
  bool get isLocating => _isLocating;
  String? get errorMessage => _errorMessage;
  GeocodingFailureKind? get errorKind => _errorKind;
  String? get noticeMessage => _noticeMessage;
  DeviceLocationStatus? get lastLocationStatus => _lastLocationStatus;

  bool get needsEnableLocationService =>
      _lastLocationStatus == DeviceLocationStatus.serviceDisabled;

  bool get needsOpenAppSettings =>
      _lastLocationStatus == DeviceLocationStatus.permissionDeniedForever;

  Future<bool> openLocationSettings() =>
      _deviceLocationService.openLocationSettings();

  Future<bool> openAppSettings() => _deviceLocationService.openAppSettings();

  bool get isBusy => _isDebouncing || _isResolving || _isLocating;

  bool get canRetry =>
      _errorKind == GeocodingFailureKind.busy ||
      _errorKind == GeocodingFailureKind.unavailable ||
      _errorKind == GeocodingFailureKind.network;

  /// Current location snapshot, even when reverse geocoding has not completed
  /// or failed (so users can still confirm inside Yemen and fill manually).
  SelectedLocation get currentSelection =>
      _resolvedLocation ??
      SelectedLocation(
        latitude: _centerLatitude,
        longitude: _centerLongitude,
      );

  bool get isOutsideYemen => currentSelection.isOutsideYemen;

  /// Confirm is disabled while debouncing, resolving address, locating via GPS,
  /// or when definitely outside Yemen. It stays enabled after a geocoding
  /// failure (inside Yemen) so the user can fall back to manual selection.
  bool get canConfirm => !isBusy && !isOutsideYemen;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> initialize({
    required bool hasInitialSelection,
    void Function(double latitude, double longitude)? onCameraMoveRequested,
  }) async {
    if (hasInitialSelection) {
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
      return;
    }

    final gestureAtStart = _userGestureSequence;
    final located = await moveToCurrentLocation(
      silentIfUnavailable: false,
      onCameraMoveRequested: onCameraMoveRequested,
    );
    if (!located && !_disposed && gestureAtStart == _userGestureSequence) {
      // Fallback to Sana'a and still try to resolve address for default pin.
      onCameraMoveRequested?.call(_centerLatitude, _centerLongitude);
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
    }
  }

  /// Called on every user-initiated position change (drag, fling, double-tap,
  /// mouse wheel). Immediately invalidates any in-flight response and restarts
  /// the debounce timer.
  void onPositionChanged(double latitude, double longitude) {
    _userGestureSequence++;
    _requestSequence++;
    _centerLatitude = latitude;
    _centerLongitude = longitude;
    _noticeMessage = null;
    _lastLocationStatus = null;
    _errorMessage = null;
    _errorKind = null;
    _isResolving = false;
    _isDebouncing = true;
    // Reset resolved address when moving so stale country_code is never reused.
    _resolvedLocation = SelectedLocation(
      latitude: latitude,
      longitude: longitude,
    );
    _safeNotify();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      if (_disposed) {
        return;
      }
      _isDebouncing = false;
      _performReverseGeocode(latitude, longitude);
    });
  }

  Future<void> retryReverseGeocode() {
    _debounceTimer?.cancel();
    _isDebouncing = false;
    return _performReverseGeocode(_centerLatitude, _centerLongitude);
  }

  Future<bool> moveToCurrentLocation({
    bool silentIfUnavailable = false,
    void Function(double latitude, double longitude)? onCameraMoveRequested,
  }) async {
    if (_isLocating) {
      return false;
    }

    final gestureAtStart = _userGestureSequence;
    _isLocating = true;
    _noticeMessage = null;
    _safeNotify();

    final result = await _deviceLocationService.getCurrentLocation();

    _isLocating = false;
    if (_disposed) {
      return false;
    }

    // If the user moved the map while awaiting GPS, keep the user's position.
    if (gestureAtStart != _userGestureSequence) {
      _safeNotify();
      return false;
    }

    if (result.hasPosition) {
      _lastLocationStatus = DeviceLocationStatus.granted;
      _debounceTimer?.cancel();
      _isDebouncing = false;
      _requestSequence++;
      _centerLatitude = result.latitude!;
      _centerLongitude = result.longitude!;
      _resolvedLocation = SelectedLocation(
        latitude: _centerLatitude,
        longitude: _centerLongitude,
      );
      _errorMessage = null;
      _errorKind = null;
      _noticeMessage = null;
      // Move the map immediately without waiting for reverse geocoding.
      onCameraMoveRequested?.call(_centerLatitude, _centerLongitude);
      _safeNotify();
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
      return true;
    }

    _lastLocationStatus = result.status;
    if (!silentIfUnavailable) {
      _noticeMessage = switch (result.status) {
        DeviceLocationStatus.serviceDisabled =>
          'خدمة الموقع (GPS) مغلقة. تم فتح الخريطة على صنعاء ويمكنك تحريك الدبوس يدوياً.',
        DeviceLocationStatus.permissionDenied ||
        DeviceLocationStatus.permissionDeniedForever =>
          'تم رفض إذن الموقع. تم فتح الخريطة على صنعاء ويمكنك تحريك الدبوس يدوياً.',
        DeviceLocationStatus.failed || DeviceLocationStatus.granted =>
          'تعذر الحصول على موقعك الحالي. يمكنك تحريك الدبوس يدوياً على الخريطة.',
      };
    }

    _safeNotify();
    return false;
  }

  Future<void> _performReverseGeocode(double latitude, double longitude) async {
    final requestId = ++_requestSequence;
    _isResolving = true;
    _errorMessage = null;
    _errorKind = null;
    _safeNotify();

    try {
      final location = await _reverseGeocodeUseCase(
        latitude: latitude,
        longitude: longitude,
      );

      // Ignore stale responses if the user moved the map while awaiting.
      if (_disposed || requestId != _requestSequence) {
        return;
      }

      _resolvedLocation = location;
      _isResolving = false;
      _errorMessage = null;
      _errorKind = null;
      _safeNotify();
    } on GeocodingException catch (error) {
      if (_disposed || requestId != _requestSequence) {
        return;
      }

      _resolvedLocation = SelectedLocation(
        latitude: latitude,
        longitude: longitude,
      );
      _isResolving = false;
      _errorMessage = error.message;
      _errorKind = error.kind;
      _safeNotify();
    } catch (_) {
      if (_disposed || requestId != _requestSequence) {
        return;
      }

      _resolvedLocation = SelectedLocation(
        latitude: latitude,
        longitude: longitude,
      );
      _isResolving = false;
      _errorMessage =
          'تعذر استخراج العنوان حالياً. يمكنك إعادة المحاولة أو إدخال العنوان من القائمة.';
      _errorKind = GeocodingFailureKind.unknown;
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
