import 'dart:convert';

import 'package:dio/dio.dart';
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
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/features/account/presentation/pages/account_page.dart';
import 'package:talbytk/features/account/presentation/providers/account_business_approvals_provider.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_management_screen.dart';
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

String _id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final class _FakeAuthRepo implements AuthRepository {
  _FakeAuthRepo(this.session);
  final AuthSessionEntity session;

  @override
  Future<List<({String id, String name})>>
  fetchRegistrationCategories() async => const [];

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
  final staffUserId = _id(2);
  final businessId = _id(10);
  final mgrMemberId = _id(20);
  final locationId = _id(30);

  late AppDatabase db;
  late GeneratedApiClient client;
  late FakeSecureKeyValueStore store;

  Future<void> seedCache({
    required String userId,
    required List<String> roles,
  }) async {
    final now = DateTime.now().toUtc();
    final expires = now.add(const Duration(hours: 24));
    await db
        .into(db.businessLocationCacheRecords)
        .insert(
          BusinessLocationCacheRecordsCompanion.insert(
            ownerUserId: userId,
            businessId: businessId,
            locationId: locationId,
            timezone: 'Asia/Aden',
            name: 'مركز الاختبار',
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: userId,
            businessMembershipId: mgrMemberId,
            userId: userId,
            businessId: businessId,
            status: 'active',
            roleCodesJson: jsonEncode(roles),
            joinedAt: now,
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
  }

  Future<void> seedPendingRecord({required String userId}) async {
    final now = DateTime.now().toUtc();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final pendingId = _id(99);
    await db
        .into(db.attendanceRecords)
        .insert(
          AttendanceRecordsCompanion.insert(
            id: pendingId,
            ownerUserId: userId,
            serverAttendanceId: const Value(null),
            businessMembershipId: mgrMemberId,
            businessLocationId: locationId,
            timezoneAtEvent: 'Asia/Aden',
            workDate: today,
            checkInReportedAt: Value(now),
            checkInSource: 'kiosk',
            requiresReview: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.syncOperations)
        .insert(
          SyncOperationsCompanion.insert(
            id: 'attendance:check_in:$pendingId',
            ownerUserId: Value(userId),
            entityType: 'attendance',
            entityId: pendingId,
            operation: 'check_in',
            payloadJson: '{}',
            createdAt: now,
          ),
        );
  }

  ProviderContainer buildContainer({
    required AuthSessionEntity session,
    required List<BusinessEntity> businesses,
  }) {
    final authController = AuthController(
      AuthUseCase(_FakeAuthRepo(session)),
      autoRestore: false,
    );
    final businessController = BusinessController(
      BusinessUseCase(_FakeBusinessRepo(businesses)),
    );
    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        generatedApiClientProvider.overrideWithValue(client),
        secureKeyValueStoreProvider.overrideWithValue(store),
        authProvider.overrideWith((_) => authController),
        businessControllerProvider.overrideWith((_) => businessController),
        accountBusinessApprovalsProvider.overrideWith((ref, id) async => {}),
      ],
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = FakeSecureKeyValueStore();
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('fictional-test-token');
    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          );
        },
      ),
    );
  });

  tearDown(() async {
    client.client.dio.close(force: true);
    await db.close();
  });

  testWidgets(
    'AttendanceManagementScreen renders 3 tabs in 360px RTL Dark Mode and disables review on pending local records',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.runAsync(() async {
        await seedCache(userId: ownerId, roles: ['manager']);
        await seedPendingRecord(userId: ownerId);
      });

      final container = buildContainer(
        session: makeSession(ownerId),
        businesses: [
          BusinessEntity(
            id: businessId,
            name: 'شركة الاختبار',
            roleCodes: ['manager'],
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(authProvider).restoreSession();
      await container.read(businessControllerProvider).loadBusinesses();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: ThemeData.dark(useMaterial3: true),
            themeMode: ThemeMode.dark,
            home: AttendanceManagementScreen(
              initialBusinessId: businessId,
              initialTab: 'review',
            ),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      expect(find.text('إدارة الحضور والسجلات'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('attendance-sync-sheet-button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('attendance-management-sync-now')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-sync-interval')),
        findsOneWidget,
      );
      expect(find.text('آخر مزامنة ناجحة: لم تتم بعد'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('attendance-full-restore')),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.byKey(const ValueKey('attendance-full-restore'))),
      ).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('السجل'), findsOneWidget);
      expect(find.text('المراجعة'), findsOneWidget);
      expect(find.text('الجداول والإجازات'), findsOneWidget);

      // On Review tab: pending record disables action buttons.
      final approveFinder = find.byKey(ValueKey('review-approve-${_id(99)}'));
      expect(approveFinder, findsOneWidget);
      final approveBtn = tester.widget<ButtonStyleButton>(approveFinder);
      expect(approveBtn.onPressed, isNull);
      expect(find.textContaining('بانتظار المزامنة'), findsWidgets);

      // Switch to History tab and verify monthly report & preset chips render cleanly.
      await tester.tap(find.text('السجل'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('attendance-preset-current-month')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-preset-previous-month')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-preset-last-14')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-period-report-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('report-business-open-days')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('report-business-open-hours')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Switch to Calendar tab and verify no overflow.
      await tester.tap(find.text('الجداول والإجازات'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('attendance-add-employee')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-add-schedule')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-add-leave')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('attendance-add-employee')),
      );
      await tester.tap(find.byKey(const ValueKey('attendance-add-employee')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('attendance-create-employee-name')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-create-employee-username')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-create-employee-password')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('attendance-create-employee-role')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('attendance-create-employee-submit')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'AccountPage shows management entry offline for manager and hides it for staff',
    (tester) async {
      await tester.runAsync(() async {
        await seedCache(userId: ownerId, roles: ['manager']);
        await seedCache(userId: staffUserId, roles: ['staff']);
      });

      // 1) Manager offline (businesses list empty -> relies on BusinessMembershipCacheRecords)
      final mgrContainer = buildContainer(
        session: makeSession(ownerId),
        businesses: const [],
      );
      await mgrContainer.read(authProvider).restoreSession();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: mgrContainer,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: AccountPage(),
            ),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('جهاز الحضور (Kiosk)'), findsOneWidget);
      expect(find.text('إدارة الحضور والسجلات'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      mgrContainer.dispose();

      // 2) Staff online & offline: management entry must be completely hidden.
      final staffContainer = buildContainer(
        session: makeSession(staffUserId),
        businesses: [
          BusinessEntity(
            id: businessId,
            name: 'شركة الاختبار',
            roleCodes: ['staff'],
          ),
        ],
      );
      await staffContainer.read(authProvider).restoreSession();
      await staffContainer.read(businessControllerProvider).loadBusinesses();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: staffContainer,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: AccountPage(),
            ),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('إدارة الحضور والسجلات'), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      staffContainer.dispose();
    },
  );
}
