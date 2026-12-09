import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_support.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

enum AttendanceRecordSyncState { synced, pendingSync, failedSync }

final class AttendanceMemberSummary {
  const AttendanceMemberSummary({
    required this.membershipId,
    required this.userId,
    required this.displayName,
    this.username,
    this.pinEnrolled = false,
    this.attendancePinVersion = 0,
    required this.roleCodes,
    required this.isManagerOrOwner,
  });

  final String membershipId;
  final String userId;
  final String displayName;
  final String? username;
  final bool pinEnrolled;
  final int attendancePinVersion;
  final List<String> roleCodes;
  final bool isManagerOrOwner;
}

final class AttendanceManagedRecordItem {
  const AttendanceManagedRecordItem({
    required this.record,
    required this.syncState,
    required this.hasOutboxOperation,
  });

  final AttendanceRecord record;
  final AttendanceRecordSyncState syncState;
  final bool hasOutboxOperation;

  /// Only server-confirmed records with no pending/failed outbox entries
  /// may be reviewed by a manager.
  bool get canReview =>
      record.serverAttendanceId != null && !hasOutboxOperation;

  bool get needsReview =>
      record.requiresReview ||
      record.checkInApprovalStatus == 'pending' ||
      (record.checkOutAt != null && record.checkOutApprovalStatus == 'pending');
}

final class AttendanceLocalBusinessOverview {
  const AttendanceLocalBusinessOverview({
    required this.location,
    required this.members,
    required this.actorIsManagerOrOwner,
    required this.cacheExpired,
  });

  final BusinessLocationCacheRecord? location;
  final List<AttendanceMemberSummary> members;
  final bool actorIsManagerOrOwner;
  final bool cacheExpired;
}

/// Read-only local query layer for attendance management (history, review,
/// schedules, leaves, and cached role access).
final class AttendanceManagementLocalDataSource {
  AttendanceManagementLocalDataSource(
    this._db, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
  }

  final AppDatabase _db;
  final DateTime Function() _clock;
  static bool _tzReady = false;

  static List<String> decodeRoles(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {}
    return const [];
  }

  static bool hasManagerRole(List<String> roles) {
    return roles.contains('owner') || roles.contains('manager');
  }

  static String formatMemberDisplayName({
    required String membershipId,
    required String memberUserId,
    required List<String> roles,
    String? cachedDisplayName,
    String? cachedUsername,
    AuthUserEntity? currentUser,
  }) {
    final roleLabel = roles.contains('owner')
        ? 'مالك'
        : roles.contains('manager')
        ? 'مدير'
        : 'موظف';
    final isCurrent = currentUser != null && memberUserId == currentUser.id;
    final resolvedName = _firstNonEmpty([
      cachedDisplayName,
      if (isCurrent) currentUser.displayName,
    ]);
    final resolvedUsername = _firstNonEmpty([
      cachedUsername,
      if (isCurrent) currentUser.username,
    ]);
    if (resolvedName != null) {
      if (resolvedUsername != null && resolvedUsername != resolvedName) {
        return '$resolvedName (@$resolvedUsername · $roleLabel)';
      }
      return '$resolvedName ($roleLabel)';
    }
    if (resolvedUsername != null) {
      return '@$resolvedUsername ($roleLabel)';
    }
    final id = membershipId.trim();
    // UUIDv7 shares its leading timestamp prefix across coworkers; tail hex differentiates rows.
    final shortId = id.length > 6 ? id.substring(id.length - 6) : id;
    return '$roleLabel #$shortId';
  }

  static String? _firstNonEmpty(List<String?> candidates) {
    for (final candidate in candidates) {
      final trimmed = candidate?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  Future<void> updateCachedMemberPinState({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required bool pinEnrolled,
    required int pinVersion,
  }) async {
    lease.ensureCurrent();
    await (_db.update(_db.businessMembershipCacheRecords)..where(
          (t) =>
              t.ownerUserId.equals(lease.ownerUserId) &
              t.businessId.equals(businessId) &
              t.businessMembershipId.equals(membershipId),
        ))
        .write(
          BusinessMembershipCacheRecordsCompanion(
            pinEnrolled: Value(pinEnrolled),
            attendancePinVersion: Value(pinVersion),
          ),
        );
    lease.ensureCurrent();
  }

  /// Returns a cached business ID where [ownerUserId] holds an active
  /// `owner` or `manager` role, or `null` when unavailable or `staff`-only.
  Future<String?> findCachedManagerBusinessId({
    required String ownerUserId,
    String? preferredBusinessId,
  }) async {
    final rows =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.userId.equals(ownerUserId) &
                  t.status.equals('active') &
                  (preferredBusinessId != null
                      ? t.businessId.equals(preferredBusinessId)
                      : const Constant(true)),
            ))
            .get();
    for (final row in rows) {
      if (hasManagerRole(decodeRoles(row.roleCodesJson))) {
        return row.businessId;
      }
    }
    return null;
  }

  /// Returns `true` only when a cached active membership exists for this user
  /// and business without `owner` or `manager` privileges (e.g. `staff`).
  Future<bool> isCachedStaffOnly({
    required String ownerUserId,
    required String businessId,
  }) async {
    final rows =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.userId.equals(ownerUserId) &
                  t.businessId.equals(businessId) &
                  t.status.equals('active'),
            ))
            .get();
    if (rows.isEmpty) return false;
    return !rows.any((r) => hasManagerRole(decodeRoles(r.roleCodesJson)));
  }

  Future<AttendanceLocalBusinessOverview> loadBusinessOverview({
    required AccountSessionLease lease,
    required String businessId,
    AuthUserEntity? currentUser,
  }) async {
    lease.ensureCurrent();
    final now = _clock().toUtc();

    final location =
        await (_db.select(_db.businessLocationCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();

    final rawMembers =
        await (_db.select(_db.businessMembershipCacheRecords)
              ..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.businessId.equals(businessId) &
                    t.status.equals('active'),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.joinedAt)]))
            .get();
    lease.ensureCurrent();

    var actorIsManager = false;
    final members = <AttendanceMemberSummary>[];
    for (final member in rawMembers) {
      final roles = decodeRoles(member.roleCodesJson);
      final isMgr = hasManagerRole(roles);
      if (member.userId == lease.ownerUserId && isMgr) {
        actorIsManager = true;
      }
      final username = _firstNonEmpty([
        member.username,
        if (currentUser != null && member.userId == currentUser.id)
          currentUser.username,
      ]);
      members.add(
        AttendanceMemberSummary(
          membershipId: member.businessMembershipId,
          userId: member.userId,
          displayName: formatMemberDisplayName(
            membershipId: member.businessMembershipId,
            memberUserId: member.userId,
            roles: roles,
            cachedDisplayName: member.displayName,
            cachedUsername: member.username,
            currentUser: currentUser,
          ),
          username: username,
          pinEnrolled: member.pinEnrolled,
          attendancePinVersion: member.attendancePinVersion,
          roleCodes: roles,
          isManagerOrOwner: isMgr,
        ),
      );
    }

    final expired =
        location == null ||
        rawMembers.isEmpty ||
        !location.cacheExpiresAt.isAfter(now) ||
        rawMembers.any((m) => !m.cacheExpiresAt.isAfter(now));

    return AttendanceLocalBusinessOverview(
      location: location,
      members: List<AttendanceMemberSummary>.unmodifiable(members),
      actorIsManagerOrOwner: actorIsManager,
      cacheExpired: expired,
    );
  }

  Future<List<AttendanceManagedRecordItem>> loadHistoryRecords({
    required AccountSessionLease lease,
    required String businessId,
    required String fromWorkDate,
    required String toWorkDate,
    String? membershipIdFilter,
  }) async {
    lease.ensureCurrent();
    AttendanceRemoteSupport.requireDateRangeWithin31Days(
      fromWorkDate,
      toWorkDate,
    );

    final memberRows =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .get();
    lease.ensureCurrent();

    final allowedMemberships = memberRows
        .map((m) => m.businessMembershipId)
        .toSet();
    if (membershipIdFilter != null &&
        !allowedMemberships.contains(membershipIdFilter)) {
      return const [];
    }
    if (allowedMemberships.isEmpty) {
      return const [];
    }

    final records =
        await (_db.select(_db.attendanceRecords)
              ..where((t) {
                var predicate =
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.workDate.isBiggerOrEqualValue(fromWorkDate) &
                    t.workDate.isSmallerOrEqualValue(toWorkDate);
                if (membershipIdFilter != null) {
                  predicate =
                      predicate &
                      t.businessMembershipId.equals(membershipIdFilter);
                } else {
                  predicate =
                      predicate &
                      t.businessMembershipId.isIn(allowedMemberships.toList());
                }
                return predicate;
              })
              ..orderBy([
                (t) => OrderingTerm.desc(t.workDate),
                (t) => OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    lease.ensureCurrent();

    if (records.isEmpty) return const [];

    final recordIds = records.map((r) => r.id).toList(growable: false);
    final operations =
        await (_db.select(_db.syncOperations)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.entityType.equals('attendance') &
                  t.entityId.isIn(recordIds),
            ))
            .get();
    lease.ensureCurrent();

    final opsByEntity = <String, List<SyncOperation>>{};
    for (final op in operations) {
      opsByEntity.putIfAbsent(op.entityId, () => []).add(op);
    }

    return records
        .map((record) {
          final ops = opsByEntity[record.id] ?? const [];
          final hasOps = ops.isNotEmpty;
          final hasFailed = ops.any((o) => o.status == 'failed');
          final syncState = !hasOps && record.serverAttendanceId != null
              ? AttendanceRecordSyncState.synced
              : hasFailed
              ? AttendanceRecordSyncState.failedSync
              : AttendanceRecordSyncState.pendingSync;
          return AttendanceManagedRecordItem(
            record: record,
            syncState: syncState,
            hasOutboxOperation: hasOps,
          );
        })
        .toList(growable: false);
  }

  Future<List<EmployeeWorkScheduleRecord>> loadSchedules({
    required AccountSessionLease lease,
    required String businessId,
    String? membershipIdFilter,
  }) async {
    lease.ensureCurrent();
    final memberRows =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .get();
    lease.ensureCurrent();

    final allowed = memberRows.map((m) => m.businessMembershipId).toSet();
    if (allowed.isEmpty) return const [];
    if (membershipIdFilter != null && !allowed.contains(membershipIdFilter)) {
      return const [];
    }

    final rows =
        await (_db.select(_db.employeeWorkScheduleRecords)
              ..where((t) {
                var predicate = t.ownerUserId.equals(lease.ownerUserId);
                if (membershipIdFilter != null) {
                  predicate =
                      predicate &
                      t.businessMembershipId.equals(membershipIdFilter);
                } else {
                  predicate =
                      predicate & t.businessMembershipId.isIn(allowed.toList());
                }
                return predicate;
              })
              ..orderBy([
                (t) => OrderingTerm.asc(t.dayOfWeek),
                (t) => OrderingTerm.desc(t.effectiveFrom),
              ]))
            .get();
    lease.ensureCurrent();
    return rows;
  }

  Future<List<EmployeeLeaveRecord>> loadLeaves({
    required AccountSessionLease lease,
    required String businessId,
    String? membershipIdFilter,
  }) async {
    lease.ensureCurrent();
    final memberRows =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .get();
    lease.ensureCurrent();

    final allowed = memberRows.map((m) => m.businessMembershipId).toSet();
    if (allowed.isEmpty) return const [];
    if (membershipIdFilter != null && !allowed.contains(membershipIdFilter)) {
      return const [];
    }

    final rows =
        await (_db.select(_db.employeeLeaveRecords)
              ..where((t) {
                var predicate =
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.deletedAt.isNull();
                if (membershipIdFilter != null) {
                  predicate =
                      predicate &
                      t.businessMembershipId.equals(membershipIdFilter);
                } else {
                  predicate =
                      predicate & t.businessMembershipId.isIn(allowed.toList());
                }
                return predicate;
              })
              ..orderBy([(t) => OrderingTerm.desc(t.startsOn)]))
            .get();
    lease.ensureCurrent();
    return rows;
  }

  /// Converts a civil date (`YYYY-MM-DD`) and local wall-clock time (`hour`,
  /// `minute`, `second`) in [timezone] into a UTC ISO-8601 instant formatted as
  /// `YYYY-MM-DDTHH:MM:SSZ`.
  String localWallTimeToUtcIso({
    required String workDate,
    required int hour,
    required int minute,
    int second = 0,
    required String timezone,
  }) {
    final parsedDate = AttendanceWorkCalendar.parseDate(workDate);
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59 || second < 0 || second > 59) {
      throw ArgumentError('Invalid local wall-clock time.');
    }
    final location = tz.getLocation(timezone);
    final local = tz.TZDateTime(
      location,
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      hour,
      minute,
      second,
    );
    final utc = local.toUtc();
    return '${utc.year.toString().padLeft(4, '0')}-'
        '${utc.month.toString().padLeft(2, '0')}-'
        '${utc.day.toString().padLeft(2, '0')}T'
        '${utc.hour.toString().padLeft(2, '0')}:'
        '${utc.minute.toString().padLeft(2, '0')}:'
        '${utc.second.toString().padLeft(2, '0')}Z';
  }

  tz.TZDateTime? instantToBusinessTime(DateTime? utcInstant, String timezone) {
    if (utcInstant == null) return null;
    return tz.TZDateTime.from(utcInstant.toUtc(), tz.getLocation(timezone));
  }

  String formatTimeInTimezone(DateTime? utcInstant, String timezone) {
    final local = instantToBusinessTime(utcInstant, timezone);
    if (local == null) return '—';
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
