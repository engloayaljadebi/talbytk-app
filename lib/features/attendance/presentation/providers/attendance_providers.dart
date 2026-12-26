import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:talbytk/core/database/database_provider.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_outbox_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_admin_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_push_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_full_restore_coordinator.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_auto_check_out_service.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_management_helper.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_kiosk_controller.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/auth/presentation/providers/account_session_fence_provider.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/auth/presentation/states/auth_state.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';

final attendanceContextLocalDataSourceProvider =
    Provider<AttendanceContextLocalDataSource>((ref) {
      return AttendanceContextLocalDataSource(ref.watch(appDatabaseProvider));
    });

final attendanceLocalDataSourceProvider = Provider<AttendanceLocalDataSource>((
  ref,
) {
  return AttendanceLocalDataSource(ref.watch(appDatabaseProvider));
});

final attendanceSnapshotLocalDataSourceProvider =
    Provider<AttendanceSnapshotLocalDataSource>((ref) {
      return AttendanceSnapshotLocalDataSource(ref.watch(appDatabaseProvider));
    });

final attendanceHistoryLocalDataSourceProvider =
    Provider<AttendanceHistoryLocalDataSource>((ref) {
      return AttendanceHistoryLocalDataSource(ref.watch(appDatabaseProvider));
    });

final attendanceManagementLocalDataSourceProvider =
    Provider<AttendanceManagementLocalDataSource>((ref) {
      return AttendanceManagementLocalDataSource(
        ref.watch(appDatabaseProvider),
      );
    });

final attendanceOutboxLocalDataSourceProvider =
    Provider<AttendanceOutboxLocalDataSource>((ref) {
      return AttendanceOutboxLocalDataSource(ref.watch(appDatabaseProvider));
    });

final attendanceRemoteDataSourceProvider = Provider<AttendanceRemoteDataSource>(
  (ref) {
    return AttendanceRemoteDataSource(ref.watch(generatedApiClientProvider));
  },
);

final attendanceFullRestoreCoordinatorProvider =
    Provider<AttendanceFullRestoreCoordinator>((ref) {
      return AttendanceFullRestoreCoordinator(
        remoteDataSource: ref.watch(attendanceRemoteDataSourceProvider),
        localDataSource: ref.watch(attendanceHistoryLocalDataSourceProvider),
      );
    });

final attendanceAdminRemoteDataSourceProvider =
    Provider<AttendanceAdminRemoteDataSource>((ref) {
      return AttendanceAdminRemoteDataSource(
        ref.watch(generatedApiClientProvider),
      );
    });

final attendancePushRemoteDataSourceProvider =
    Provider<AttendancePushRemoteDataSource>((ref) {
      return AttendancePushRemoteDataSource(
        ref.watch(generatedApiClientProvider),
      );
    });

final attendancePinVerifierProvider = Provider<AttendancePinVerifier>((ref) {
  return AttendancePinVerifier(ref.watch(secureKeyValueStoreProvider));
});

final attendancePinCredentialManagerProvider =
    Provider<AttendancePinCredentialManager>((ref) {
      return AttendancePinCredentialManager(
        ref.watch(secureKeyValueStoreProvider),
      );
    });

final attendancePinManagementHelperProvider =
    Provider<AttendancePinManagementHelper>((ref) {
      return AttendancePinManagementHelper(
        pinCredentialManager: ref.watch(attendancePinCredentialManagerProvider),
      );
    });

final attendanceSyncCoordinatorProvider = Provider<AttendanceSyncCoordinator>((
  ref,
) {
  return AttendanceSyncCoordinator(
    ref.watch(appDatabaseProvider),
    ref.watch(generatedApiClientProvider),
  );
});

final attendanceSyncPreferencesProvider = Provider<AttendanceSyncPreferences>((
  ref,
) {
  return AttendanceSyncPreferences.platform();
});

final attendanceAutoCheckOutServiceProvider =
    Provider<AttendanceAutoCheckOutService>((ref) {
      return AttendanceAutoCheckOutService(
        database: ref.watch(appDatabaseProvider),
        preferences: ref.watch(attendanceSyncPreferencesProvider),
      );
    });

final attendanceAutoSyncDriverProvider =
    ChangeNotifierProvider<AttendanceAutoSyncDriver>((ref) {
      final driver = AttendanceAutoSyncDriver(
        database: ref.watch(appDatabaseProvider),
        sessionFence: ref.watch(accountSessionFenceProvider),
        coordinator: ref.watch(attendanceSyncCoordinatorProvider),
        preferences: ref.watch(attendanceSyncPreferencesProvider),
        autoCheckOutService: ref.watch(attendanceAutoCheckOutServiceProvider),
      );

      final initialAuth = ref.read(authProvider).state;
      if (initialAuth.isAuthenticated) {
        driver.onSessionRestored();
      }

      ref.listen<AuthState>(authProvider.select((c) => c.state), (
        previous,
        current,
      ) {
        final prevUserId = previous?.user?.id;
        final currUserId = current.user?.id;

        if (!current.isAuthenticated ||
            (prevUserId != null &&
                currUserId != null &&
                prevUserId != currUserId)) {
          driver.onAccountChangedOrSignedOut();
        }

        if (current.isAuthenticated && previous?.isAuthenticated != true) {
          if (previous?.status == AuthStatus.restoring ||
              previous?.status == AuthStatus.initial) {
            driver.onSessionRestored();
          } else {
            driver.onLoginSucceeded();
          }
        }
      });

      return driver;
    });

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final pinVerifier = ref.watch(attendancePinVerifierProvider);
  return AttendanceRepository(
    database: ref.watch(appDatabaseProvider),
    verifyPin: pinVerifier.verify,
    autoCheckOutService: ref.watch(attendanceAutoCheckOutServiceProvider),
  );
});

final attendanceKioskControllerProvider =
    ChangeNotifierProvider.autoDispose<AttendanceKioskController>((ref) {
      final controller = AttendanceKioskController(
        database: ref.watch(appDatabaseProvider),
        sessionFence: ref.watch(accountSessionFenceProvider),
        repository: ref.watch(attendanceRepositoryProvider),
        remoteDataSource: ref.watch(attendanceRemoteDataSourceProvider),
        snapshotLocalDataSource: ref.watch(
          attendanceSnapshotLocalDataSourceProvider,
        ),
        historyLocalDataSource: ref.watch(
          attendanceHistoryLocalDataSourceProvider,
        ),
        fullRestoreCoordinator: ref.watch(
          attendanceFullRestoreCoordinatorProvider,
        ),
        pinCredentialManager: ref.watch(attendancePinCredentialManagerProvider),
        pinManagementHelper: ref.watch(attendancePinManagementHelperProvider),
        autoSyncDriver: ref.read(attendanceAutoSyncDriverProvider),
        autoCheckOutService: ref.watch(attendanceAutoCheckOutServiceProvider),
        preferences: ref.watch(attendanceSyncPreferencesProvider),
        readCurrentUser: () => ref.read(authProvider).state.user,
        readLoadedBusinesses: () =>
            ref.read(businessControllerProvider).state.businesses,
      );

      ref.listen<AuthState>(authProvider.select((c) => c.state), (
        previous,
        current,
      ) {
        final prevUserId = previous?.user?.id;
        final currUserId = current.user?.id;
        if (!current.isAuthenticated ||
            (prevUserId != null &&
                currUserId != null &&
                prevUserId != currUserId)) {
          controller.resetOnAccountChange();
        }
      });

      return controller;
    });

final attendanceManagementControllerProvider =
    ChangeNotifierProvider.autoDispose<AttendanceManagementController>((ref) {
      final controller = AttendanceManagementController(
        database: ref.watch(appDatabaseProvider),
        sessionFence: ref.watch(accountSessionFenceProvider),
        localDataSource: ref.watch(attendanceManagementLocalDataSourceProvider),
        remoteDataSource: ref.watch(attendanceRemoteDataSourceProvider),
        adminRemoteDataSource: ref.watch(
          attendanceAdminRemoteDataSourceProvider,
        ),
        snapshotLocalDataSource: ref.watch(
          attendanceSnapshotLocalDataSourceProvider,
        ),
        historyLocalDataSource: ref.watch(
          attendanceHistoryLocalDataSourceProvider,
        ),
        fullRestoreCoordinator: ref.watch(
          attendanceFullRestoreCoordinatorProvider,
        ),
        pinCredentialManager: ref.watch(attendancePinCredentialManagerProvider),
        pinManagementHelper: ref.watch(attendancePinManagementHelperProvider),
        autoSyncDriver: ref.read(attendanceAutoSyncDriverProvider),
        readCurrentUser: () => ref.read(authProvider).state.user,
        readLoadedBusinesses: () =>
            ref.read(businessControllerProvider).state.businesses,
      );

      ref.listen<AuthState>(authProvider.select((c) => c.state), (
        previous,
        current,
      ) {
        final prevUserId = previous?.user?.id;
        final currUserId = current.user?.id;
        if (!current.isAuthenticated ||
            (prevUserId != null &&
                currUserId != null &&
                prevUserId != currUserId)) {
          controller.resetOnAccountChange();
        }
      });

      return controller;
    });

/// Exposes a cached Kiosk business ID for [ownerUserId] so AccountPage keeps
/// the Kiosk entry reachable when reopened offline before businesses load.
final cachedKioskBusinessIdProvider = FutureProvider.family<String?, String>((
  ref,
  ownerUserId,
) async {
  try {
    final db = ref.watch(appDatabaseProvider);
    final row =
        await (db.select(db.businessLocationCacheRecords)
              ..where((t) => t.ownerUserId.equals(ownerUserId))
              ..limit(1))
            .getSingleOrNull();
    return row?.businessId;
  } catch (_) {
    return null;
  }
});

/// Resolves cached manager/owner attendance access for [ownerUserId] (and
/// optional preferred business) so AccountPage shows the management entry
/// offline while hiding it for `staff`-only memberships.
final cachedAttendanceManagerBusinessIdProvider =
    FutureProvider.family<String?, ({String ownerUserId, String? businessId})>((
      ref,
      arg,
    ) async {
      try {
        final local = ref.watch(attendanceManagementLocalDataSourceProvider);
        return await local.findCachedManagerBusinessId(
          ownerUserId: arg.ownerUserId,
          preferredBusinessId: arg.businessId,
        );
      } catch (_) {
        return null;
      }
    });

/// Returns `true` when [BusinessMembershipCacheRecords] confirms the user holds
/// only a non-manager (`staff`) membership for the selected business.
final cachedAttendanceIsStaffOnlyProvider =
    FutureProvider.family<bool, ({String ownerUserId, String businessId})>((
      ref,
      arg,
    ) async {
      try {
        final local = ref.watch(attendanceManagementLocalDataSourceProvider);
        return await local.isCachedStaffOnly(
          ownerUserId: arg.ownerUserId,
          businessId: arg.businessId,
        );
      } catch (_) {
        return false;
      }
    });
