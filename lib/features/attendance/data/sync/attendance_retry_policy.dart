import '../datasources/remote/attendance_push_remote_datasource.dart';

/// Classifies failures without retaining raw exceptions, payloads or tokens.
/// Only retryLater is eligible for automatic timed re-dispatch.
enum AttendanceRetryDisposition {
  retryLater,
  reconcile,
  authenticationRequired,
  rejected,
  blocked,
}

final class AttendanceRetryDecision {
  const AttendanceRetryDecision._(
    this.disposition,
    this.reason, [
    this.nextAttemptAt,
  ]);

  final AttendanceRetryDisposition disposition;
  final String reason;
  final DateTime? nextAttemptAt;
}

/// Pure policy: callers must persist the decision atomically, retain the
/// original envelope, and check the session before updating the queue.
final class AttendanceRetryPolicy {
  const AttendanceRetryPolicy();

  AttendanceRetryDecision decide({
    required Object failure,
    required int previousFailures,
    required DateTime now,
  }) {
    if (previousFailures < 0) {
      throw ArgumentError('Invalid attendance failure count.');
    }
    // StateError can mean stale session, an unresolved dependency, a local
    // failure, or a consumed event. Do not infer a permanent server rejection.
    if (failure is! AttendancePushFailure) {
      return const AttendanceRetryDecision._(
        AttendanceRetryDisposition.blocked,
        'local_or_session_blocked',
      );
    }
    final status = failure.statusCode;
    if (status == 401) {
      return const AttendanceRetryDecision._(
        AttendanceRetryDisposition.authenticationRequired,
        'authentication_required',
      );
    }
    if (status == 403 || status == 422) {
      return AttendanceRetryDecision._(
        AttendanceRetryDisposition.rejected,
        status == 403 ? 'attendance_forbidden' : 'attendance_request_rejected',
      );
    }
    if (status == 409) {
      if (failure.code == 'attendance_period_open') {
        return _retryLater(
          previousFailures: previousFailures,
          now: now,
          reason: 'attendance_period_open',
        );
      }
      final reason = switch (failure.code) {
        'check_in_dependency_required' => 'check_in_dependency_required',
        'idempotency_conflict' => 'idempotency_conflict',
        'attendance_already_exists' => 'attendance_already_exists',
        'stale_attendance_version' => 'stale_attendance_version',
        'attendance_conflict' => 'attendance_conflict',
        _ => 'attendance_conflict_unknown',
      };
      return AttendanceRetryDecision._(
        AttendanceRetryDisposition.reconcile,
        reason,
      );
    }
    // A response claiming success but lacking a valid receipt is ambiguous:
    // reconcile or explicitly replay the same key, never mark it accepted.
    if (status != null && status >= 200 && status < 300) {
      return const AttendanceRetryDecision._(
        AttendanceRetryDisposition.reconcile,
        'unverified_success_receipt',
      );
    }
    if (status == null ||
        status == 408 ||
        status == 429 ||
        (status >= 500 && status <= 599)) {
      final reason = status == 429
          ? 'rate_limited'
          : status == null
          ? 'transport_unavailable'
          : status == 408
          ? 'request_timeout'
          : 'server_unavailable';
      return _retryLater(
        previousFailures: previousFailures,
        now: now,
        reason: reason,
        minSeconds: status == 429 ? 60 : 0,
      );
    }
    return const AttendanceRetryDecision._(
      AttendanceRetryDisposition.blocked,
      'unexpected_http_status',
    );
  }

  AttendanceRetryDecision _retryLater({
    required int previousFailures,
    required DateTime now,
    required String reason,
    int minSeconds = 0,
  }) {
    // 10s, 20s, 40s, ... capped at 15 minutes. The exponent is bounded
    // before the shift; huge persisted failure counts cannot overflow it.
    final exponent = previousFailures > 7 ? 7 : previousFailures;
    var seconds = 10 * (1 << exponent);
    if (seconds > 900) seconds = 900;
    if (seconds < minSeconds) seconds = minSeconds;
    return AttendanceRetryDecision._(
      AttendanceRetryDisposition.retryLater,
      reason,
      now.toUtc().add(Duration(seconds: seconds)),
    );
  }
}
