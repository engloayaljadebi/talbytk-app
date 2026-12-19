import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_admin_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_management_helper.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk_api/talbytk_api.dart';

import '../../../../widget_test.dart' show FakeSecureKeyValueStore;
import '../../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final ownerId = _id(1);
  final staffUserId = _id(2);
  final businessId = _id(10);
  final mgrMemberId = _id(20);
  final staffMemberId = _id(21);
  final locationId = _id(30);
  final serverRecordId = _id(40);
  final scheduleId = _id(50);
  final leaveId = _id(60);

  late AppDatabase db;
  late GeneratedApiClient client;
  late FakeSecureKeyValueStore store;
  late AccountSessionFence fence;
  late AuthSessionEntity? session;
  late AttendanceManagementController controller;
  late int snapshotHits;
  late List<String> paths;
  late List<Map<String, Object?>> restoreQueries;
  late bool rejectSnapshot403;
  late bool updatedSnapshotAfterCalendar;
  late String currentApprovalStatus;

  late DateTime testClock;

  Map<String, dynamic> snapshotPayload() {
    final gen = testClock;
    final exp = gen.add(const Duration(hours: 24));
    String iso(DateTime dt) =>
        '${dt.year.toString().padLeft(4, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}T'
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}Z';

    return {
      'schema_version': 1,
      'complete': true,
      'business_id': businessId,
      'owner_user_id': ownerId,
      'actor_membership_id': mgrMemberId,
      'generated_at': iso(gen),
      'expires_at': iso(exp),
      'location': {
        'id': locationId,
        'business_id': businessId,
        'name': 'المركز',
        'timezone': 'Asia/Aden',
      },
      'memberships': [
        {
          'business_membership_id': mgrMemberId,
          'user_id': ownerId,
          'business_id': businessId,
          'status': 'active',
          'joined_at': '2026-12-01T00:00:00Z',
          'attendance_pin_version': 1,
          'pin_enrolled': true,
          'role_codes': ['manager'],
        },
        {
          'business_membership_id': staffMemberId,
          'user_id': staffUserId,
          'business_id': businessId,
          'status': 'active',
          'joined_at': '2026-12-02T00:00:00Z',
          'attendance_pin_version': 1,
          'pin_enrolled': true,
          'role_codes': ['staff'],
        },
      ],
      'schedules': updatedSnapshotAfterCalendar
          ? [
              {
                'id': scheduleId,
                'business_membership_id': staffMemberId,
                'business_location_id': locationId,
                'day_of_week': 6,
                'is_rest_day': false,
                'starts_at': '09:00:00',
                'ends_at': '17:00:00',
                'end_day_offset': 0,
                'effective_from': '2026-12-08',
                'effective_to': null,
                'version': 1,
                'created_at': '2026-12-08T05:00:00Z',
                'updated_at': '2026-12-08T05:00:00Z',
              },
            ]
          : [],
      'leaves': updatedSnapshotAfterCalendar
          ? [
              {
                'id': leaveId,
                'business_membership_id': staffMemberId,
                'type': 'annual',
                'starts_on': '2026-12-10',
                'ends_on': '2026-12-11',
                'reason': 'إجازة',
                'recorded_by_user_id': ownerId,
                'version': 1,
                'created_at': '2026-12-08T05:00:00Z',
                'updated_at': '2026-12-08T05:00:00Z',
                'deleted_at': null,
              },
            ]
          : [],
    };
  }

  Map<String, dynamic> historyPayload() => {
    'schema_version': 1,
    'complete': true,
    'business_id': businessId,
    'owner_user_id': ownerId,
    'generated_at': '2026-12-08T05:00:00Z',
    'from_work_date': '2026-12-08',
    'to_work_date': '2026-12-08',
    'record_count': 1,
    'records': [
      {
        'server_attendance_id': serverRecordId,
        'business_membership_id': staffMemberId,
        'business_location_id': locationId,
        'work_date': '2026-12-08',
        'timezone_at_event': 'Asia/Aden',
        'check_in_at': '2026-12-08T05:00:00Z',
        'check_in_reported_at': '2026-12-08T05:00:00Z',
        'check_in_received_at': '2026-12-08T05:00:00Z',
        'check_in_approved_at': currentApprovalStatus == 'approved'
            ? '2026-12-08T05:10:00Z'
            : null,
        'check_in_source': 'kiosk',
        'check_in_time_trusted': true,
        'check_in_approval_status': currentApprovalStatus,
        'check_in_approved_by_user_id': currentApprovalStatus == 'approved'
            ? ownerId
            : null,
        'check_in_approval_reason': null,
        'check_out_at': null,
        'check_out_reported_at': null,
        'check_out_received_at': null,
        'check_out_approved_at': null,
        'check_out_source': null,
        'check_out_time_trusted': false,
        'check_out_approval_status': 'pending',
        'check_out_approved_by_user_id': null,
        'check_out_approval_reason': null,
        'recorded_by_user_id': ownerId,
        'notes': null,
        'corrected_by_user_id': null,
        'correction_reason': null,
        'corrected_at': null,
        'requires_review': currentApprovalStatus == 'pending',
        'version': currentApprovalStatus == 'approved' ? 2 : 1,
        'created_at': '2026-12-08T05:00:00Z',
        'updated_at': '2026-12-08T05:10:00Z',
        'receipts': [],
      },
    ],
  };

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = FakeSecureKeyValueStore();
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('fictional-test-token');
    snapshotHits = 0;
    paths = [];
    restoreQueries = [];
    rejectSnapshot403 = false;
    updatedSnapshotAfterCalendar = false;
    currentApprovalStatus = 'pending';
    testClock = DateTime.utc(2026, 12, 8, 5, 0, 0);

    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          paths.add(options.path);
          if (options.path.endsWith('/employees')) {
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 201,
                data: {
                  'data': {
                    'business_membership_id': staffMemberId,
                    'user_id': staffUserId,
                    'business_id': businessId,
                    'username': 'newstaff1',
                    'display_name': 'موظف جديد',
                    'status': 'active',
                    'role_code': 'staff',
                    'joined_at': '2026-12-08T05:00:00Z',
                  },
                },
              ),
            );
            return;
          }
          if (options.path.endsWith('/snapshot')) {
            snapshotHits++;
            testClock = testClock.add(const Duration(seconds: 1));
            if (rejectSnapshot403) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response<Object>(
                    requestOptions: options,
                    statusCode: 403,
                    data: {'code': 'attendance_forbidden'},
                  ),
                ),
              );
              return;
            }
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: snapshotPayload(),
              ),
            );
            return;
          }
          if (options.path.endsWith('/restore')) {
            restoreQueries.add(
              Map<String, Object?>.from(options.queryParameters),
            );
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'schema_version': 1,
                  'complete': true,
                  'business_id': businessId,
                  'owner_user_id': ownerId,
                  'generated_at': '2026-12-08T05:00:00Z',
                  'from_work_date': options.queryParameters['from_work_date'],
                  'to_work_date': options.queryParameters['to_work_date'],
                  'page_size': 100,
                  'has_more': false,
                  'next_cursor': null,
                  'events': [],
                  'records': historyPayload()['records'],
                },
              ),
            );
            return;
          }
          if (options.path.endsWith('/review')) {
            currentApprovalStatus = 'approved';
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'server_attendance_id': serverRecordId,
                  'version': 2,
                  'check_in_approval_status': 'approved',
                  'check_out_approval_status': 'pending',
                  'requires_review': false,
                },
              ),
            );
            return;
          }
          if (options.path.endsWith('/schedules')) {
            updatedSnapshotAfterCalendar = true;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 201,
                data: {'id': scheduleId, 'version': 1},
              ),
            );
            return;
          }
          if (options.path.endsWith('/leaves')) {
            updatedSnapshotAfterCalendar = true;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 201,
                data: {'id': leaveId, 'version': 1},
              ),
            );
            return;
          }
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          );
        },
      ),
    );

    final pinCreds = AttendancePinCredentialManager(
      store,
      clock: () => testClock,
    );
    controller = AttendanceManagementController(
      database: db,
      sessionFence: fence,
      localDataSource: AttendanceManagementLocalDataSource(
        db,
        clock: () => testClock,
      ),
      remoteDataSource: AttendanceRemoteDataSource(client),
      adminRemoteDataSource: AttendanceAdminRemoteDataSource(client),
      snapshotLocalDataSource: AttendanceSnapshotLocalDataSource(
        db,
        clock: () => testClock,
      ),
      historyLocalDataSource: AttendanceHistoryLocalDataSource(
        db,
        clock: () => testClock,
      ),
      pinCredentialManager: pinCreds,
      pinManagementHelper: AttendancePinManagementHelper(
        pinCredentialManager: pinCreds,
      ),
      autoSyncDriver: AttendanceAutoSyncDriver(
        database: db,
        sessionFence: fence,
        coordinator: AttendanceSyncCoordinator(db, client),
        clock: () => testClock,
      ),
      readCurrentUser: () => session?.user,
      readLoadedBusinesses: () => [
        BusinessEntity(
          id: businessId,
          name: 'نشاط الاختبار',
          roleCodes: ['manager'],
        ),
      ],
      clock: () => testClock,
    );
  });

  tearDown(() async {
    controller.dispose();
    client.client.dio.close(force: true);
    await db.close();
  });

  test(
    'reviewRecord blocks locally pending records and refreshes history on confirmed records',
    () async {
      await controller.initialize(initialBusinessId: businessId);
      expect(controller.state.isManagerAuthorized, isTrue);
      expect(paths, contains('/businesses/$businessId/attendance/restore'));
      expect(restoreQueries, hasLength(1));
      expect(restoreQueries.single['from_work_date'], isNull);
      expect(restoreQueries.single['to_work_date'], isNull);
      expect(restoreQueries.single['cursor'], isNull);
      expect(controller.state.restorePagesImported, 1);
      expect(controller.state.records, hasLength(1));
      expect(controller.state.records.single.canReview, isTrue);

      await controller.reviewRecord(
        item: controller.state.records.single,
        event: AttendanceReviewRequestEventEnum.checkIn,
        decision: AttendanceReviewRequestDecisionEnum.approve,
      );

      expect(
        paths,
        contains(
          '/businesses/$businessId/attendance/records/$serverRecordId/review',
        ),
      );
      expect(
        controller.state.records.single.record.checkInApprovalStatus,
        'approved',
      );
      expect(controller.state.records.single.record.version, 2);

      // Insert a pending local record and verify reviewRecord throws StateError.
      final pendingId = _id(90);
      final ts = DateTime.utc(2026, 12, 8, 6, 0);
      await db
          .into(db.attendanceRecords)
          .insert(
            AttendanceRecordsCompanion.insert(
              id: pendingId,
              ownerUserId: ownerId,
              serverAttendanceId: const Value(null),
              businessMembershipId: mgrMemberId,
              businessLocationId: locationId,
              timezoneAtEvent: 'Asia/Aden',
              workDate: '2026-12-08',
              checkInReportedAt: Value(ts),
              checkInSource: 'kiosk',
              requiresReview: const Value(true),
              createdAt: ts,
              updatedAt: ts,
            ),
          );
      await db
          .into(db.syncOperations)
          .insert(
            SyncOperationsCompanion.insert(
              id: 'attendance:check_in:$pendingId',
              ownerUserId: Value(ownerId),
              entityType: 'attendance',
              entityId: pendingId,
              operation: 'check_in',
              payloadJson: '{}',
              createdAt: ts,
            ),
          );
      await controller.setDateRange(
        fromWorkDate: '2026-12-08',
        toWorkDate: '2026-12-08',
        fetchRemote: false,
      );
      final pendingItem = controller.state.records.firstWhere(
        (r) => r.record.id == pendingId,
      );
      expect(pendingItem.canReview, isFalse);
      await expectLater(
        controller.reviewRecord(
          item: pendingItem,
          event: AttendanceReviewRequestEventEnum.checkIn,
          decision: AttendanceReviewRequestDecisionEnum.approve,
        ),
        throwsStateError,
      );
    },
  );

  test(
    'calendar schedule and leave mutations immediately replace local snapshot',
    () async {
      await controller.initialize(initialBusinessId: businessId);
      final initialHits = snapshotHits;
      expect(controller.state.schedules, isEmpty);
      expect(controller.state.leaves, isEmpty);

      await controller.selectCalendarEmployee(staffMemberId);
      await controller.createSchedule(
        membershipId: staffMemberId,
        dayOfWeek: 6,
        isRestDay: false,
        startsAt: '09:00:00',
        endsAt: '17:00:00',
        endDayOffset: 0,
        effectiveFrom: '2026-12-08',
      );

      expect(snapshotHits, greaterThan(initialHits));
      expect(controller.state.schedules, hasLength(1));
      expect(controller.state.schedules.single.id, scheduleId);

      await controller.createLeave(
        membershipId: staffMemberId,
        type: AttendanceLeaveCreateRequestTypeEnum.annual,
        startsOn: '2026-12-10',
        endsOn: '2026-12-11',
        reason: 'إجازة',
      );

      expect(controller.state.leaves, hasLength(1));
      expect(controller.state.leaves.single.id, leaveId);
    },
  );

  test('403 on snapshot revokes manager authorization in state', () async {
    rejectSnapshot403 = true;
    await controller.initialize(initialBusinessId: businessId);
    expect(controller.state.isManagerAuthorized, isFalse);
    expect(controller.state.isBannerError, isTrue);
  });

  test(
    'createEmployee creates membership, refreshes snapshot, and selects new employee',
    () async {
      await controller.initialize(initialBusinessId: businessId);
      final beforeHits = snapshotHits;

      await controller.createEmployee(
        displayName: 'موظف جديد',
        username: 'newstaff1',
        password: 'StrongPassword1',
        roleCode: StoreBusinessEmployeeRequestRoleCodeEnum.staff,
      );

      expect(paths, contains('/businesses/$businessId/employees'));
      expect(snapshotHits, greaterThan(beforeHits));
      expect(controller.state.selectedCalendarMembershipId, staffMemberId);
    },
  );
}
