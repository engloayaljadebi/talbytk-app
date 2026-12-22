import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:talbytk/features/location/data/services/device_location_service.dart';
import 'package:talbytk/features/location/domain/entities/geocoding_failure.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/entities/yemen_governorates.dart';
import 'package:talbytk/features/location/domain/repositories/geocoding_repository.dart';
import 'package:talbytk/features/location/domain/usecases/reverse_geocode_usecase.dart';
import 'package:talbytk/features/location/presentation/controllers/map_location_picker_controller.dart';
import 'package:talbytk/features/location/presentation/pages/map_location_picker_page.dart';
import 'package:talbytk/features/location/presentation/providers/location_providers.dart';

void main() {
  group('MapLocationPickerController', () {
    test(
      'discards late stale response and clears loading immediately on center change',
      () async {
        final firstCompleter = Completer<SelectedLocation>();
        final secondCompleter = Completer<SelectedLocation>();
        var callCount = 0;

        final repo = _FakeGeocodingRepository((lat, lng) {
          callCount++;
          return callCount == 1
              ? firstCompleter.future
              : secondCompleter.future;
        });

        final controller = MapLocationPickerController(
          reverseGeocodeUseCase: ReverseGeocodeUseCase(repo),
          deviceLocationService: const _FakeDeviceLocationService(
            DeviceLocationResult(status: DeviceLocationStatus.permissionDenied),
          ),
          debounceDuration: const Duration(milliseconds: 20),
        );
        addTearDown(controller.dispose);

        // Start first request via initialize.
        final initFuture = controller.initialize(hasInitialSelection: true);
        expect(controller.isResolving, isTrue);
        expect(controller.canConfirm, isFalse);

        // User moves map while first request is still in-flight.
        controller.onPositionChanged(12.7855, 45.0187);
        expect(controller.isResolving, isFalse);
        expect(controller.isDebouncing, isTrue);
        expect(controller.canConfirm, isFalse);

        // Stale first response arrives late -> must be ignored.
        firstCompleter.complete(
          const SelectedLocation(
            latitude: 15.3694,
            longitude: 44.1910,
            countryCode: 'YE',
            administrativeArea: 'أمانة العاصمة',
            locality: 'صنعاء',
          ),
        );
        await initFuture;
        expect(controller.resolvedLocation?.administrativeArea, isNull);
        expect(controller.centerLatitude, 12.7855);
        expect(controller.centerLongitude, 45.0187);

        // Wait for debounce to trigger second request.
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(callCount, 2);
        expect(controller.isDebouncing, isFalse);
        expect(controller.isResolving, isTrue);
        expect(controller.canConfirm, isFalse);

        // Second response completes -> accepted.
        secondCompleter.complete(
          const SelectedLocation(
            latitude: 12.7855,
            longitude: 45.0187,
            countryCode: 'YE',
            administrativeArea: 'عدن',
            locality: 'عدن',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(controller.isResolving, isFalse);
        expect(controller.canConfirm, isTrue);
        expect(controller.resolvedLocation?.administrativeArea, 'عدن');
      },
    );

    test(
      'keeps confirm enabled after 429/503 failure inside Yemen for manual entry',
      () async {
        final repo = _FakeGeocodingRepository((lat, lng) async {
          throw const GeocodingException(
            message: 'الخدمة مشغولة',
            kind: GeocodingFailureKind.busy,
            statusCode: 429,
          );
        });

        final controller = MapLocationPickerController(
          reverseGeocodeUseCase: ReverseGeocodeUseCase(repo),
          deviceLocationService: const _FakeDeviceLocationService(
            DeviceLocationResult(status: DeviceLocationStatus.permissionDenied),
          ),
          debounceDuration: const Duration(milliseconds: 10),
        );
        addTearDown(controller.dispose);

        await controller.initialize(hasInitialSelection: true);
        expect(controller.isBusy, isFalse);
        expect(controller.errorKind, GeocodingFailureKind.busy);
        expect(controller.canRetry, isTrue);
        expect(controller.canConfirm, isTrue);
      },
    );

    test(
      'moves camera immediately on GPS before reverse geocode completes',
      () async {
        final geocodeCompleter = Completer<SelectedLocation>();
        final cameraMoves = <(double, double)>[];

        final repo = _FakeGeocodingRepository(
          (lat, lng) => geocodeCompleter.future,
        );
        final controller = MapLocationPickerController(
          reverseGeocodeUseCase: ReverseGeocodeUseCase(repo),
          deviceLocationService: const _FakeDeviceLocationService(
            DeviceLocationResult(
              status: DeviceLocationStatus.granted,
              latitude: 13.5795,
              longitude: 44.0209,
            ),
          ),
        );
        addTearDown(controller.dispose);

        final moveFuture = controller.moveToCurrentLocation(
          onCameraMoveRequested: (lat, lng) => cameraMoves.add((lat, lng)),
        );
        await Future<void>.delayed(Duration.zero);

        // Camera moved immediately even though reverse geocode is still pending.
        expect(cameraMoves, [(13.5795, 44.0209)]);
        expect(controller.isResolving, isTrue);
        expect(controller.canConfirm, isFalse);

        geocodeCompleter.complete(
          const SelectedLocation(
            latitude: 13.5795,
            longitude: 44.0209,
            countryCode: 'YE',
            administrativeArea: 'تعز',
            locality: 'تعز',
          ),
        );
        await moveFuture;
        expect(controller.canConfirm, isTrue);
        expect(controller.resolvedLocation?.administrativeArea, 'تعز');
      },
    );

    test(
      'ignores GPS result if user moved the map while awaiting GPS',
      () async {
        final gpsCompleter = Completer<DeviceLocationResult>();
        final cameraMoves = <(double, double)>[];

        final controller = MapLocationPickerController(
          reverseGeocodeUseCase: ReverseGeocodeUseCase(
            _FakeGeocodingRepository((lat, lng) async {
              return SelectedLocation(
                latitude: lat,
                longitude: lng,
                countryCode: 'YE',
                administrativeArea: 'عدن',
                locality: 'عدن',
              );
            }),
          ),
          deviceLocationService: _AsyncDeviceLocationService(
            () => gpsCompleter.future,
          ),
          debounceDuration: const Duration(milliseconds: 20),
        );
        addTearDown(controller.dispose);

        final gpsFuture = controller.moveToCurrentLocation(
          onCameraMoveRequested: (lat, lng) => cameraMoves.add((lat, lng)),
        );
        expect(controller.isLocating, isTrue);
        expect(controller.canConfirm, isFalse);

        // User drags map while GPS is pending.
        controller.onPositionChanged(12.7855, 45.0187);

        // GPS returns later -> must NOT override user's center or move camera.
        gpsCompleter.complete(
          const DeviceLocationResult(
            status: DeviceLocationStatus.granted,
            latitude: 13.5795,
            longitude: 44.0209,
          ),
        );
        final moved = await gpsFuture;
        expect(moved, isFalse);
        expect(cameraMoves, isEmpty);
        expect(controller.centerLatitude, 12.7855);
        expect(controller.centerLongitude, 45.0187);
      },
    );

    test(
      'permission denied falls back to Sanaa notice without blocking confirm',
      () async {
        final controller = MapLocationPickerController(
          reverseGeocodeUseCase: ReverseGeocodeUseCase(
            _FakeGeocodingRepository((lat, lng) async {
              return SelectedLocation(
                latitude: lat,
                longitude: lng,
                countryCode: 'YE',
                administrativeArea: 'أمانة العاصمة',
                locality: 'صنعاء',
              );
            }),
          ),
          deviceLocationService: const _FakeDeviceLocationService(
            DeviceLocationResult(status: DeviceLocationStatus.permissionDenied),
          ),
        );
        addTearDown(controller.dispose);

        await controller.initialize(hasInitialSelection: false);
        expect(controller.centerLatitude, kSanaaLatitude);
        expect(controller.centerLongitude, kSanaaLongitude);
        expect(controller.noticeMessage, contains('تم رفض إذن الموقع'));
        expect(controller.canConfirm, isTrue);
      },
    );
  });

  group('MapLocationPickerPage', () {
    testWidgets(
      'disables confirm during debounce/loading, shows OSM attribution, and handles retry',
      (tester) async {
        var attempts = 0;
        final repo = _FakeGeocodingRepository((lat, lng) async {
          attempts++;
          if (attempts == 1) {
            throw const GeocodingException(
              message: 'الخدمة غير متاحة حالياً.',
              kind: GeocodingFailureKind.unavailable,
              statusCode: 503,
            );
          }
          return SelectedLocation(
            latitude: lat,
            longitude: lng,
            countryCode: 'YE',
            administrativeArea: 'أمانة العاصمة',
            locality: 'صنعاء',
          );
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geocodingRepositoryProvider.overrideWithValue(repo),
              deviceLocationServiceProvider.overrideWithValue(
                const _FakeDeviceLocationService(
                  DeviceLocationResult(
                    status: DeviceLocationStatus.permissionDenied,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(home: MapLocationPickerPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
        expect(find.byKey(const ValueKey('location-picker-retry')), findsOneWidget);

        // Even after 503, confirm stays enabled inside Yemen.
        final confirmButton = tester.widget<FilledButton>(
          find.byKey(const ValueKey('location-picker-confirm')),
        );
        expect(confirmButton.onPressed, isNotNull);

        // Trigger gesture position change -> confirm disabled during debounce.
        final mapWidget = tester.widget<FlutterMap>(
          find.byKey(const ValueKey('location-picker-map')),
        );
        mapWidget.options.onPositionChanged?.call(
          MapCamera(
            crs: const Epsg3857(),
            center: const LatLng(15.35, 44.20),
            zoom: 15,
            rotation: 0,
            nonRotatedSize: const Size(400, 600),
          ),
          true,
        );
        await tester.pump();

        final confirmWhileDebouncing = tester.widget<FilledButton>(
          find.byKey(const ValueKey('location-picker-confirm')),
        );
        expect(confirmWhileDebouncing.onPressed, isNull);

        // Advance past debounce -> second call succeeds and re-enables confirm.
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();

        expect(attempts, 2);
        expect(
          find.byKey(const ValueKey('location-picker-address')),
          findsOneWidget,
        );
        final confirmAfterResolve = tester.widget<FilledButton>(
          find.byKey(const ValueKey('location-picker-confirm')),
        );
        expect(confirmAfterResolve.onPressed, isNotNull);
      },
    );
  });
}

final class _FakeGeocodingRepository implements GeocodingRepository {
  _FakeGeocodingRepository(this._handler);

  final Future<SelectedLocation> Function(double lat, double lng) _handler;

  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _handler(latitude, longitude);
  }
}

final class _FakeDeviceLocationService implements DeviceLocationService {
  const _FakeDeviceLocationService(this._result);

  final DeviceLocationResult _result;

  @override
  Future<DeviceLocationResult> getCurrentLocation() async => _result;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

final class _AsyncDeviceLocationService implements DeviceLocationService {
  _AsyncDeviceLocationService(this._handler);

  final Future<DeviceLocationResult> Function() _handler;

  @override
  Future<DeviceLocationResult> getCurrentLocation() => _handler();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}
