import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Persists only authoritative context, not attendance punches or PIN secrets.
/// This is not a runtime provisioning or PIN-revocation implementation.
final class AttendanceSnapshotLocalDataSource {
  AttendanceSnapshotLocalDataSource(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
  }

  final AppDatabase _db;
  final DateTime Function() _clock;
  static bool _tzReady = false;

  String? _normalizeOptionalText(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  void _require(bool condition) {
    if (!condition) throw StateError('Invalid attendance snapshot.');
  }

  void _id(String value) {
    _require(RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    ).firstMatch(value)?.group(0) == value);
  }

  DateTime _instant(String? value) {
    if (value == null ||
        RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$')
            .firstMatch(value)?.group(0) != value) {
      throw StateError('Invalid snapshot timestamp.');
    }
    AttendanceWorkCalendar.parseDate(value.substring(0, 10));
    AttendanceWorkCalendar.parseTime(value.substring(11, 19));
    return DateTime.parse(value).toUtc();
  }

  void _fresh(DateTime generated, DateTime expires) {
    final now = _clock().toUtc();
    _require(!generated.isAfter(now) &&
        expires.isAfter(now) &&
        expires.difference(generated) == const Duration(hours: 24));
  }

  Future<void> replaceSnapshot({
    required AccountSessionLease lease,
    required String businessId,
    required api.AttendanceSnapshot snapshot,
  }) async {
    lease.ensureCurrent();
    final owner = lease.ownerUserId;
    _id(owner);
    _id(businessId);
    _id(snapshot.actorMembershipId);
    _require(snapshot.schemaVersion == api.AttendanceSnapshotSchemaVersionEnum.number1 &&
        snapshot.complete &&
        snapshot.ownerUserId == owner &&
        snapshot.businessId == businessId &&
        snapshot.location.businessId == businessId);
    final generated = _instant(snapshot.generatedAt);
    final expires = _instant(snapshot.expiresAt);
    _fresh(generated, expires);

    final location = snapshot.location;
    _id(location.id);
    _require(location.name.trim().isNotEmpty &&
        location.name.length <= 100 &&
        location.timezone.length <= 64);
    tz.getLocation(location.timezone);

    final members = <String>{};
    final users = <String>{};
    final memberRows = <BusinessMembershipCacheRecordsCompanion>[];
    var actors = 0;
    for (final m in snapshot.memberships) {
      _id(m.businessMembershipId);
      _id(m.userId);
      _require(m.businessId == businessId &&
          m.status == api.AttendanceSnapshotMembershipStatusEnum.active &&
          members.add(m.businessMembershipId) &&
          users.add(m.userId) &&
          m.attendancePinVersion >= 0 &&
          (!m.pinEnrolled || m.attendancePinVersion > 0));
      final roles = m.roleCodes.toList();
      _require(roles.every((r) => r.isNotEmpty && r.trim() == r) &&
          roles.toSet().length == roles.length);
      if (m.userId == owner) {
        _require(m.businessMembershipId == snapshot.actorMembershipId &&
            (roles.contains('owner') || roles.contains('manager')));
        actors++;
      }
      final joined = _instant(m.joinedAt);
      _require(!joined.isAfter(generated));
      memberRows.add(BusinessMembershipCacheRecordsCompanion.insert(
        ownerUserId: owner,
        businessMembershipId: m.businessMembershipId,
        userId: m.userId,
        businessId: businessId,
        status: 'active',
        roleCodesJson: jsonEncode(roles),
        displayName: Value(_normalizeOptionalText(m.displayName)),
        username: Value(_normalizeOptionalText(m.username)),
        pinEnrolled: Value(m.pinEnrolled),
        attendancePinVersion: Value(m.attendancePinVersion),
        joinedAt: joined,
        cacheExpiresAt: expires,
        // Server generation is the freshness watermark, not device arrival time.
        lastSyncedAt: generated,
      ));
    }
    _require(actors == 1);

    final scheduleIds = <String>{};
    final scheduleRows = <EmployeeWorkScheduleRecordsCompanion>[];
    for (final s in snapshot.schedules) {
      _id(s.id);
      _require(scheduleIds.add(s.id) &&
          members.contains(s.businessMembershipId) &&
          s.businessLocationId == location.id &&
          s.dayOfWeek >= 1 && s.dayOfWeek <= 7 && s.version >= 1);
      final from = AttendanceWorkCalendar.parseDate(s.effectiveFrom);
      final to = s.effectiveTo == null ? null :
          AttendanceWorkCalendar.parseDate(s.effectiveTo!);
      _require(to == null || !to.isBefore(from));
      final offset = s.endDayOffset == api.AttendanceSnapshotScheduleEndDayOffsetEnum.number0 ? 0 : 1;
      if (s.isRestDay) {
        _require(s.startsAt == null && s.endsAt == null && offset == 0);
      } else {
        _require(s.startsAt != null && s.endsAt != null);
        AttendanceShiftWindow(workDate: s.effectiveFrom, startsAt: s.startsAt!,
          endsAt: s.endsAt!, endDayOffset: offset);
      }
      final created = _instant(s.createdAt);
      final updated = _instant(s.updatedAt);
      _require(!updated.isBefore(created));
      scheduleRows.add(EmployeeWorkScheduleRecordsCompanion.insert(
        id: s.id, ownerUserId: owner,
        businessMembershipId: s.businessMembershipId,
        businessLocationId: location.id, dayOfWeek: s.dayOfWeek,
        isRestDay: Value(s.isRestDay), startsAt: Value(s.startsAt),
        endsAt: Value(s.endsAt), endDayOffset: Value(offset),
        effectiveFrom: s.effectiveFrom, effectiveTo: Value(s.effectiveTo),
        version: Value(s.version), createdAt: created, updatedAt: updated,
      ));
    }

    final leaveIds = <String>{};
    final leaveRows = <EmployeeLeaveRecordsCompanion>[];
    for (final l in snapshot.leaves) {
      _id(l.id);
      _require(leaveIds.add(l.id) && members.contains(l.businessMembershipId)
          && l.version >= 1);
      final from = AttendanceWorkCalendar.parseDate(l.startsOn);
      final to = AttendanceWorkCalendar.parseDate(l.endsOn);
      _require(!to.isBefore(from));
      final created = _instant(l.createdAt);
      final updated = _instant(l.updatedAt);
      _require(!updated.isBefore(created));
      if (l.recordedByUserId != null) _id(l.recordedByUserId!);
      leaveRows.add(EmployeeLeaveRecordsCompanion.insert(
        id: l.id, ownerUserId: owner,
        businessMembershipId: l.businessMembershipId, type: l.type.name,
        startsOn: l.startsOn, endsOn: l.endsOn,
        reason: Value(l.reason), recordedByUserId: Value(l.recordedByUserId),
        version: Value(l.version), createdAt: created, updatedAt: updated,
        deletedAt: Value(l.deletedAt == null ? null : _instant(l.deletedAt)),
      ));
    }

    await _db.transaction(() async {
      lease.ensureCurrent();
      _fresh(generated, expires);
      final oldLocation = await (_db.select(_db.businessLocationCacheRecords)
        ..where((r) => r.ownerUserId.equals(owner) & r.businessId.equals(businessId)))
        .getSingleOrNull();
      lease.ensureCurrent();
      // Same-second snapshots are ambiguous: require a later server generation.
      if (oldLocation != null) {
        _require(generated.isAfter(oldLocation.lastSyncedAt));
      }
      final oldMembers = await (_db.select(_db.businessMembershipCacheRecords)
        ..where((r) => r.ownerUserId.equals(owner))).get();
      lease.ensureCurrent();
      final oldIds = <String>[];
      for (final m in oldMembers) {
        if (m.businessId == businessId) {
          _require(generated.isAfter(m.lastSyncedAt));
          oldIds.add(m.businessMembershipId);
        } else {
          _require(!members.contains(m.businessMembershipId));
        }
      }

      // Never replace or delete another account's row on a global PK collision.
      // Plain INSERT below fails and rolls back the whole transaction.
      for (final id in oldIds) {
        await (_db.delete(_db.employeeWorkScheduleRecords)
          ..where((r) => r.ownerUserId.equals(owner) & r.businessMembershipId.equals(id))).go();
        lease.ensureCurrent();
        await (_db.delete(_db.employeeLeaveRecords)
          ..where((r) => r.ownerUserId.equals(owner) & r.businessMembershipId.equals(id))).go();
        lease.ensureCurrent();
      }
      await (_db.delete(_db.businessMembershipCacheRecords)
        ..where((r) => r.ownerUserId.equals(owner) & r.businessId.equals(businessId))).go();
      lease.ensureCurrent();
      await (_db.delete(_db.businessLocationCacheRecords)
        ..where((r) => r.ownerUserId.equals(owner) & r.businessId.equals(businessId))).go();
      lease.ensureCurrent();

      await _db.into(_db.businessLocationCacheRecords).insert(
        BusinessLocationCacheRecordsCompanion.insert(
          ownerUserId: owner, businessId: businessId, locationId: location.id,
          timezone: location.timezone, name: location.name,
          cacheExpiresAt: expires, lastSyncedAt: generated,
        ));
      lease.ensureCurrent();
      for (final row in memberRows) {
        await _db.into(_db.businessMembershipCacheRecords).insert(row);
        lease.ensureCurrent();
      }
      for (final row in scheduleRows) {
        await _db.into(_db.employeeWorkScheduleRecords).insert(row);
        lease.ensureCurrent();
      }
      for (final row in leaveRows) {
        await _db.into(_db.employeeLeaveRecords).insert(row);
        lease.ensureCurrent();
      }
      _fresh(generated, expires);
      lease.ensureCurrent();
    });
    lease.ensureCurrent();
  }
}
