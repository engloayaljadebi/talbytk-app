import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/controllers/business_controller.dart';
import 'package:talbytk/features/business/presentation/pages/complete_business_page.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/location/data/services/device_location_service.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/repositories/geocoding_repository.dart';
import 'package:talbytk/features/location/presentation/providers/location_providers.dart';

const _categoryId = '11111111-1111-4111-8111-111111111111';

void main() {
  testWidgets('CompleteBusinessPage submits shop or supplier and prevents duplicates', (
    tester,
  ) async {
    final authRepository = _FakeAuthRepository();
    final authController = AuthController(
      AuthUseCase(authRepository),
      autoRestore: false,
    );
    final businessRepository = _FakeBusinessRepository();
    final businessController = BusinessController(
      BusinessUseCase(businessRepository),
    );
    final geocodingRepository = _FakeGeocodingRepository();
    final deviceLocationService = _FakeDeviceLocationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => authController),
          businessControllerProvider.overrideWith((ref) => businessController),
          geocodingRepositoryProvider.overrideWithValue(geocodingRepository),
          deviceLocationServiceProvider.overrideWithValue(
            deviceLocationService,
          ),
        ],
        child: const MaterialApp(home: CompleteBusinessPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: Kind -> select supplier
    await tester.tap(find.byKey(const ValueKey('complete-business-type-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('complete-business-continue')));
    await tester.pumpAndSettle();

    // Step 2: Business name & category
    await tester.enterText(
      find.byKey(const ValueKey('complete-business-name')),
      'مؤسسة التوريد',
    );
    await tester.tap(
      find.byKey(const ValueKey('complete-business-category-empty')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('المواد الغذائية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('complete-business-continue')));
    await tester.pumpAndSettle();

    // Step 3: Location
    await tester.tap(
      find.byKey(
        const ValueKey('complete-business-administrative_area-empty'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('أمانة العاصمة').last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('complete-business-pick-location')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('location-picker-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('complete-business-continue')));
    await tester.pumpAndSettle();

    // Step 4: Review -> Submit
    await tester.tap(find.byKey(const ValueKey('complete-business-continue')));
    await tester.pumpAndSettle();

    expect(businessRepository.submissions, hasLength(1));
    final submitted = businessRepository.submissions.single;
    expect(submitted.accountType, 'supplier');
    expect(submitted.locationType, 'warehouse');
    expect(submitted.categoryId, _categoryId);
    expect(submitted.administrativeArea, 'أمانة العاصمة');
    expect(submitted.locality, 'صنعاء');
    expect(businessController.state.businesses, hasLength(1));
  });
}

final class _FakeGeocodingRepository implements GeocodingRepository {
  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    return SelectedLocation(
      latitude: latitude,
      longitude: longitude,
      countryCode: 'YE',
      administrativeArea: 'أمانة العاصمة',
      locality: 'صنعاء',
      district: 'السبعين',
      streetAddress: 'شارع حدة',
    );
  }
}

final class _FakeDeviceLocationService implements DeviceLocationService {
  @override
  Future<DeviceLocationResult> getCurrentLocation() async =>
      const DeviceLocationResult(
        status: DeviceLocationStatus.granted,
        latitude: 15.3694,
        longitude: 44.1910,
      );

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

final class _FakeBusinessRepository implements BusinessRepository {
  final List<CreateBusinessParams> submissions = [];

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => const [];

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) async {
    submissions.add(params);
    return BusinessEntity(id: 'biz-1', name: params.name);
  }
}

final class _FakeAuthRepository implements AuthRepository {
  static const _user = AuthUserEntity(
    id: 'user-1',
    username: 'uabc12345678',
    displayName: 'أحمد علي',
    status: 'active',
    lastLoginAt: null,
    contacts: <AuthContactEntity>[],
  );
  static const _session = AuthSessionEntity(user: _user);

  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() async =>
      const [(id: _categoryId, name: 'المواد الغذائية')];

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async => _session;

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async => _session;

  @override
  Future<AuthSessionEntity?> restoreSession() async => _session;

  @override
  Future<AuthUserEntity> getCurrentUser() async => _user;

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async => _user;

  @override
  Future<void> logout() async {}
}
