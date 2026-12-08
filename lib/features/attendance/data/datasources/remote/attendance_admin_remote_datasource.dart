import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_support.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

/// Sanitized transport failure for manager attendance review and calendar writes.
/// Never includes headers, tokens, or raw response bodies.
final class AttendanceAdminFailure implements Exception {
  const AttendanceAdminFailure(this.statusCode, {this.code});

  final int? statusCode;
  final String? code;

  bool get isForbidden => statusCode == 403;
  bool get isConflict => statusCode == 409;
  bool get isValidation => statusCode == 422;
  bool get isUnavailable => statusCode == 503;

  @override
  String toString() =>
      'Attendance admin operation failed (HTTP ${statusCode ?? "unknown"}${code != null ? ", $code" : ""}).';
}

/// Authenticated transport for manager attendance review, schedule, and leave
/// operations via the generated OpenAPI client.
final class AttendanceAdminRemoteDataSource {
  AttendanceAdminRemoteDataSource(this._client);

  final GeneratedApiClient _client;

  Future<T> _execute<T>(
    AccountSessionLease lease,
    Future<Response<T>> Function(Map<String, dynamic> auth) request, {
    Set<int> expectedStatusCodes = const {200},
  }) {
    return AttendanceRemoteSupport.executeSessionFenced<T>(
      client: _client,
      lease: lease,
      request: request,
      expectedStatusCodes: expectedStatusCodes,
      onFailure: (statusCode, errorCode) =>
          throw AttendanceAdminFailure(statusCode, code: errorCode),
    );
  }

  Future<AttendanceReviewResult> reviewRecord({
    required AccountSessionLease lease,
    required String businessId,
    required String recordId,
    required AttendanceReviewRequestEventEnum event,
    required AttendanceReviewRequestDecisionEnum decision,
    required int expectedVersion,
    String? reason,
    String? officialAtUtc,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    AttendanceRemoteSupport.requireUuid(recordId, label: 'record identifier');
    if (expectedVersion < 1) {
      throw ArgumentError('Invalid expected version.');
    }

    final trimmedReason = reason?.trim();
    if ((decision == AttendanceReviewRequestDecisionEnum.reject ||
            decision == AttendanceReviewRequestDecisionEnum.correct) &&
        (trimmedReason == null || trimmedReason.isEmpty)) {
      throw ArgumentError('Reason is required for reject or correct.');
    }

    if (decision == AttendanceReviewRequestDecisionEnum.correct) {
      if (officialAtUtc == null) {
        throw ArgumentError('Official UTC timestamp is required for correction.');
      }
      AttendanceRemoteSupport.requireUtcIsoInstant(officialAtUtc);
    } else if (officialAtUtc != null) {
      throw ArgumentError('Official timestamp is only allowed for correction.');
    }

    final request = AttendanceReviewRequest(
      (b) => b
        ..event = event
        ..decision = decision
        ..expectedVersion = expectedVersion
        ..reason = (trimmedReason == null || trimmedReason.isEmpty)
            ? null
            : trimmedReason
        ..officialAt = officialAtUtc,
    );

    final result = await _execute<AttendanceReviewResult>(
      lease,
      (auth) => _client.client.getAttendanceEventApi().attendanceEventsReview(
        business: businessId,
        record: recordId,
        attendanceReviewRequest: request,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
    );
    if (result.serverAttendanceId != recordId || result.version < 1) {
      throw StateError('Invalid attendance review contract.');
    }
    return result;
  }

  Future<AttendanceVersionedId> createSchedule({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required int dayOfWeek,
    required bool isRestDay,
    String? startsAt,
    String? endsAt,
    required int endDayOffset,
    required String effectiveFrom,
    String? effectiveTo,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    AttendanceRemoteSupport.requireUuid(
      membershipId,
      label: 'membership identifier',
    );
    if (dayOfWeek < 1 || dayOfWeek > 7) {
      throw ArgumentError('Invalid day of week.');
    }
    _validateShiftFields(
      isRestDay: isRestDay,
      startsAt: startsAt,
      endsAt: endsAt,
      endDayOffset: endDayOffset,
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveTo,
    );

    final offsetEnum = endDayOffset == 1
        ? AttendanceScheduleCreateRequestEndDayOffsetEnum.number1
        : AttendanceScheduleCreateRequestEndDayOffsetEnum.number0;

    final request = AttendanceScheduleCreateRequest(
      (b) => b
        ..dayOfWeek = dayOfWeek
        ..isRestDay = isRestDay
        ..startsAt = isRestDay ? null : startsAt
        ..endsAt = isRestDay ? null : endsAt
        ..endDayOffset = offsetEnum
        ..effectiveFrom = effectiveFrom
        ..effectiveTo = effectiveTo,
    );

    return _execute<AttendanceVersionedId>(
      lease,
      (auth) => _client.client
          .getAttendanceCalendarApi()
          .attendanceCalendarScheduleCreate(
            business: businessId,
            membership: membershipId,
            attendanceScheduleCreateRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
          ),
      expectedStatusCodes: const {201},
    );
  }

  Future<AttendanceScheduleRevision> reviseSchedule({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String scheduleId,
    required int expectedVersion,
    required bool isRestDay,
    String? startsAt,
    String? endsAt,
    required int endDayOffset,
    required String effectiveFrom,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    AttendanceRemoteSupport.requireUuid(
      membershipId,
      label: 'membership identifier',
    );
    AttendanceRemoteSupport.requireUuid(scheduleId, label: 'schedule identifier');
    if (expectedVersion < 1) {
      throw ArgumentError('Invalid expected schedule version.');
    }
    _validateShiftFields(
      isRestDay: isRestDay,
      startsAt: startsAt,
      endsAt: endsAt,
      endDayOffset: endDayOffset,
      effectiveFrom: effectiveFrom,
    );

    final offsetEnum = endDayOffset == 1
        ? AttendanceScheduleReviseRequestEndDayOffsetEnum.number1
        : AttendanceScheduleReviseRequestEndDayOffsetEnum.number0;

    final request = AttendanceScheduleReviseRequest(
      (b) => b
        ..expectedVersion = expectedVersion
        ..isRestDay = isRestDay
        ..startsAt = isRestDay ? null : startsAt
        ..endsAt = isRestDay ? null : endsAt
        ..endDayOffset = offsetEnum
        ..effectiveFrom = effectiveFrom,
    );

    return _execute<AttendanceScheduleRevision>(
      lease,
      (auth) => _client.client
          .getAttendanceCalendarApi()
          .attendanceCalendarScheduleRevise(
            business: businessId,
            membership: membershipId,
            schedule: scheduleId,
            attendanceScheduleReviseRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
          ),
      expectedStatusCodes: const {201},
    );
  }

  Future<AttendanceVersionedId> createLeave({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required AttendanceLeaveCreateRequestTypeEnum type,
    required String startsOn,
    required String endsOn,
    String? reason,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    AttendanceRemoteSupport.requireUuid(
      membershipId,
      label: 'membership identifier',
    );
    final start = AttendanceRemoteSupport.parseWorkDate(startsOn);
    final end = AttendanceRemoteSupport.parseWorkDate(endsOn);
    if (end.isBefore(start)) {
      throw ArgumentError('Leave end date cannot precede start date.');
    }

    final trimmedReason = reason?.trim();
    final request = AttendanceLeaveCreateRequest(
      (b) => b
        ..type = type
        ..startsOn = startsOn
        ..endsOn = endsOn
        ..reason = (trimmedReason == null || trimmedReason.isEmpty)
            ? null
            : trimmedReason,
    );

    return _execute<AttendanceVersionedId>(
      lease,
      (auth) => _client.client
          .getAttendanceCalendarApi()
          .attendanceCalendarLeaveCreate(
            business: businessId,
            membership: membershipId,
            attendanceLeaveCreateRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
          ),
      expectedStatusCodes: const {201},
    );
  }

  Future<AttendanceVersionedId> cancelLeave({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String leaveId,
    required int expectedVersion,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    AttendanceRemoteSupport.requireUuid(
      membershipId,
      label: 'membership identifier',
    );
    AttendanceRemoteSupport.requireUuid(leaveId, label: 'leave identifier');
    if (expectedVersion < 1) {
      throw ArgumentError('Invalid expected leave version.');
    }

    final request = AttendanceLeaveCancelRequest(
      (b) => b..expectedVersion = expectedVersion,
    );

    return _execute<AttendanceVersionedId>(
      lease,
      (auth) => _client.client
          .getAttendanceCalendarApi()
          .attendanceCalendarLeaveCancel(
            business: businessId,
            membership: membershipId,
            leave: leaveId,
            attendanceLeaveCancelRequest: request,
            extra: auth,
            headers: const {'Accept': 'application/json'},
          ),
    );
  }

  static final RegExp _usernamePattern = RegExp(r'^[A-Za-z0-9]{3,50}$');

  Future<BusinessEmployeeResource> createEmployee({
    required AccountSessionLease lease,
    required String businessId,
    required String displayName,
    required String username,
    required String password,
    required StoreBusinessEmployeeRequestRoleCodeEnum roleCode,
  }) async {
    AttendanceRemoteSupport.requireUuid(businessId, label: 'business identifier');
    final trimmedName = displayName.trim();
    final normalizedUsername = username.trim().toLowerCase();
    if (trimmedName.length < 2 || trimmedName.length > 160) {
      throw ArgumentError('Invalid employee display name.');
    }
    if (!_usernamePattern.hasMatch(normalizedUsername)) {
      throw ArgumentError('Invalid employee username.');
    }
    if (password.length < 8 || password.length > 72) {
      throw ArgumentError('Invalid employee password.');
    }

    final request = StoreBusinessEmployeeRequest(
      (b) => b
        ..displayName = trimmedName
        ..username = normalizedUsername
        ..password = password
        ..roleCode = roleCode,
    );

    final response = await _execute<BusinessEmployeeStore201Response>(
      lease,
      (auth) => _client.client.getBusinessEmployeeApi().businessEmployeeStore(
        business: businessId,
        storeBusinessEmployeeRequest: request,
        extra: auth,
        headers: const {'Accept': 'application/json'},
      ),
      expectedStatusCodes: const {201},
    );
    return response.data;
  }

  void _validateShiftFields({
    required bool isRestDay,
    required String? startsAt,
    required String? endsAt,
    required int endDayOffset,
    required String effectiveFrom,
    String? effectiveTo,
  }) {
    final from = AttendanceRemoteSupport.parseWorkDate(effectiveFrom);
    if (effectiveTo != null) {
      final to = AttendanceRemoteSupport.parseWorkDate(effectiveTo);
      if (to.isBefore(from)) {
        throw ArgumentError('Schedule effective_to cannot precede effective_from.');
      }
    }
    if (isRestDay) {
      if (startsAt != null || endsAt != null || endDayOffset != 0) {
        throw ArgumentError('Rest day cannot define shift hours or offset.');
      }
      return;
    }
    if (startsAt == null || endsAt == null || (endDayOffset != 0 && endDayOffset != 1)) {
      throw ArgumentError('Working shift requires start time, end time, and valid offset.');
    }
    AttendanceRemoteSupport.requireShiftTime(startsAt);
    AttendanceRemoteSupport.requireShiftTime(endsAt);
  }
}
