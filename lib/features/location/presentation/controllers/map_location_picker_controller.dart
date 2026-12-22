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
  bool _isLocating = false;
  bool _disposed = false;
  String? _errorMessage;
  GeocodingFailureKind? _errorKind;
  String? _noticeMessage;
  int _requestSequence = 0;
  Timer? _debounceTimer;

  double get centerLatitude => _centerLatitude;
  double get centerLongitude => _centerLongitude;
  SelectedLocation? get resolvedLocation => _resolvedLocation;
  bool get isResolving => _isResolving;
  bool get isLocating => _isLocating;
  String? get errorMessage => _errorMessage;
  GeocodingFailureKind? get errorKind => _errorKind;
  String? get noticeMessage => _noticeMessage;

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

  bool get canConfirm => !isOutsideYemen;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> initialize({required bool hasInitialSelection}) async {
    if (hasInitialSelection) {
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
      return;
    }

    final located = await moveToCurrentLocation(silentIfUnavailable: false);
    if (!located) {
      // Fallback to Sana'a and still try to resolve address for default pin.
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
    }
  }

  void onCameraMoveStarted() {
    _debounceTimer?.cancel();
    _noticeMessage = null;
  }

  void onCameraIdle(double latitude, double longitude) {
    _centerLatitude = latitude;
    _centerLongitude = longitude;
    _errorMessage = null;
    _errorKind = null;
    // Reset resolved address when moving so stale country_code is never reused.
    _resolvedLocation = SelectedLocation(
      latitude: latitude,
      longitude: longitude,
    );
    _safeNotify();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      _performReverseGeocode(latitude, longitude);
    });
  }

  Future<void> retryReverseGeocode() {
    return _performReverseGeocode(_centerLatitude, _centerLongitude);
  }

  Future<bool> moveToCurrentLocation({bool silentIfUnavailable = false}) async {
    if (_isLocating) {
      return false;
    }

    _isLocating = true;
    _noticeMessage = null;
    _safeNotify();

    final result = await _deviceLocationService.getCurrentLocation();

    _isLocating = false;
    if (_disposed) {
      return false;
    }

    if (result.hasPosition) {
      _centerLatitude = result.latitude!;
      _centerLongitude = result.longitude!;
      _resolvedLocation = SelectedLocation(
        latitude: _centerLatitude,
        longitude: _centerLongitude,
      );
      _noticeMessage = null;
      _safeNotify();
      await _performReverseGeocode(_centerLatitude, _centerLongitude);
      return true;
    }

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
