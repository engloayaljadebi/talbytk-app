import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/entities/registration_validation_exception.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/pages/register_page.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/auth/presentation/states/auth_state.dart';
import 'package:talbytk/features/location/data/services/device_location_service.dart';
import 'package:talbytk/features/location/domain/entities/geocoding_failure.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/repositories/geocoding_repository.dart';
import 'package:talbytk/features/location/presentation/providers/location_providers.dart';

const _categoryId = '11111111-1111-4111-8111-111111111111';
const _otherCategoryId = '22222222-2222-4222-8222-222222222222';

void main() {
  late _RegistrationWidgetRepository repository;
  late _FakeGeocodingRepository geocodingRepository;
  late _FakeDeviceLocationService deviceLocationService;
  late AuthController controller;

  setUp(() {
    repository = _RegistrationWidgetRepository();
    geocodingRepository = _FakeGeocodingRepository((lat, lng) async {
      return SelectedLocation(
        latitude: lat,
        longitude: lng,
        countryCode: 'YE',
        administrativeArea: 'أمانة العاصمة',
        locality: 'صنعاء',
        district: 'مديرية السبعين',
        streetAddress: 'شارع حدة',
      );
    });
    deviceLocationService = _FakeDeviceLocationService(
      const DeviceLocationResult(
        status: DeviceLocationStatus.granted,
        latitude: 15.3694,
        longitude: 44.1910,
      ),
    );
    controller = AuthController(AuthUseCase(repository), autoRestore: false);
  });

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => controller),
          geocodingRepositoryProvider.overrideWithValue(geocodingRepository),
          deviceLocationServiceProvider.overrideWithValue(
            deviceLocationService,
          ),
        ],
        child: const MaterialApp(home: RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> advance(WidgetTester tester) async {
    final btn = find.byKey(const ValueKey('register-continue'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String field, String text) async {
    final finder = find.byKey(ValueKey('register-$field'));
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.enterText(finder, text);
    await tester.pump();
  }

  Future<void> selectCategory(WidgetTester tester) async {
    final finder = find.byKey(const ValueKey('register-category-empty'));
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المستلزمات الطبية').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('register-category-$_categoryId')),
      findsOneWidget,
    );
  }

  Future<void> goToLocationStep(
    WidgetTester tester, {
    bool supplier = false,
  }) async {
    if (supplier) {
      await tester.tap(find.text('مورد'));
      await tester.pumpAndSettle();
    }
    await advance(tester); // Type -> Account
    expect(find.text('المرحلة 2 من 5 — الحساب'), findsOneWidget);
    await enter(tester, 'username', supplier ? 'supplier123' : 'shop123');
    await enter(tester, 'display_name', 'مستخدم تجريبي');
    await enter(tester, 'contact_value', '777123456');
    await enter(tester, 'password', 'ValidPassword123');
    await enter(tester, 'password-confirmation', 'ValidPassword123');
    await advance(tester); // Account -> Business
    expect(find.text('المرحلة 3 من 5 — النشاط'), findsOneWidget);
    await enter(tester, 'name', supplier ? 'مؤسسة التوريد' : 'متجر الاختبار');
    await selectCategory(tester);
    await advance(tester); // Business -> Location
    expect(find.text('المرحلة 4 من 5 — الموقع'), findsOneWidget);
  }

  Future<void> selectGovernorate(WidgetTester tester, String governorate) async {
    final dropdown = find.byKey(
      const ValueKey('register-administrative_area-empty'),
    );
    expect(dropdown, findsOneWidget);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(governorate).last);
    await tester.pumpAndSettle();
  }

  Future<void> pickLocationOnMap(WidgetTester tester) async {
    final pickButton = find.byKey(const ValueKey('register-pick-location'));
    expect(pickButton, findsOneWidget);
    await tester.tap(pickButton);
    await tester.pumpAndSettle();
    final confirmButton = find.byKey(const ValueKey('location-picker-confirm'));
    expect(confirmButton, findsOneWidget);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
  }

  Future<void> fillThroughReview(
    WidgetTester tester, {
    bool supplier = false,
    String? addressNotes,
    String governorate = 'أمانة العاصمة',
  }) async {
    await goToLocationStep(tester, supplier: supplier);
    await selectGovernorate(tester, governorate);
    await pickLocationOnMap(tester);
    if (addressNotes != null) {
      await enter(tester, 'address_notes', addressNotes);
    }
    await advance(tester); // Location -> Review
    expect(find.text('المرحلة 5 من 5 — المراجعة'), findsOneWidget);
  }

  group('Mobile registration V6 screen', () {
    testWidgets('shows only shop and supplier account types', (tester) async {
      await mount(tester);
      expect(find.text('متجر'), findsOneWidget);
      expect(find.text('مورد'), findsOneWidget);
      expect(find.text('عميل عادي'), findsNothing);
      expect(find.text('المرحلة 1 من 5 — النوع'), findsOneWidget);
    });

    testWidgets('required account fields block navigation and submission', (
      tester,
    ) async {
      await mount(tester);
      await advance(tester); // Type -> Account
      await advance(tester); // Empty account must not advance
      expect(find.text('المرحلة 2 من 5 — الحساب'), findsOneWidget);
      expect(repository.submissions, isEmpty);
    });

    testWidgets('blocks continuing from location step without picking location', (
      tester,
    ) async {
      await mount(tester);
      await goToLocationStep(tester);
      await selectGovernorate(tester, 'أمانة العاصمة');
      await advance(tester);
      expect(find.text('المرحلة 4 من 5 — الموقع'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('register-location-required-error')),
        findsOneWidget,
      );
      expect(repository.submissions, isEmpty);
    });

    testWidgets('successful supplier submits map location contract and omits empty notes', (
      tester,
    ) async {
      await mount(tester);
      await fillThroughReview(tester, supplier: true);
      expect(find.text('أمانة العاصمة'), findsOneWidget);
      expect(find.text('صنعاء'), findsOneWidget);
      expect(find.text('شارع حدة'), findsOneWidget);

      await advance(tester);
      expect(repository.submissions, hasLength(1));
      final submitted = repository.submissions.single;
      expect(submitted['account_type'], 'supplier');
      expect(submitted['category_id'], _categoryId);
      expect(submitted['location_name'], 'الفرع الرئيسي');
      expect(submitted['country_code'], 'YE');
      expect(submitted['administrative_area'], 'أمانة العاصمة');
      expect(submitted['locality'], 'صنعاء');
      expect(submitted['district'], 'مديرية السبعين');
      expect(submitted['street_address'], 'شارع حدة');
      expect(submitted['latitude'], 15.3694);
      expect(submitted['longitude'], 44.1910);
      expect(submitted.containsKey('address_notes'), isFalse);
      expect(controller.state.status, AuthStatus.authenticated);
    });

    testWidgets('permission denied opens map on Sanaa and still allows completing registration', (
      tester,
    ) async {
      deviceLocationService.result = const DeviceLocationResult(
        status: DeviceLocationStatus.permissionDenied,
      );
      await mount(tester);
      await goToLocationStep(tester);
      await selectGovernorate(tester, 'أمانة العاصمة');

      await tester.tap(find.byKey(const ValueKey('register-pick-location')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('location-picker-notice')),
        findsOneWidget,
      );
      expect(find.textContaining('تم رفض إذن الموقع'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('location-picker-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('register-location-card')), findsOneWidget);
      await enter(tester, 'address_notes', 'بجانب جامع الصالح');
      await advance(tester); // -> Review
      expect(find.text('بجانب جامع الصالح'), findsOneWidget);
      await advance(tester); // Submit
      expect(repository.submissions, hasLength(1));
      expect(repository.submissions.single['address_notes'], 'بجانب جامع الصالح');
    });

    testWidgets(
      'manual governorate is selected first and preserved when changing map location',
      (tester,
    ) async {
        var failGeocoding = true;
        geocodingRepository.handler = (lat, lng) async {
          if (failGeocoding) {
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
            administrativeArea: 'عدن',
            locality: 'عدن',
          );
        };

        await mount(tester);
        await goToLocationStep(tester);

        // Governorate dropdown is visible before picking a location on the map.
        expect(
          find.byKey(const ValueKey('register-administrative_area-empty')),
          findsOneWidget,
        );
        await selectGovernorate(tester, 'تعز');

        // First pick fails with 503 -> confirm stays enabled inside Yemen.
        await tester.tap(find.byKey(const ValueKey('register-pick-location')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('location-picker-retry')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('location-picker-confirm')));
        await tester.pumpAndSettle();

        // Manual locality field appears when geocoding fails.
        expect(find.byKey(const ValueKey('register-locality')), findsOneWidget);
        await enter(tester, 'locality', 'مديرية القاهرة');

        // Changing location with working geocoding preserves manual governorate
        // and clears only manual locality.
        failGeocoding = false;
        await tester.tap(find.byKey(const ValueKey('register-change-location')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('location-picker-confirm')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('register-administrative_area-تعز')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('register-locality')), findsNothing);
        await advance(tester); // -> Review
        await advance(tester); // Submit
        expect(repository.submissions, hasLength(1));
        expect(repository.submissions.single['administrative_area'], 'تعز');
        expect(repository.submissions.single['locality'], 'عدن');
        expect(repository.submissions.single.containsKey('district'), isFalse);
        expect(
          repository.submissions.single.containsKey('street_address'),
          isFalse,
        );
      },
    );

    testWidgets(
      '422 errors on location fields navigate to location step and render text',
      (tester) async {
        repository.failure = RegistrationValidationException({
          'latitude': 'خط العرض غير صالح.',
          'street_address': 'اسم الشارع طويل جداً.',
        });
        await mount(tester);
        await fillThroughReview(tester);
        await advance(tester);
        expect(find.text('المرحلة 4 من 5 — الموقع'), findsOneWidget);
        expect(find.text('خط العرض غير صالح.'), findsOneWidget);
        expect(find.text('اسم الشارع طويل جداً.'), findsOneWidget);
      },
    );

    testWidgets('422 errors return to account and clear on each field edit', (
      tester,
    ) async {
      repository.failure = RegistrationValidationException({
        'username': 'اسم المستخدم مستخدم مسبقًا.',
        'contact_value': 'رقم الهاتف مستخدم مسبقًا.',
      });
      await mount(tester);
      await fillThroughReview(tester);
      await advance(tester); // Submit -> 422 -> Account
      expect(repository.submissions, hasLength(1));
      expect(repository.submissions.single['account_type'], 'shop');
      expect(repository.submissions.single['category_id'], _categoryId);
      expect(controller.state.isAuthenticated, isFalse);
      expect(find.text('المرحلة 2 من 5 — الحساب'), findsOneWidget);

      expect(find.text('اسم المستخدم مستخدم مسبقًا.'), findsOneWidget);
      expect(find.text('رقم الهاتف مستخدم مسبقًا.'), findsOneWidget);

      await enter(tester, 'username', 'anotherShop123');
      expect(find.text('اسم المستخدم مستخدم مسبقًا.'), findsNothing);
      expect(find.text('رقم الهاتف مستخدم مسبقًا.'), findsOneWidget);
    });

    testWidgets(
      '422 category error returns to business and shows field error',
      (tester) async {
        repository.failure = RegistrationValidationException({
          'category_id': 'فئة النشاط غير متاحة حاليًا.',
        });
        await mount(tester);
        await fillThroughReview(tester, supplier: true);
        await advance(tester);
        expect(repository.submissions, hasLength(1));
        expect(repository.submissions.single['account_type'], 'supplier');
        expect(
          repository.submissions.single.containsKey('location_type'),
          isFalse,
        );
        expect(find.text('المرحلة 3 من 5 — النشاط'), findsOneWidget);
        expect(find.text('فئة النشاط غير متاحة حاليًا.'), findsOneWidget);
      },
    );

    testWidgets('non-validation failure stays on review with general error', (
      tester,
    ) async {
      repository.failure = StateError('test offline failure');
      await mount(tester);
      await fillThroughReview(tester);
      await advance(tester);
      expect(repository.submissions, hasLength(1));
      expect(find.text('المرحلة 5 من 5 — المراجعة'), findsOneWidget);
      expect(
        find.text('تعذر إنشاء الحساب. تحقق من البيانات وحاول مرة أخرى.'),
        findsOneWidget,
      );
      expect(controller.state.registrationFieldErrors, isEmpty);
    });
  });
}

final class _FakeGeocodingRepository implements GeocodingRepository {
  _FakeGeocodingRepository(this.handler);

  Future<SelectedLocation> Function(double lat, double lng) handler;

  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return handler(latitude, longitude);
  }
}

final class _FakeDeviceLocationService implements DeviceLocationService {
  _FakeDeviceLocationService(this.result);

  DeviceLocationResult result;

  @override
  Future<DeviceLocationResult> getCurrentLocation() async => result;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

final class _RegistrationWidgetRepository implements AuthRepository {
  Object? failure;
  final List<Map<String, Object?>> submissions = [];

  static const _user = AuthUserEntity(
    id: '33333333-3333-4333-8333-333333333333',
    username: 'shop123',
    displayName: 'مستخدم تجريبي',
    status: 'active',
    lastLoginAt: null,
    contacts: <AuthContactEntity>[],
  );
  static const _session = AuthSessionEntity(user: _user);

  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() async {
    return [
      (id: _categoryId, name: 'المستلزمات الطبية'),
      (id: _otherCategoryId, name: 'الأواني المنزلية'),
    ];
  }

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async {
    submissions.add(Map<String, Object?>.of(payload));
    final error = failure;
    if (error != null) {
      throw error;
    }
    return _session;
  }

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async => _session;

  @override
  Future<AuthSessionEntity?> restoreSession() async => null;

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
