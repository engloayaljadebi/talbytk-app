import 'package:drift/drift.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Automatically closes eligible open attendance records at the scheduled
/// shift end once the configured grace period has elapsed.
final class AttendanceAutoCheckOutService {
  AttendanceAutoCheckOutService({
    required AppDatabase database,
    required this._preferences,
    DateTime Function()? clock,
  }) : _db = database,
       _context = AttendanceContextLocalDataSource(database),
       _local = AttendanceLocalDataSource(database),
       _clock = clock ?? DateTime.now {
    _ensureTimeZones();
  }

  static bool _tzReady = false;

  static void _ensureTimeZones() {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
  }

  final AppDatabase _db;
  final AttendanceSyncPreferences _preferences;
  final AttendanceContextLocalDataSource _context;
  final AttendanceLocalDataSource _local;
  final DateTime Function() _clock;

  static DateTime _wholeSecondUtc(DateTime value) {
    final utc = value.toUtc();
    return DateTime.fromMillisecondsSinceEpoch(
      (utc.millisecondsSinceEpoch ~/ 1000) * 1000,
      isUtc: true,
    );
  }

  /// Resolves the scheduled shift end (as a real UTC instant) when exactly
  /// one non-rest effective shift for [workDate] contains [checkInUtc] in
  /// [timezone]. Supports overnight shifts (`endDayOffset == 1`).
  static DateTime? resolveMatchingShiftEndUtc({
    required String workDate,
    required String businessMembershipId,
    required String businessLocationId,
    required DateTime checkInUtc,
    required String timezone,
    required Iterable<EmployeeWorkScheduleRecord> schedules,
  }) {
    _ensureTimeZones();
    final DateTime parsedDate;
    final tz.Location location;
    try {
      parsedDate = AttendanceWorkCalendar.parseDate(workDate);
      location = tz.getLocation(timezone);
    } catch (_) {
      return null;
    }

    final checkInWall = tz.TZDateTime.from(checkInUtc.toUtc(), location);
    final matches = <AttendanceShiftWindow>[];

    for (final schedule in schedules) {
      if (schedule.isRestDay) continue;
      if (schedule.businessMembershipId != businessMembershipId) continue;
      if (schedule.businessLocationId != businessLocationId) continue;
      if (schedule.dayOfWeek != parsedDate.weekday) continue;
      if (schedule.effectiveFrom.compareTo(workDate) > 0) continue;
      if (schedule.effectiveTo != null &&
          schedule.effectiveTo!.compareTo(workDate) < 0) {
        continue;
      }
      final startsAt = schedule.startsAt;
      final endsAt = schedule.endsAt;
      if (startsAt == null || endsAt == null) continue;

      try {
        final window = AttendanceShiftWindow(
          workDate: workDate,
          startsAt: startsAt,
          endsAt: endsAt,
          endDayOffset: schedule.endDayOffset,
        );
        if (window.containsCivilTime(checkInWall)) {
          matches.add(window);
        }
      } catch (_) {
        // Ignore malformed schedule definitions rather than failing others.
      }
    }

    if (matches.length != 1) return null;

    final endCivil = matches.single.end;
    final endLocal = tz.TZDateTime(
      location,
      endCivil.year,
      endCivil.month,
      endCivil.day,
      endCivil.hour,
      endCivil.minute,
      endCivil.second,
    );
    return _wholeSecondUtc(endLocal.toUtc());
  }

  /// Derives whether [record]'s check-out equals its scheduled shift end to
  /// the exact second. Used for the UI "تلقائي" badge without storing a flag.
  static bool isAutoCheckOutRecord({
    required AttendanceRecord record,
    required Iterable<EmployeeWorkScheduleRecord> schedules,
  }) {
    final checkIn = record.checkInAt ?? record.checkInReportedAt;
    final checkOut = record.checkOutAt ?? record.checkOutReportedAt;
    if (checkIn == null || checkOut == null) return false;

    final shiftEndUtc = resolveMatchingShiftEndUtc(
      workDate: record.workDate,
      businessMembershipId: record.businessMembershipId,
      businessLocationId: record.businessLocationId,
      checkInUtc: checkIn,
      timezone: record.timezoneAtEvent,
      schedules: schedules,
    );
    if (shiftEndUtc == null) return false;

    return _wholeSecondUtc(checkOut) == shiftEndUtc;
  }

  /// Runs auto check-out for all cached businesses associated with the
  /// current [lease] owner. Errors on individual businesses or records are
  /// isolated so one bad entry never blocks others.
  Future<int> runForAllCachedBusinesses({
    required AccountSessionLease lease,
  }) async {
    lease.ensureCurrent();
    final memberships =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.userId.equals(lease.ownerUserId) &
                  t.status.equals('active'),
            ))
            .get();
    lease.ensureCurrent();

    final businessIds = memberships.map((m) => m.businessId).toSet();
    var totalClosed = 0;
    for (final businessId in businessIds) {
      lease.ensureCurrent();
      totalClosed += await runForBusiness(lease: lease, businessId: businessId);
    }
    return totalClosed;
  }

  /// Evaluates and closes eligible open attendance periods for [businessId].
  /// Returns the number of records closed during this run.
  Future<int> runForBusiness({
    required AccountSessionLease lease,
    required String businessId,
  }) async {
    lease.ensureCurrent();

    final AttendanceAutoCheckOutSettings settings;
    try {
      settings = await _preferences.loadAutoCheckOutSettings(
        lease.ownerUserId,
        businessId,
      );
    } on Exception {
      return 0;
    }
    lease.ensureCurrent();

    final enabledAt = settings.enabledAt;
    if (!settings.enabled || enabledAt == null) {
      return 0;
    }

    final members =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .get();
    lease.ensureCurrent();
    if (members.isEmpty) return 0;

    final membershipIds = members
        .map((m) => m.businessMembershipId)
        .where((id) => !settings.isExcluded(id))
        .toList();
    if (membershipIds.isEmpty) return 0;
    final openRecords =
        await (_db.select(_db.attendanceRecords)..where(
              (row) =>
                  row.ownerUserId.equals(lease.ownerUserId) &
                  row.businessMembershipId.isIn(membershipIds) &
                  row.checkInApprovalStatus.isNotValue('rejected') &
                  row.checkOutAt.isNull() &
                  row.checkOutReportedAt.isNull() &
                  row.checkOutReceivedAt.isNull() &
                  row.checkOutSource.isNull(),
            ))
            .get();
    lease.ensureCurrent();
    if (openRecords.isEmpty) return 0;

    final now = _clock().toUtc();
    var closed = 0;

    for (final record in openRecords) {
      lease.ensureCurrent();
      final didClose = await _tryAutoCloseRecord(
        lease: lease,
        businessId: businessId,
        record: record,
        enabledAt: enabledAt.toUtc(),
        gracePeriod: settings.gracePeriod,
        now: now,
      );
      if (didClose) closed++;
    }

    lease.ensureCurrent();
    return closed;
  }

  Future<bool> _tryAutoCloseRecord({
    required AccountSessionLease lease,
    required String businessId,
    required AttendanceRecord record,
    required DateTime enabledAt,
    required Duration gracePeriod,
    required DateTime now,
  }) async {
    final checkIn = (record.checkInReportedAt ?? record.checkInAt)?.toUtc();
    if (checkIn == null) return false;

    // 3. Check-in must have happened after auto check-out was enabled.
    if (!checkIn.isAfter(enabledAt)) return false;

    // 4. (Option A) Actor must match current account, and check-in must either
    // still have its owned outbox row or already be server-acknowledged.
    if (record.recordedByUserId != lease.ownerUserId) return false;

    final checkInOutbox =
        await (_db.select(_db.syncOperations)..where(
              (t) =>
                  t.id.equals('attendance:check_in:${record.id}') &
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.entityType.equals('attendance') &
                  t.operation.equals('check_in'),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();

    if (checkInOutbox == null && record.checkInReceivedAt == null) {
      return false;
    }

    // Load policy context (keeps manager check and cache freshness checks).
    final AttendanceLocalContext context;
    try {
      context = await _context.loadForWorkDate(
        lease: lease,
        businessId: businessId,
        employeeMembershipId: record.businessMembershipId,
        workDate: record.workDate,
        now: now,
      );
    } on StateError {
      lease.ensureCurrent();
      return false;
    } on ArgumentError {
      lease.ensureCurrent();
      return false;
    }
    lease.ensureCurrent();

    final isManager = context.actorRoles.any(
      (role) => role == 'owner' || role == 'manager',
    );
    if (!isManager) return false;
    if (context.location.locationId != record.businessLocationId) {
      return false;
    }

    // 5. Exactly one non-rest shift for workDate contains check-in time.
    final shiftEndUtc = resolveMatchingShiftEndUtc(
      workDate: record.workDate,
      businessMembershipId: record.businessMembershipId,
      businessLocationId: record.businessLocationId,
      checkInUtc: checkIn,
      timezone: record.timezoneAtEvent,
      schedules: context.schedules,
    );
    if (shiftEndUtc == null) return false;

    // Skip if shift end is not strictly after check-in.
    if (!shiftEndUtc.isAfter(_wholeSecondUtc(checkIn))) return false;

    // 6. Grace period must have elapsed.
    final closeAt = shiftEndUtc.add(gracePeriod);
    if (now.isBefore(closeAt)) return false;

    try {
      await _local.persistValidatedCheckOut(
        lease: lease,
        id: record.id,
        reportedAt: shiftEndUtc,
      );
      return true;
    } on StateError catch (error) {
      lease.ensureCurrent();
      if (error.message.toLowerCase().contains('already checked out')) {
        return false;
      }
      rethrow;
    }
  }
}
