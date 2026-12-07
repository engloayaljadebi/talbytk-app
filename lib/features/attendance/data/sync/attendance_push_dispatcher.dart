import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart';

import '../datasources/local/attendance_outbox_local_datasource.dart';
import '../datasources/remote/attendance_push_remote_datasource.dart';

/// Explicit single-event dispatch. Scheduling and retry policy live above this
/// layer. No database transaction spans the HTTP request.
final class AttendancePushDispatcher {
  AttendancePushDispatcher({required AttendanceOutboxLocalDataSource outbox,
    required GeneratedApiClient client}) : this._(outbox, client);

  AttendancePushDispatcher._(this._outbox, this._client)
      : _remote = AttendancePushRemoteDataSource(_client);

  final AttendanceOutboxLocalDataSource _outbox;
  final GeneratedApiClient _client;
  final AttendancePushRemoteDataSource _remote;
  bool _busy = false;

  /// A successful result means the receipt was committed locally, not that
  /// the reported time was approved. On failure retain the original outbox
  /// event; the same idempotency key can be replayed safely.
  Future<AttendanceEventReceipt> dispatch({required AccountSessionLease lease,
    required String businessId, required String operationId}) async {
    lease.ensureCurrent();
    if (_busy) throw StateError('Attendance dispatch already in progress.');
    _busy = true;
    try {
      final auth = _client.captureProtectedRequestAuthExtra();
      final ticket = await _outbox.prepare(lease: lease, businessId: businessId,
        operationId: operationId);
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      final receipt = await _remote.sendEvent(lease: lease,
        businessId: ticket.businessId, payload: ticket.payload,
        expectedServerAttendanceId: ticket.expectedServerAttendanceId);
      lease.ensureCurrent();
      _client.ensureProtectedRequestAuthCurrent(auth);
      await _outbox.acknowledge(lease: lease, ticket: ticket, receipt: receipt);
      lease.ensureCurrent();
      return receipt;
    } finally {
      _busy = false;
    }
  }
}
