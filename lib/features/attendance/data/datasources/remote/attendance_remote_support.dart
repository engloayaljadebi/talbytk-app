import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// Shared validation and session-fenced HTTP execution helpers for attendance
/// remote data sources. Never include headers, tokens, or raw response bodies
/// in thrown errors.
abstract final class AttendanceRemoteSupport {
  static final RegExp uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  static final RegExp utcIsoInstantPattern = RegExp(
    r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$',
  );

  static void requireUuid(String value, {String label = 'identifier'}) {
    if (value.length != 36 || !uuidPattern.hasMatch(value)) {
      throw ArgumentError('Invalid $label.');
    }
  }

  static DateTime parseWorkDate(String value) {
    final parsed = DateTime.tryParse('${value}T00:00:00Z');
    if (value.length != 10 ||
        !RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(value) ||
        parsed == null ||
        parsed.year == 0 ||
        parsed.toIso8601String().substring(0, 10) != value) {
      throw ArgumentError('Invalid work date.');
    }
    return parsed;
  }

  static void requireDateRangeWithin31Days(String fromDate, String toDate) {
    final from = parseWorkDate(fromDate);
    final to = parseWorkDate(toDate);
    if (to.isBefore(from) || to.difference(from).inDays > 30) {
      throw ArgumentError('History range must contain 1 to 31 days.');
    }
  }

  static void requireShiftTime(String value) {
    AttendanceWorkCalendar.parseTime(value);
  }

  static void requireUtcIsoInstant(String value) {
    if (!utcIsoInstantPattern.hasMatch(value)) {
      throw ArgumentError('Invalid UTC timestamp format.');
    }
    parseWorkDate(value.substring(0, 10));
    requireShiftTime(value.substring(11, 19));
  }

  static String? extractSafeErrorCode(Object? responseData) {
    if (responseData is Map) {
      final raw = responseData['code'];
      if (raw is String && RegExp(r'^[a-z0-9_]{1,64}$').hasMatch(raw)) {
        return raw;
      }
      final errors = responseData['errors'];
      if (errors is Map && errors.containsKey('username')) {
        return 'invalid_or_duplicate_username';
      }
    }
    return null;
  }

  static Future<T> executeSessionFenced<T>({
    required GeneratedApiClient client,
    required AccountSessionLease lease,
    required Future<Response<T>> Function(Map<String, dynamic> auth) request,
    required Never Function(int? statusCode, String? errorCode) onFailure,
    Set<int> expectedStatusCodes = const {200},
  }) async {
    lease.ensureCurrent();
    final auth = client.captureProtectedRequestAuthExtra();
    try {
      final response = await request(auth);
      lease.ensureCurrent();
      client.ensureProtectedRequestAuthCurrent(auth);
      final data = response.data;
      if (!expectedStatusCodes.contains(response.statusCode) || data == null) {
        onFailure(response.statusCode, null);
      }
      return data;
    } on DioException catch (error) {
      lease.ensureCurrent();
      client.ensureProtectedRequestAuthCurrent(auth);
      final response = error.response;
      onFailure(response?.statusCode, extractSafeErrorCode(response?.data));
    }
  }
}
