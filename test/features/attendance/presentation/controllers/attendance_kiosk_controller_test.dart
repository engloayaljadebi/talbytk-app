import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_pin_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_kiosk_controller.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';

import '../../../../widget_test.dart' show FakeSecureKeyValueStore;
import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int n) =>
    '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final ownerId = _id(1);
  final staffUserId = _id(2);
  final businessId = _id(10);
  final actorMembershipId = _id(20);
  final staffMembershipId = _id(21);
  final locationId = _id(30);
  final scheduleId = _id(40);
  final serverRecordId = _id(50);

  late AppDatabase db;
  late GeneratedApiClient client;
  late FakeSecureKeyValueStore store;
  late DateTime now;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late bool serverOnline;
  late int pinVersion;
  late String currentServerPin;
  late AttendanceKioskController controller;
  late AttendanceAutoSyncDriver autoSync;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = FakeSecureKeyValueStore();
    now = DateTime.utc(2026, 12, 7, 10, 0);
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('kiosk-token');
    serverOnline = true;
    pinVersion = 1;
    currentServerPin = '4321';

    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!serverOnline) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
            return;
          }

          if (options.method == 'GET' && options.path.endsWith('/snapshot')) {
            final gen = now.toUtc().toIso8601String().replaceFirst(
              RegExp(r'\.\d+Z$'),
              'Z',
            );
            final exp = now
                .toUtc()
                .add(const Duration(hours: 24))
                .toIso8601String()
                .replaceFirst(RegExp(r'\.\d+Z$'), 'Z');
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'schema_version': 1,
                  'complete': true,
                  'business_id': businessId,
                  'owner_user_id': ownerId,
                  'actor_membership_id': actorMembershipId,
                  'generated_at': gen,
                  'expires_at': exp,
                  'location': {
                    'id': locationId,
                    'business_id': businessId,
                    'name': 'Main Branch',
                    'timezone': 'UTC',
                  },
                  'memberships': [
                    {
                      'business_membership_id': actorMembershipId,
                      'user_id': ownerId,
                      'business_id': businessId,
                      'status': 'active',
                      'joined_at': '2026-01-01T00:00:00Z',
                      'attendance_pin_version': pinVersion,
                      'pin_enrolled': true,
                      'role_codes': ['owner'],
                    },
                    {
                      'business_membership_id': staffMembershipId,
                      'user_id': staffUserId,
                      'business_id': businessId,
                      'status': 'active',
                      'display_name': 'موظف الاختبار',
                      'username': 'stafftest01',
                      'joined_at': '2026-01-01T00:00:00Z',
                      'attendance_pin_version': pinVersion,
                      'pin_enrolled': true,
                      'role_codes': ['staff'],
                    },
                  ],
                  'schedules': [
                    {
                      'id': scheduleId,
                      'business_membership_id': staffMembershipId,
                      'business_location_id': locationId,
                      'day_of_week': now.weekday,
                      'is_rest_day': false,
                      'starts_at': '00:00:00',
                      'ends_at': '23:59:59',
                      'end_day_offset': 0,
                      'effective_from': '2026-01-01',
                      'effective_to': null,
                      'version': 1,
                      'created_at': '2026-01-01T00:00:00Z',
                      'updated_at': '2026-01-01T00:00:00Z',
                    },
                  ],
                  'leaves': <Object>[],
                },
              ),
            );
            return;
          }

          if (options.method == 'GET' && options.path.endsWith('/history')) {
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'schema_version': 1,
                  'complete': true,
                  'business_id': businessId,
                  'owner_user_id': ownerId,
                  'generated_at': now.toUtc().toIso8601String().replaceFirst(
                    RegExp(r'\.\d+Z$'),
                    'Z',
                  ),
                  'record_count': 0,
                  'records': <Object>[],
                  'from_work_date': options.queryParameters['from_work_date'],
                  'to_work_date': options.queryParameters['to_work_date'],
                },
              ),
            );
            return;
          }

          if (options.method == 'POST' &&
              options.path.endsWith('/pin/provision')) {
            final body = Map<String, Object?>.from(options.data as Map);
            final pin = body['pin'] as String;
            if (pin != currentServerPin) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response<Object>(
                    requestOptions: options,
                    statusCode: 422,
                    data: {'message': 'Attendance PIN verification denied.'},
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
              return;
            }
            final salt = List<int>.generate(32, (i) => i + 3);
            final key = await Pbkdf2.hmacSha256(
              iterations: attendancePinIterations,
              bits: 256,
            ).deriveKeyFromPassword(password: pin, nonce: salt);
            final verifier = await key.extractBytes();
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'iterations': attendancePinIterations,
                  'salt': base64Encode(salt),
                  'verifier': base64Encode(verifier),
                  'schema': 1,
                  'owner_user_id': ownerId,
                  'business_id': businessId,
                  'membership_id': staffMembershipId,
                  'pin_version': pinVersion,
                  'issued_at_ms': now.millisecondsSinceEpoch,
                  'expires_at_ms': now
                      .add(const Duration(hours: 24))
                      .millisecondsSinceEpoch,
                },
              ),
            );
            return;
          }

          if (options.method == 'PUT' && options.path.endsWith('/pin')) {
            final body = Map<String, Object?>.from(options.data as Map);
            currentServerPin = body['pin'] as String;
            pinVersion++;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {'pin_version': pinVersion},
              ),
            );
            return;
          }

          if (options.method == 'DELETE' && options.path.endsWith('/pin')) {
            pinVersion++;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {'pin_version': pinVersion},
              ),
            );
            return;
          }

          if (options.method == 'POST' && options.path.endsWith('/events')) {
            final body = Map<String, Object?>.from(options.data as Map);
            final checkout = body['operation'] == 'check_out';
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'idempotency_key': body['idempotency_key'],
                  'client_attendance_id': body['client_attendance_id'],
                  'server_attendance_id': serverRecordId,
                  'operation': body['operation'],
                  'accepted_version': checkout ? 2 : 1,
                  'accepted_at': now
                      .add(const Duration(seconds: 5))
                      .toUtc()
                      .toIso8601String()
                      .replaceFirst(RegExp(r'\.\d+Z$'), 'Z'),
                  'replayed': false,
                },
              ),
            );
            return;
          }

          handler.reject(DioException(requestOptions: options));
        },
      ),
    );

    final pinVerifier = AttendancePinVerifier(store, clock: () => now);
    final coordinator = AttendanceSyncCoordinator(db, client, clock: () => now);
    autoSync = AttendanceAutoSyncDriver(
      database: db,
      sessionFence: fence,
      coordinator: coordinator,
      clock: () => now,
      debounceDelay: const Duration(milliseconds: 10),
    );
    final repo = AttendanceRepository(
      database: db,
      verifyPin: pinVerifier.verify,
      clock: () => now,
      onLocalPunchRecorded: (bId) =>
          autoSync.onLocalAttendanceRecorded(businessId: bId),
    );

    controller = AttendanceKioskController(
      database: db,
      sessionFence: fence,
      repository: repo,
      remoteDataSource: AttendanceRemoteDataSource(client),
      snapshotLocalDataSource: AttendanceSnapshotLocalDataSource(
        db,
        clock: () => now,
      ),
      pinRemoteDataSource: AttendancePinRemoteDataSource(client),
      pinCredentialManager: AttendancePinCredentialManager(
        store,
        clock: () => now,
      ),
      autoSyncDriver: autoSync,
      readCurrentUser: () => session?.user,
      readLoadedBusinesses: () => [
        BusinessEntity(id: businessId, name: 'Talbytk Mart'),
      ],
      clock: () => now,
    );
  });

  tearDown(() async {
    controller.dispose();
    autoSync.dispose();
    await db.close();
  });

  test(
    'loads snapshot, provisions PIN, punches offline check-in and check-out, and handles set/revoke',
    () async {
      await controller.initialize(initialBusinessId: businessId);

      expect(controller.state.isManagerAuthorized, isTrue);
      expect(controller.state.employees, hasLength(2));

      controller.selectEmployee(staffMembershipId);
      expect(
        controller.state.selectedEmployee!.displayName,
        'موظف الاختبار (@stafftest01 · موظف)',
      );
      expect(
        controller.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.missing,
      );

      // Provision online once.
      await controller.provisionSelectedEmployeePin('4321');
      expect(
        controller.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.active,
      );

      // Switch offline and punch check-in locally using PBKDF2.
      serverOnline = false;
      await controller.checkInWithPin('4321');
      expect(
        controller.state.selectedEmployee!.kioskStatus,
        AttendanceKioskStatus.checkedIn,
      );
      expect(
        controller.state.selectedEmployee!.syncLabel,
        contains('بانتظار المزامنة'),
      );

      // Back online: manager changes PIN, then goes offline and punches check-out with new PIN.
      serverOnline = true;
      await controller.setSelectedEmployeePin('9876');
      expect(
        controller.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.active,
      );
      expect(controller.state.selectedEmployee!.pinStatus.pinVersion, 2);

      serverOnline = false;
      now = now.add(const Duration(minutes: 30));
      await expectLater(
        () => controller.checkOutWithPin('4321'),
        throwsA(isA<StateError>()),
      );
      await controller.checkOutWithPin('9876');
      expect(
        controller.state.selectedEmployee!.kioskStatus,
        AttendanceKioskStatus.checkedOut,
      );

      serverOnline = true;
      await controller.revokeSelectedEmployeePin();
      expect(
        controller.state.selectedEmployee!.pinStatus.state,
        AttendancePinCredentialState.missing,
      );
    },
  );
}
