import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/database/database_provider.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';

import '../../../../widget_test.dart' show FakeSecureKeyValueStore;
import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

Future<void> waitForAttendanceSync(AttendanceAutoSyncDriver driver) async {
  final completed = Completer<void>();

  void listener() {
    final status = driver.state.status;
    if (status != AttendanceAutoSyncStatus.idle &&
        status != AttendanceAutoSyncStatus.syncing &&
        !completed.isCompleted) {
      completed.complete();
    }
  }

  driver.addListener(listener);

  try {
    listener();

    await completed.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        throw TimeoutException(
          'Attendance sync did not finish. Status: ${driver.state.status}; '
          'Reason: ${driver.state.lastFailureReason}',
        );
      },
    );

    expect(
      driver.state.status,
      AttendanceAutoSyncStatus.succeeded,
      reason: 'Sync failure: ${driver.state.lastFailureReason}',
    );
  } finally {
    driver.removeListener(listener);
  }
}

String _id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.apiClient);

  final GeneratedApiClient apiClient;
  AuthSessionEntity? restoredSession;
  AuthSessionEntity? loginSession;

  @override
  Future<List<({String id, String name})>>
  fetchRegistrationCategories() async => const [];

  @override
  Future<AuthUserEntity> getCurrentUser() async =>
      (loginSession ?? restoredSession)!.user;

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async {
    apiClient.setAccessToken('login-token');
    return loginSession!;
  }

  @override
  Future<void> logout() async {
    apiClient.clearAccessToken();
  }

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthSessionEntity?> restoreSession() async {
    if (restoredSession != null) {
      apiClient.setAccessToken('restored-token');
    }
    return restoredSession;
  }

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async {
    return (loginSession ?? restoredSession)!.user;
  }
}

void main() {
  final ownerId = _id(1);
  final businessId = _id(2);
  final memberId = _id(3);
  final locationId = _id(4);
  final serverAttendanceId = _id(6);

  late AppDatabase db;
  late GeneratedApiClient client;
  late FakeSecureKeyValueStore secureStore;
  late _FakeAuthRepository fakeAuthRepo;
  late AuthController authController;
  late ProviderContainer container;
  late int historyCalls;
  late int syncCalls;

  Future<void> seedActiveContext() async {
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
            name: 'Main Branch',
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: ownerId,
            businessMembershipId: memberId,
            userId: ownerId,
            businessId: businessId,
            status: 'active',
            roleCodesJson: jsonEncode(['owner']),
            joinedAt: DateTime.utc(2026, 1, 1),
            cacheExpiresAt: expires,
            lastSyncedAt: now,
          ),
        );
    final weekday = now.weekday;
    await db
        .into(db.employeeWorkScheduleRecords)
        .insert(
          EmployeeWorkScheduleRecordsCompanion.insert(
            id: _id(99),
            ownerUserId: ownerId,
            businessMembershipId: memberId,
            businessLocationId: locationId,
            dayOfWeek: weekday,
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
    final hash = await key.extractBytes();
    final storageKey = AttendancePinVerifier.storageKey(
      ownerUserId: ownerId,
      businessId: businessId,
      membershipId: memberId,
    );
    await secureStore.write(
      key: storageKey,
      value: jsonEncode({
        'schema': 1,
        'owner_user_id': ownerId,
        'business_id': businessId,
        'membership_id': memberId,
        'iterations': attendancePinIterations,
        'pin_version': 1,
        'expires_at_ms': expires.millisecondsSinceEpoch,
        'last_seen_ms': now.millisecondsSinceEpoch,
        'failed_attempts': 0,
        'locked_until_ms': 0,
        'salt': base64Encode(salt),
        'verifier': base64Encode(hash),
      }),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    secureStore = FakeSecureKeyValueStore();
    fakeAuthRepo = _FakeAuthRepository(client);
    authController = AuthController(
      AuthUseCase(fakeAuthRepo),
      autoRestore: false,
    );
    historyCalls = 0;
    syncCalls = 0;

    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.method == 'GET' && options.path.endsWith('/history')) {
            historyCalls++;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'schema_version': 1,
                  'complete': true,
                  'business_id': businessId,
                  'owner_user_id': ownerId,
                  'generated_at': '2026-12-06T12:00:00Z',
                  'record_count': 0,
                  'records': <Object>[],
                  'from_work_date': options.queryParameters['from_work_date'],
                  'to_work_date': options.queryParameters['to_work_date'],
                },
              ),
            );
            return;
          }
          if (options.method == 'POST' && options.path.endsWith('/events')) {
            syncCalls++;
            final body = Map<String, Object?>.from(options.data as Map);
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'idempotency_key': body['idempotency_key'],
                  'client_attendance_id': body['client_attendance_id'],
                  'server_attendance_id': serverAttendanceId,
                  'server_event_id': '99999999-9999-4999-8999-999999999999',
                  'sequence': 1,
                  'payload_sha256':
                      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
                  'operation': body['operation'],
                  'accepted_version': 1,
                  'replayed': false,
                  'accepted_at': DateTime.now()
                      .toUtc()
                      .add(const Duration(seconds: 1))
                      .toIso8601String()
                      .replaceFirst(RegExp(r'\.\d+Z$'), 'Z'),
                },
              ),
            );
            return;
          }
          handler.reject(DioException(requestOptions: options));
        },
      ),
    );

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        generatedApiClientProvider.overrideWithValue(client),
        secureKeyValueStoreProvider.overrideWithValue(secureStore),
        authProvider.overrideWith((ref) => authController),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('login transition triggers due attendance sync automatically', () async {
    await seedActiveContext();
    final session = makeSession(ownerId);
    final fence = AccountSessionFence(() => session);
    await AttendanceLocalDataSource(db).persistValidatedCheckIn(
      lease: fence.capture(),
      id: _id(5),
      membershipId: memberId,
      locationId: locationId,
      timezone: 'UTC',
      workDate: '2026-12-06',
      reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
    );

    final driver = container.read(attendanceAutoSyncDriverProvider);
    fakeAuthRepo.loginSession = session;

    final ok = await authController.login(
      login: 'manager',
      password: 'secret',
      deviceName: 'test-device',
    );
    expect(ok, isTrue);

    await waitForAttendanceSync(driver);
    expect(historyCalls, 2);
    expect(syncCalls, 1);
    expect(driver.state.status, AttendanceAutoSyncStatus.succeeded);
  });

  test(
    'session restore makes zero network calls when attendance outbox is empty',
    () async {
      fakeAuthRepo.restoredSession = makeSession(ownerId);
      container.read(attendanceAutoSyncDriverProvider);

      await authController.restoreSession();
      await Future<void>.delayed(const Duration(milliseconds: 450));

      expect(historyCalls, 0);
      expect(syncCalls, 0);
    },
  );

  test('check-in is saved locally until an explicit sync trigger', () async {
    await seedActiveContext();
    fakeAuthRepo.restoredSession = makeSession(ownerId);
    await authController.restoreSession();

    final repo = container.read(attendanceRepositoryProvider);
    final driver = container.read(attendanceAutoSyncDriverProvider);
    final lease = AccountSessionFence(
      () => authController.state.session,
    ).capture();

    await repo.checkIn(
      lease: lease,
      businessId: businessId,
      membershipId: memberId,
      pin: '1234',
    );

    expect(syncCalls, 0);
    expect(await driver.hasDuePendingOperations(), isTrue);

    await driver.triggerNow();
    await waitForAttendanceSync(driver);
    expect(syncCalls, 1);
    expect(driver.state.status, AttendanceAutoSyncStatus.succeeded);
    expect(await driver.hasDuePendingOperations(), isFalse);
  });
}
