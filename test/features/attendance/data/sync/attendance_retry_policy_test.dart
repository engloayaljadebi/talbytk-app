import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_push_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_retry_policy.dart';

void main() {
  const policy = AttendanceRetryPolicy();
  final now = DateTime.utc(2026, 12, 4, 11);
  AttendanceRetryDecision decide(Object error, [int failures = 0]) =>
      policy.decide(failure: error, previousFailures: failures, now: now);

  test('transport failure retries after ten seconds', () {
    final result = decide(const AttendancePushFailure(null));
    expect(result.disposition, AttendanceRetryDisposition.retryLater);
    expect(result.reason, 'transport_unavailable');
    expect(result.nextAttemptAt, now.add(const Duration(seconds: 10)));
  });
  test('retry grows exponentially with previous failures', () {
    for (var i = 0; i < 7; i++) {
      expect(
        decide(const AttendancePushFailure(503), i).nextAttemptAt,
        now.add(Duration(seconds: 10 * (1 << i))),
      );
    }
  });
  test('large failure counts cannot exceed fifteen minute cap', () {
    for (final count in [7, 8, 1000000000]) {
      expect(
        decide(const AttendancePushFailure(503), count).nextAttemptAt,
        now.add(const Duration(minutes: 15)),
      );
    }
  });
  test('rate limited response uses at least sixty seconds', () {
    final result = decide(const AttendancePushFailure(429));
    expect(result.reason, 'rate_limited');
    expect(result.nextAttemptAt, now.add(const Duration(minutes: 1)));
    expect(
      decide(const AttendancePushFailure(429), 5).nextAttemptAt,
      now.add(const Duration(seconds: 320)),
    );
  });
  test('request timeout and server errors remain retryable', () {
    for (final status in [408, 500, 502, 503, 504, 599]) {
      expect(
        decide(AttendancePushFailure(status)).disposition,
        AttendanceRetryDisposition.retryLater,
      );
    }
  });
  test('unauthorized response pauses for authentication', () {
    final result = decide(const AttendancePushFailure(401));
    expect(
      result.disposition,
      AttendanceRetryDisposition.authenticationRequired,
    );
    expect(result.nextAttemptAt, isNull);
  });
  test('forbidden and rejected payload have no automatic retry', () {
    for (final status in [403, 422]) {
      final result = decide(AttendancePushFailure(status));
      expect(result.disposition, AttendanceRetryDisposition.rejected);
      expect(result.nextAttemptAt, isNull);
    }
  });
  test('checkout dependency requires reconciliation', () {
    final result = decide(
      const AttendancePushFailure(409, code: 'check_in_dependency_required'),
    );
    expect(result.disposition, AttendanceRetryDisposition.reconcile);
    expect(result.reason, 'check_in_dependency_required');
    expect(result.nextAttemptAt, isNull);
  });
  test('recognized conflicts retain only allowlisted reasons', () {
    for (final code in [
      'idempotency_conflict',
      'attendance_already_exists',
      'stale_attendance_version',
      'attendance_conflict',
    ]) {
      final result = decide(AttendancePushFailure(409, code: code));
      expect(result.disposition, AttendanceRetryDisposition.reconcile);
      expect(result.reason, code);
    }
  });
  test('attendance_period_open conflict retries later instead of failing', () {
    final result = decide(
      const AttendancePushFailure(409, code: 'attendance_period_open'),
    );
    expect(result.disposition, AttendanceRetryDisposition.retryLater);
    expect(result.reason, 'attendance_period_open');
    expect(result.nextAttemptAt, now.add(const Duration(seconds: 10)));
  });
  test('unknown conflict reason is sanitized', () {
    final result = decide(
      const AttendancePushFailure(409, code: 'private-data'),
    );
    expect(result.reason, 'attendance_conflict_unknown');
    expect(result.nextAttemptAt, isNull);
  });
  test(
    'malformed success receipt does not mark accepted or retry automatically',
    () {
      for (final status in [200, 201, 204]) {
        final result = decide(AttendancePushFailure(status));
        expect(result.disposition, AttendanceRetryDisposition.reconcile);
        expect(result.reason, 'unverified_success_receipt');
        expect(result.nextAttemptAt, isNull);
      }
    },
  );
  test('local and session errors do not expose details or imply rejection', () {
    for (final error in [
      StateError('private-token'),
      ArgumentError('private-payload'),
      Exception('private'),
    ]) {
      final result = decide(error);
      expect(result.disposition, AttendanceRetryDisposition.blocked);
      expect(result.reason, 'local_or_session_blocked');
      expect(result.nextAttemptAt, isNull);
    }
  });
  test('unexpected HTTP status fails closed', () {
    for (final status in [301, 400, 404, 405, 600]) {
      final result = decide(AttendancePushFailure(status));
      expect(result.disposition, AttendanceRetryDisposition.blocked);
      expect(result.nextAttemptAt, isNull);
    }
  });
  test('negative failure count is rejected', () {
    expect(
      () => decide(const AttendancePushFailure(503), -1),
      throwsArgumentError,
    );
  });
  test('next retry is stored as a UTC instant', () {
    final result = policy.decide(
      failure: const AttendancePushFailure(null),
      previousFailures: 0,
      now: now.toLocal(),
    );
    expect(result.nextAttemptAt?.isUtc, true);
    expect(result.nextAttemptAt, now.add(const Duration(seconds: 10)));
  });
}
