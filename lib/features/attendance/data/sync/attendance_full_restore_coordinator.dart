import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

typedef AttendanceRestoreProgressListener =
    void Function(AttendanceRestoreProgressRecord progress);

final class AttendanceFullRestoreResult {
  const AttendanceFullRestoreResult({
    this.skipped = false,
    this.deferredForOutbox = false,
    this.processed = false,
    this.progress,
  });

  final bool skipped;
  final bool deferredForOutbox;
  final bool processed;
  final AttendanceRestoreProgressRecord? progress;
}

/// Coordinates a resumable, owner-scoped import of the backup event ledger.
final class AttendanceFullRestoreCoordinator {
  AttendanceFullRestoreCoordinator({
    required AttendanceRemoteDataSource remoteDataSource,
    required AttendanceHistoryLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  final AttendanceRemoteDataSource _remote;
  final AttendanceHistoryLocalDataSource _local;
  final Map<String, Future<AttendanceFullRestoreResult>> _inFlight = {};

  Future<AttendanceFullRestoreResult> restore({
    required AccountSessionLease lease,
    required String businessId,
    required bool manual,
    AttendanceRestoreProgressListener? onProgress,
  }) {
    lease.ensureCurrent();
    final key = '${lease.ownerUserId}:$businessId';
    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _restore(
      lease: lease,
      businessId: businessId,
      manual: manual,
      onProgress: onProgress,
    );
    _inFlight[key] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
  }

  Future<AttendanceFullRestoreResult> _restore({
    required AccountSessionLease lease,
    required String businessId,
    required bool manual,
    required AttendanceRestoreProgressListener? onProgress,
  }) async {
    var progress = await _local.fullRestoreProgress(
      lease: lease,
      businessId: businessId,
    );
    final resumable =
        progress?.status == AttendanceRestoreStatuses.inProgress ||
        progress?.status == AttendanceRestoreStatuses.pausedOutbox;

    if (!manual && !resumable) {
      final hasLocalAttendance = await _local.hasLocalAttendanceForBusiness(
        lease: lease,
        businessId: businessId,
      );
      lease.ensureCurrent();
      if (hasLocalAttendance) {
        return AttendanceFullRestoreResult(skipped: true, progress: progress);
      }
    }

    if (await _local.hasPendingAttendanceOutbox(lease: lease)) {
      lease.ensureCurrent();
      if (resumable) {
        progress = await _local.pauseFullRestoreForOutbox(
          lease: lease,
          businessId: businessId,
        );
        onProgress?.call(progress!);
      }
      return AttendanceFullRestoreResult(
        deferredForOutbox: true,
        progress: progress,
      );
    }

    if (progress == null ||
        (manual && !resumable) ||
        (!manual && progress.status == AttendanceRestoreStatuses.completed)) {
      progress = await _local.beginFullRestore(
        lease: lease,
        businessId: businessId,
      );
    }
    lease.ensureCurrent();
    onProgress?.call(progress);

    var cursor = progress.nextCursor;
    final seenCursors = <String>{?cursor};
    while (true) {
      lease.ensureCurrent();
      if (await _local.hasPendingAttendanceOutbox(lease: lease)) {
        progress = await _local.pauseFullRestoreForOutbox(
          lease: lease,
          businessId: businessId,
        );
        onProgress?.call(progress!);
        return AttendanceFullRestoreResult(
          deferredForOutbox: true,
          processed: true,
          progress: progress,
        );
      }

      final page = await _remote.fetchRestorePage(
        lease: lease,
        businessId: businessId,
        cursor: cursor,
      );
      final imported = await _local.importFullRestorePage(
        lease: lease,
        businessId: businessId,
        page: page,
        expectedCursor: cursor,
      );
      if (imported.deferredForOutbox) {
        progress = await _local.fullRestoreProgress(
          lease: lease,
          businessId: businessId,
        );
        onProgress?.call(progress!);
        return AttendanceFullRestoreResult(
          deferredForOutbox: true,
          processed: true,
          progress: progress,
        );
      }

      progress = await _local.fullRestoreProgress(
        lease: lease,
        businessId: businessId,
      );
      if (progress == null) {
        throw StateError('Attendance restore progress disappeared.');
      }
      lease.ensureCurrent();
      onProgress?.call(progress);
      if (!page.hasMore) {
        return AttendanceFullRestoreResult(processed: true, progress: progress);
      }

      final nextCursor = page.nextCursor;
      if (nextCursor == null || !seenCursors.add(nextCursor)) {
        throw StateError('Attendance restore cursor did not advance.');
      }
      cursor = nextCursor;
    }
  }
}
