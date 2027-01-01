import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/database/database_provider.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:talbytk/core/router/app_router.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_screen.dart';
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
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';

import '../../../../widget_test.dart' show FakeSecureKeyValueStore;
import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int n) =>
    '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final class _FakeAuthRepo implements AuthRepository {
  _FakeAuthRepo(this.session);
  final AuthSessionEntity session;

  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() async =>
      const [];

  @override
  Future<AuthUserEntity> getCurrentUser() async => session.user;

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async => session;

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async => session;

  @override
  Future<AuthSessionEntity?> restoreSession() async => session;

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async => session.user;
}

final class _FakeBusinessRepo implements BusinessRepository {
  _FakeBusinessRepo(this.items);
  final List<BusinessEntity> items;

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => items;

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError('createBusiness not used here.');
  }
}

void main() {
  final ownerId = _id(1);
  final businessId = _id(10);
  final membershipId = _id(20);
  final locationId = _id(30);

  late AppDatabase db;
  late GeneratedApiClient client;
  late FakeSecureKeyValueStore store;
  late AuthController authController;
  late BusinessController businessController;

  Future<void> seedKioskOfflineData() async {
    final now = DateTime.now().toUtc();
    final expires = now.add(const Duration(hours: 24));
    await db
        .into(db.businessLocationCacheRecords)
        .insert(
          BusinessLocationCacheRecordsCompanion.insert(
            ownerUserId: ownerId,
            businessId: businessId,
            locationId: locationId,
            timezone: 'UTC',
            name: 'الفرع الرئيسي',
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: ownerId,
            businessMembershipId: membershipId,
            userId: ownerId,
            businessId: businessId,
            status: 'active',
            roleCodesJson: jsonEncode(['owner']),
            joinedAt: DateTime.utc(2026, 1, 1),
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
    await db
        .into(db.employeeWorkScheduleRecords)
        .insert(
          EmployeeWorkScheduleRecordsCompanion.insert(
            id: _id(90),
            ownerUserId: ownerId,
            businessMembershipId: membershipId,
            businessLocationId: locationId,
            dayOfWeek: now.weekday,
            startsAt: const Value('00:00:00'),
            endsAt: const Value('23:59:59'),
            effectiveFrom: '2020-01-01',
            createdAt: now,
            updatedAt: now,
          ),
        );

    final salt = List<int>.generate(32, (i) => i + 1);
    final key = await Pbkdf2.hmacSha256(
      iterations: attendancePinIterations,
      bits: 256,
    ).deriveKeyFromPassword(password: '1234', nonce: salt);
    final verifier = await key.extractBytes();
    await store.write(
      key: AttendancePinVerifier.storageKey(
        ownerUserId: ownerId,
        businessId: businessId,
        membershipId: membershipId,
      ),
      value: jsonEncode({
        'schema': 1,
        'owner_user_id': ownerId,
        'business_id': businessId,
        'membership_id': membershipId,
        'iterations': attendancePinIterations,
        'pin_version': 1,
        'expires_at_ms': expires.millisecondsSinceEpoch,
        'last_seen_ms': now.millisecondsSinceEpoch,
        'failed_attempts': 0,
        'locked_until_ms': 0,
        'salt': base64Encode(salt),
        'verifier': base64Encode(verifier),
      }),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    store = FakeSecureKeyValueStore();
    final session = makeSession(ownerId);
    authController = AuthController(
      AuthUseCase(_FakeAuthRepo(session)),
      autoRestore: false,
    );
    await authController.restoreSession();

    businessController = BusinessController(
      BusinessUseCase(
        _FakeBusinessRepo([BusinessEntity(id: businessId, name: 'متجر طلبيتك')]),
      ),
    );
    await businessController.loadBusinesses();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'AttendanceKioskScreen renders RTL controls and punches offline check-in',
    (tester) async {
      await tester.runAsync(seedKioskOfflineData);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            generatedApiClientProvider.overrideWithValue(client),
            secureKeyValueStoreProvider.overrideWithValue(store),
            authProvider.overrideWith((ref) => authController),
            businessControllerProvider.overrideWith((ref) {
              ref.keepAlive();
              return businessController;
            }),
          ],
          child: MaterialApp(
            home: AttendanceKioskScreen(initialBusinessId: businessId),
          ),
        ),
      );

      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('جهاز الحضور والانصراف (Kiosk)'), findsOneWidget);
      expect(find.byKey(const ValueKey('attendance-pin')), findsOneWidget);
      expect(find.byKey(const ValueKey('attendance-check-in')), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('attendance-pin')), '1234');
      await tester.ensureVisible(
        find.byKey(const ValueKey('attendance-check-in')),
      );
      await tester.tap(find.byKey(const ValueKey('attendance-check-in')));
      await tester.pump();
      for (var i = 0; i < 120; i++) {
        if (find.text('تم حفظ الحضور محلياً.').evaluate().isNotEmpty) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('تم حفظ الحضور محلياً.'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('appRouterProvider navigates authenticated user to /attendance/kiosk', (
    tester,
  ) async {
    String? capturedBusinessId;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => authController),
          mainRoutePageFactoryProvider.overrideWithValue(
            () => const Scaffold(body: Text('Main Placeholder')),
          ),
          attendanceKioskRoutePageFactoryProvider.overrideWithValue((
            initialBusinessId,
          ) {
            capturedBusinessId = initialBusinessId;
            return const Scaffold(body: Text('Kiosk Route Target'));
          }),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp.router(routerConfig: ref.watch(appRouterProvider));
          },
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Main Placeholder'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.text('Main Placeholder')),
    );
    container
        .read(appRouterProvider)
        .push('${RouteNames.attendanceKiosk}?businessId=$businessId');
    await tester.pumpAndSettle();

    expect(find.text('Kiosk Route Target'), findsOneWidget);
    expect(capturedBusinessId, businessId);
  });
}
