import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// A local snapshot for attendance policy evaluation.
/// This snapshot is not, by itself, permission to record a punch.
final class AttendanceLocalContext {
  AttendanceLocalContext({
    required this.actor,
    required this.employee,
    required this.location,
    required List<String> actorRoles,
    required List<String> employeeRoles,
    required List<EmployeeWorkScheduleRecord> schedules,
    required List<EmployeeLeaveRecord> leaves,
    this.hasAnyEffectiveSchedule = false,
  }) : actorRoles = List.unmodifiable(actorRoles),
       employeeRoles = List.unmodifiable(employeeRoles),
       schedules = List.unmodifiable(schedules),
       leaves = List.unmodifiable(leaves);

  final BusinessMembershipCacheRecord actor;
  final BusinessMembershipCacheRecord employee;
  final BusinessLocationCacheRecord location;

  final List<String> actorRoles;
  final List<String> employeeRoles;

  final List<EmployeeWorkScheduleRecord> schedules;
  final List<EmployeeLeaveRecord> leaves;
  final bool hasAnyEffectiveSchedule;
}

final class AttendanceContextLocalDataSource {
  AttendanceContextLocalDataSource(this._database);

  final AppDatabase _database;

  void _validateId(String value) {
    if (value.isEmpty || value.trim() != value || value.length > 36) {
      throw ArgumentError('Invalid context identifier.');
    }
  }

  DateTime _parseWorkDate(String value) {
    final parsed = DateTime.tryParse(value);

    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
        parsed == null ||
        parsed.toIso8601String().substring(0, 10) != value) {
      throw ArgumentError('Invalid work date.');
    }

    return parsed;
  }

  void _requireFresh(DateTime expiresAt, DateTime now, String resource) {
    if (!expiresAt.isAfter(now)) {
      throw StateError('$resource cache expired.');
    }
  }

  List<String> _decodeRoles(String value) {
    final decoded = jsonDecode(value);

    if (decoded is! List ||
        decoded.any(
          (role) =>
              role is! String || role.trim().isEmpty || role.trim() != role,
        )) {
      throw StateError('Invalid cached role codes.');
    }

    return decoded.cast<String>().toSet().toList();
  }

  Future<AttendanceLocalContext> loadForWorkDate({
    required AccountSessionLease lease,
    required String businessId,
    required String employeeMembershipId,
    required String workDate,
    required DateTime now,
  }) async {
    lease.ensureCurrent();

    _validateId(businessId);
    _validateId(employeeMembershipId);

    final date = _parseWorkDate(workDate);

    final result = await _database.transaction(() async {
      lease.ensureCurrent();

      // Resolve the actor using the authenticated account,
      // never using a caller-supplied ownerUserId.
      final actor =
          await (_database.select(_database.businessMembershipCacheRecords)
                ..where(
                  (row) =>
                      row.ownerUserId.equals(lease.ownerUserId) &
                      row.userId.equals(lease.ownerUserId) &
                      row.businessId.equals(businessId),
                ))
              .getSingleOrNull();

      lease.ensureCurrent();

      if (actor == null || actor.status != 'active') {
        throw StateError('Active actor membership required.');
      }

      _requireFresh(actor.cacheExpiresAt, now, 'Actor');

      final employee =
          await (_database.select(_database.businessMembershipCacheRecords)
                ..where(
                  (row) =>
                      row.ownerUserId.equals(lease.ownerUserId) &
                      row.businessMembershipId.equals(employeeMembershipId) &
                      row.businessId.equals(businessId),
                ))
              .getSingleOrNull();

      lease.ensureCurrent();

      if (employee == null || employee.status != 'active') {
        throw StateError('Active employee membership required.');
      }

      _requireFresh(employee.cacheExpiresAt, now, 'Employee');

      final location =
          await (_database.select(_database.businessLocationCacheRecords)
                ..where(
                  (row) =>
                      row.ownerUserId.equals(lease.ownerUserId) &
                      row.businessId.equals(businessId),
                ))
              .getSingleOrNull();

      lease.ensureCurrent();

      if (location == null ||
          location.locationId.trim().isEmpty ||
          location.timezone.trim().isEmpty) {
        throw StateError('Valid business location required.');
      }

      _requireFresh(location.cacheExpiresAt, now, 'Location');

      final schedules =
          await (_database.select(_database.employeeWorkScheduleRecords)..where(
                (row) =>
                    row.ownerUserId.equals(lease.ownerUserId) &
                    row.businessMembershipId.equals(employeeMembershipId) &
                    row.businessLocationId.equals(location.locationId) &
                    row.dayOfWeek.equals(date.weekday) &
                    row.effectiveFrom.isSmallerOrEqualValue(workDate) &
                    (row.effectiveTo.isNull() |
                        row.effectiveTo.isBiggerOrEqualValue(workDate)),
              ))
              .get();

      lease.ensureCurrent();

      final anyEffectiveSchedule =
          await (_database.select(_database.employeeWorkScheduleRecords)
                ..where(
                  (row) =>
                      row.ownerUserId.equals(lease.ownerUserId) &
                      row.businessMembershipId.equals(employeeMembershipId) &
                      row.businessLocationId.equals(location.locationId) &
                      row.effectiveFrom.isSmallerOrEqualValue(workDate) &
                      (row.effectiveTo.isNull() |
                          row.effectiveTo.isBiggerOrEqualValue(workDate)),
                )
                ..limit(1))
              .getSingleOrNull();

      lease.ensureCurrent();

      final leaves =
          await (_database.select(_database.employeeLeaveRecords)..where(
                (row) =>
                    row.ownerUserId.equals(lease.ownerUserId) &
                    row.businessMembershipId.equals(employeeMembershipId) &
                    row.deletedAt.isNull() &
                    row.startsOn.isSmallerOrEqualValue(workDate) &
                    row.endsOn.isBiggerOrEqualValue(workDate),
              ))
              .get();

      lease.ensureCurrent();

      return AttendanceLocalContext(
        actor: actor,
        employee: employee,
        location: location,
        actorRoles: _decodeRoles(actor.roleCodesJson),
        employeeRoles: _decodeRoles(employee.roleCodesJson),
        schedules: schedules,
        leaves: leaves,
        hasAnyEffectiveSchedule: anyEffectiveSchedule != null,
      );
    });

    lease.ensureCurrent();

    return result;
  }
}
