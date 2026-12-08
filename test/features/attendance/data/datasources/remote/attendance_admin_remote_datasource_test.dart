import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_admin_remote_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

import '../local/attendance_local_datasource_test.dart' show makeSession;

void main() {
  const owner = '11111111-1111-4111-8111-111111111111';
  const business = '22222222-2222-4222-8222-222222222222';
  const membership = '33333333-3333-4333-8333-333333333333';
  const recordId = '44444444-4444-4444-8444-444444444444';
  const scheduleId = '55555555-5555-4555-8555-555555555555';
  const leaveId = '66666666-6666-4666-8666-666666666666';

  late GeneratedApiClient client;
  late AttendanceAdminRemoteDataSource remote;
  late AccountSessionFence fence;
  late AuthSessionEntity? session;
  late Object? responseData;
  late int statusCode;
  late int hits;
  late RequestOptions captured;

  setUp(() {
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('fictional-test-token');
    remote = AttendanceAdminRemoteDataSource(client);
    responseData = <String, dynamic>{};
    statusCode = 200;
    hits = 0;

    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          hits++;
          captured = options;
          if (statusCode >= 400) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<Object>(
                  requestOptions: options,
                  statusCode: statusCode,
                  data: responseData,
                ),
              ),
            );
            return;
          }
          handler.resolve(
            Response<Object>(
              requestOptions: options,
              statusCode: statusCode,
              data: responseData,
            ),
          );
        },
      ),
    );
  });

  tearDown(() => client.client.dio.close(force: true));

  test('reviewRecord sends approve payload and parses result', () async {
    responseData = {
      'server_attendance_id': recordId,
      'version': 2,
      'check_in_approval_status': 'approved',
      'check_out_approval_status': 'pending',
      'requires_review': false,
    };

    final result = await remote.reviewRecord(
      lease: fence.capture(),
      businessId: business,
      recordId: recordId,
      event: AttendanceReviewRequestEventEnum.checkIn,
      decision: AttendanceReviewRequestDecisionEnum.approve,
      expectedVersion: 1,
      reason: 'Verified on site',
    );

    expect(result.serverAttendanceId, recordId);
    expect(result.version, 2);
    expect(captured.path, '/businesses/$business/attendance/records/$recordId/review');
    expect(captured.method, 'POST');
  });

  test('reviewRecord validates required reason and UTC format for correct', () async {
    await expectLater(
      remote.reviewRecord(
        lease: fence.capture(),
        businessId: business,
        recordId: recordId,
        event: AttendanceReviewRequestEventEnum.checkIn,
        decision: AttendanceReviewRequestDecisionEnum.reject,
        expectedVersion: 1,
      ),
      throwsArgumentError,
    );

    await expectLater(
      remote.reviewRecord(
        lease: fence.capture(),
        businessId: business,
        recordId: recordId,
        event: AttendanceReviewRequestEventEnum.checkIn,
        decision: AttendanceReviewRequestDecisionEnum.correct,
        expectedVersion: 1,
        reason: 'Clock drift',
        officialAtUtc: '2026-12-08 05:00:00',
      ),
      throwsArgumentError,
    );
    expect(hits, 0);
  });

  test('reviewRecord maps 409 conflict to AttendanceAdminFailure', () async {
    statusCode = 409;
    responseData = {'code': 'stale_attendance_version', 'message': 'Conflict'};

    await expectLater(
      remote.reviewRecord(
        lease: fence.capture(),
        businessId: business,
        recordId: recordId,
        event: AttendanceReviewRequestEventEnum.checkIn,
        decision: AttendanceReviewRequestDecisionEnum.approve,
        expectedVersion: 1,
      ),
      throwsA(
        isA<AttendanceAdminFailure>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.code, 'code', 'stale_attendance_version')
            .having((e) => e.isConflict, 'isConflict', true),
      ),
    );
  });

  test('createSchedule and reviseSchedule call calendar endpoints', () async {
    statusCode = 201;
    responseData = {'id': scheduleId, 'version': 1};

    final created = await remote.createSchedule(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      dayOfWeek: 6,
      isRestDay: false,
      startsAt: '08:00:00',
      endsAt: '18:00:00',
      endDayOffset: 0,
      effectiveFrom: '2026-12-08',
    );
    expect(created.id, scheduleId);
    expect(captured.path, '/businesses/$business/attendance/memberships/$membership/schedules');

    responseData = {
      'id': '77777777-7777-4777-8777-777777777777',
      'version': 1,
      'previous_id': scheduleId,
      'previous_version': 2,
    };
    final revised = await remote.reviseSchedule(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      scheduleId: scheduleId,
      expectedVersion: 1,
      isRestDay: true,
      endDayOffset: 0,
      effectiveFrom: '2026-12-10',
    );
    expect(revised.previousId, scheduleId);
    expect(
      captured.path,
      '/businesses/$business/attendance/memberships/$membership/schedules/$scheduleId/revise',
    );
  });

  test('createLeave and cancelLeave call calendar leave endpoints', () async {
    statusCode = 201;
    responseData = {'id': leaveId, 'version': 1};

    final created = await remote.createLeave(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      type: AttendanceLeaveCreateRequestTypeEnum.annual,
      startsOn: '2026-12-10',
      endsOn: '2026-12-12',
      reason: 'Vacation',
    );
    expect(created.id, leaveId);
    expect(captured.path, '/businesses/$business/attendance/memberships/$membership/leaves');

    statusCode = 200;
    responseData = {'id': leaveId, 'version': 2};
    final cancelled = await remote.cancelLeave(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      leaveId: leaveId,
      expectedVersion: 1,
    );
    expect(cancelled.version, 2);
    expect(
      captured.path,
      '/businesses/$business/attendance/memberships/$membership/leaves/$leaveId/cancel',
    );
  });

  test('createEmployee validates input and posts to /employees', () async {
    await expectLater(
      remote.createEmployee(
        lease: fence.capture(),
        businessId: business,
        displayName: 'م',
        username: 'bad_user',
        password: 'short',
        roleCode: StoreBusinessEmployeeRequestRoleCodeEnum.staff,
      ),
      throwsArgumentError,
    );
    expect(hits, 0);

    statusCode = 201;
    responseData = {
      'data': {
        'business_membership_id': membership,
        'user_id': owner,
        'business_id': business,
        'username': 'ahmad123',
        'display_name': 'أحمد',
        'status': 'active',
        'role_code': 'staff',
        'joined_at': '2026-12-08T05:00:00Z',
      },
    };
    final created = await remote.createEmployee(
      lease: fence.capture(),
      businessId: business,
      displayName: 'أحمد',
      username: 'ahmad123',
      password: 'StrongPassword1',
      roleCode: StoreBusinessEmployeeRequestRoleCodeEnum.staff,
    );
    expect(created.businessMembershipId, membership);
    expect(created.username, 'ahmad123');
    expect(captured.path, '/businesses/$business/employees');
    expect(captured.method, 'POST');
  });
}
