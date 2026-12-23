import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/location/data/services/device_location_service.dart';
import 'package:talbytk/features/location/domain/entities/business_location_entity.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/repositories/business_location_repository.dart';
import 'package:talbytk/features/location/domain/repositories/geocoding_repository.dart';
import 'package:talbytk/features/location/presentation/pages/business_location_page.dart';
import 'package:talbytk/features/location/presentation/providers/business_location_providers.dart';
import 'package:talbytk/features/location/presentation/providers/location_providers.dart';

void main() {
  group('BusinessLocationEntity', () {
    test('builds free Google Maps URLs and WhatsApp-style share message', () {
      const entity = BusinessLocationEntity(
        id: 'loc-1',
        name: 'الفرع الرئيسي',
        type: 'branch',
        timezone: 'Asia/Aden',
        countryCode: 'YE',
        administrativeArea: 'أمانة العاصمة',
        locality: 'صنعاء',
        district: 'مديرية السبعين',
        streetAddress: 'شارع حدة',
        addressNotes: 'بجانب جامع الصالح',
        latitude: 15.3694,
        longitude: 44.1910,
        isPrimary: true,
      );

      expect(
        entity.googleMapsViewUrl,
        'https://www.google.com/maps/search/?api=1&query=15.369400,44.191000',
      );
      expect(
        entity.googleMapsDirectionsUrl,
        'https://www.google.com/maps/dir/?api=1&destination=15.369400,44.191000',
      );

      final message = entity.buildShareMessage('متجر النور');
      expect(message, contains('موقع متجر النور'));
      expect(message, contains('أمانة العاصمة'));
      expect(message, contains('بجانب جامع الصالح'));
      expect(message, contains('https://www.google.com/maps/search/?api=1&query=15.369400,44.191000'));
    });

    test('returns null URLs when coordinates are missing', () {
      const entity = BusinessLocationEntity(
        id: 'loc-2',
        name: 'الفرع الرئيسي',
        type: 'branch',
        timezone: 'Asia/Aden',
        countryCode: 'YE',
      );

      expect(entity.hasCoordinates, isFalse);
      expect(entity.googleMapsViewUrl, isNull);
      expect(entity.googleMapsDirectionsUrl, isNull);
    });
  });

  group('BusinessLocationPage', () {
    testWidgets('shows address, launches Google Maps directions, and shares', (
      tester,
    ) async {
      Uri? launchedUri;
      String? sharedText;
      final repo = _FakeBusinessLocationRepository(
        const BusinessLocationEntity(
          id: 'loc-1',
          name: 'الفرع الرئيسي',
          type: 'branch',
          timezone: 'Asia/Aden',
          countryCode: 'YE',
          administrativeArea: 'أمانة العاصمة',
          locality: 'صنعاء',
          streetAddress: 'شارع حدة',
          addressNotes: 'مقابل الصيدلية',
          latitude: 15.3694,
          longitude: 44.1910,
          isPrimary: true,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessLocationRepositoryProvider.overrideWithValue(repo),
            openExternalMapUrlProvider.overrideWithValue((uri) async {
              launchedUri = uri;
              return true;
            }),
            shareLocationTextProvider.overrideWithValue((text) async {
              sharedText = text;
            }),
          ],
          child: const MaterialApp(
            home: BusinessLocationPage(
              businessId: 'biz-1',
              businessName: 'متجر النور',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('business-location-address')),
        findsOneWidget,
      );
      expect(find.textContaining('مقابل الصيدلية'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('business-location-directions')),
      );
      await tester.pumpAndSettle();
      expect(
        launchedUri?.toString(),
        'https://www.google.com/maps/dir/?api=1&destination=15.369400,44.191000',
      );

      await tester.tap(find.byKey(const ValueKey('business-location-share')));
      await tester.pumpAndSettle();
      expect(sharedText, contains('متجر النور'));
      expect(sharedText, contains('https://www.google.com/maps/search/'));
    });

    testWidgets('edits and saves location via map picker', (tester) async {
      final repo = _FakeBusinessLocationRepository(
        const BusinessLocationEntity(
          id: 'loc-1',
          name: 'الفرع الرئيسي',
          type: 'branch',
          timezone: 'Asia/Aden',
          countryCode: 'YE',
          administrativeArea: 'أمانة العاصمة',
          locality: 'صنعاء',
          latitude: 15.3694,
          longitude: 44.1910,
          isPrimary: true,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessLocationRepositoryProvider.overrideWithValue(repo),
            geocodingRepositoryProvider.overrideWithValue(
              _FakeGeocodingRepository(
                (lat, lng) async => SelectedLocation(
                  latitude: lat,
                  longitude: lng,
                  countryCode: 'YE',
                  administrativeArea: 'عدن',
                  locality: 'عدن',
                  streetAddress: 'شارع مدرم',
                ),
              ),
            ),
            deviceLocationServiceProvider.overrideWithValue(
              const _FakeDeviceLocationService(),
            ),
          ],
          child: const MaterialApp(
            home: BusinessLocationPage(
              businessId: 'biz-1',
              businessName: 'متجر النور',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('business-location-pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('location-picker-confirm')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('business-location-notes')),
        'بجوار البنك',
      );
      await tester.tap(find.byKey(const ValueKey('business-location-save')));
      await tester.pumpAndSettle();

      expect(repo.savedInputs, hasLength(1));
      expect(repo.savedInputs.single.administrativeArea, 'عدن');
      expect(repo.savedInputs.single.addressNotes, 'بجوار البنك');
      expect(find.textContaining('بجوار البنك'), findsOneWidget);
    });
  });
}

final class _FakeBusinessLocationRepository
    implements BusinessLocationRepository {
  _FakeBusinessLocationRepository(this._location);

  BusinessLocationEntity? _location;
  final List<SaveBusinessLocationInput> savedInputs = [];

  @override
  Future<BusinessLocationEntity?> fetchPrimaryLocation(
    String businessId,
  ) async {
    return _location;
  }

  @override
  Future<BusinessLocationEntity> savePrimaryLocation({
    required String businessId,
    required BusinessLocationEntity? existingLocation,
    required SaveBusinessLocationInput input,
  }) async {
    savedInputs.add(input);
    final updated = BusinessLocationEntity(
      id: existingLocation?.id ?? 'new-loc',
      name: existingLocation?.name ?? 'الفرع الرئيسي',
      type: existingLocation?.type ?? 'branch',
      timezone: existingLocation?.timezone ?? 'Asia/Aden',
      countryCode: input.countryCode,
      administrativeArea: input.administrativeArea,
      locality: input.locality,
      district: input.district,
      streetAddress: input.streetAddress,
      addressNotes: input.addressNotes,
      latitude: input.latitude,
      longitude: input.longitude,
      isPrimary: true,
    );
    _location = updated;
    return updated;
  }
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
  const _FakeDeviceLocationService();

  @override
  Future<DeviceLocationResult> getCurrentLocation() async =>
      const DeviceLocationResult(
        status: DeviceLocationStatus.granted,
        latitude: 12.7855,
        longitude: 45.0187,
      );

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}
