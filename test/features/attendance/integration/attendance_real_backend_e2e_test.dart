import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/database/database_provider.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/controllers/business_controller.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';

import '../../../widget_test.dart' show FakeSecureKeyValueStore;

final class _LiveBusinessRepo implements BusinessRepository {
  _LiveBusinessRepo(this.items);
  final List<BusinessEntity> items;

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => items;

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError('createBusiness not used here.');
  }
}

void main() {
  final liveBaseUrl = Platform.environment['TALBYTK_LIVE_E2E_URL'];
  final metaJson = Platform.environment['TALBYTK_LIVE_E2E_META'];

  test(
    'real HTTP end-to-end attendance flow against live Laravel + PostgreSQL',
    () async {
      // Allow real TCP HTTP calls inside this live-backend E2E test.
      final previousOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() {
        HttpOverrides.global = previousOverrides;
      });

      final meta = Map<String, dynamic>.from(jsonDecode(metaJson!) as Map);
      final businessId = meta['business_id'] as String;
      final staffMembershipId = meta['staff_membership_id'] as String;
      final workDate = meta['work_date'] as String;

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final secureStore = FakeSecureKeyValueStore();
      final client = GeneratedApiClient.create(baseUrl: liveBaseUrl!);

      late ProviderContainer container;
      SharedPreferences.setMockInitialValues({});
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final authRepo = Provider((ref) => ref.read(authRepositoryProvider));
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          generatedApiClientProvider.overrideWithValue(client),
          secureKeyValueStoreProvider.overrideWithValue(secureStore),
          businessControllerProvider.overrideWith(
            (ref) => BusinessController(
              BusinessUseCase(
                _LiveBusinessRepo([
                  BusinessEntity(id: businessId, name: 'E2E Attendance Mart'),
                ]),
              ),
            ),
          ),
        ],
      );

      await container.read(businessControllerProvider).loadBusinesses();
      final authController = container.read(authProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // 1. Real Sanctum login against Laravel.
      // Verify the raw AuthUseCase call first so any transport/contract error
      // is surfaced clearly if login returns false.
      try {
        final loggedIn = await authController.login(
          login: 'e2e_manager',
          password: 'E2eTestPass123!',
          deviceName: 'e2e-test-runner',
        );
        if (!loggedIn) {
          await container
              .read(authUseCaseProvider)
              .login(
                login: 'e2e_manager',
                password: 'E2eTestPass123!',
                deviceName: 'e2e-test-runner',
              );
        }
        expect(loggedIn, isTrue);
      } catch (e, st) {
        fail('Live login failed: $e\n$st');
      }
      expect(authController.state.isAuthenticated, isTrue);

      final kioskSub = container.listen(
        attendanceKioskControllerProvider,
        (_, _) {},
      );
      addTearDown(kioskSub.close);
      final kiosk = container.read(attendanceKioskControllerProvider);
      final autoSync = container.read(attendanceAutoSyncDriverProvider);
      final remote = container.read(attendanceRemoteDataSourceProvider);

      // 2. Real GET /snapshot from Laravel -> Drift v18 cache.
      await kiosk.initialize(initialBusinessId: businessId);
      expect(kiosk.state.isManagerAuthorized, isTrue);
      expect(kiosk.state.employees, hasLength(2));

      kiosk.selectEmployee(staffMembershipId);
      expect(
        kiosk.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.missing,
      );

      // 3. Assign the local PIN without calling Laravel's legacy PIN API.
      await kiosk.setSelectedEmployeePin('2580');
      expect(
        kiosk.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.active,
      );

      // 4. Wrong PIN is rejected locally without hitting Outbox.
      await expectLater(
        () => kiosk.checkInWithPin('9999'),
        throwsA(isA<StateError>()),
      );
      expect(await autoSync.hasDuePendingOperations(), isFalse);

      // 5. Real local check-in + automatic POST /events sync + receipt ACK.
      await kiosk.checkInWithPin('2580');
      expect(
        kiosk.state.selectedEmployee!.kioskStatus,
        AttendanceKioskStatus.checkedIn,
      );

      // Wait for debounced auto-sync cycle against live Laravel.
      for (var i = 0; i < 40; i++) {
        if (autoSync.state.status == AttendanceAutoSyncStatus.succeeded &&
            !(await autoSync.hasDuePendingOperations())) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(autoSync.state.status, AttendanceAutoSyncStatus.succeeded);
      expect(await autoSync.hasDuePendingOperations(), isFalse);

      // 6. Wait >1s (second precision) then perform real check-out + auto-sync.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await kiosk.checkOutWithPin('2580');
      expect(
        kiosk.state.selectedEmployee!.kioskStatus,
        AttendanceKioskStatus.checkedOut,
      );

      for (var i = 0; i < 40; i++) {
        if (!autoSync.state.isSyncing &&
            autoSync.state.status == AttendanceAutoSyncStatus.succeeded &&
            !(await autoSync.hasDuePendingOperations())) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(autoSync.state.status, AttendanceAutoSyncStatus.succeeded);
      expect(await autoSync.hasDuePendingOperations(), isFalse);

      // 7. Real GET /history confirms the approved backup record + its receipts.
      final lease = AccountSessionFence(
        () => authController.state.session,
      ).capture();
      final history = await remote.fetchHistory(
        lease: lease,
        businessId: businessId,
        fromWorkDate: workDate,
        toWorkDate: workDate,
      );
      expect(history.recordCount, 1);
      final serverRecord = history.records.single;
      expect(serverRecord.requiresReview, isFalse);
      expect(serverRecord.checkInTimeTrusted, isTrue);
      expect(serverRecord.checkOutTimeTrusted, isTrue);
      expect(serverRecord.checkInAt, isNotNull);
      expect(serverRecord.checkOutAt, isNotNull);
      expect(serverRecord.receipts, hasLength(2));

      // 8. Revoke the local verifier without calling Laravel's legacy PIN API.
      await kiosk.revokeSelectedEmployeePin();
      expect(
        kiosk.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.missing,
      );

      // 9. Real logout revokes Sanctum token.
      await authController.logout();
      expect(authController.state.isAuthenticated, isFalse);
      expect(authRepo, isNotNull);
    },
    skip: liveBaseUrl == null || metaJson == null
        ? 'Requires TALBYTK_LIVE_E2E_URL and TALBYTK_LIVE_E2E_META.'
        : false,
  );
}
