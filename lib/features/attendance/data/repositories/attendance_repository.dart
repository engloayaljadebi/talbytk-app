import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

/// Required authentication boundary.
///
/// Production implementation must verify the employee PIN securely,
/// enforce expiry and attempt limits, and bind verification to the
/// captured session, business and employee membership.
typedef AttendancePinVerification =
    Future<bool> Function({
      required AccountSessionLease lease,
      required String businessId,
      required String membershipId,
      required String pin,
    });

final class AttendanceRepository {
  AttendanceRepository({
    required AppDatabase database,
    required this._verifyPin,
    DateTime Function()? clock,
    String Function()? newId,
    this._onLocalPunchRecorded,
  }) : _database = database,
       _context = AttendanceContextLocalDataSource(database),
       _local = AttendanceLocalDataSource(database),
       _clock = clock ?? DateTime.now,
       _newId = newId ?? (() => const Uuid().v4()) {
    if (!_timezoneInitialized) {
      tzdata.initializeTimeZones();
      _timezoneInitialized = true;
    }
  }

  static bool _timezoneInitialized = false;

  final AppDatabase _database;
  final AttendanceContextLocalDataSource _context;
  final AttendanceLocalDataSource _local;
  final AttendancePinVerification _verifyPin;
  final DateTime Function() _clock;
  final String Function() _newId;
  final void Function(String businessId)? _onLocalPunchRecorded;

  static const _calendar = AttendanceWorkCalendar();

  void _requireManager(AttendanceLocalContext context) {
    if (!context.actorRoles.any(
      (role) => role == 'owner' || role == 'manager',
    )) {
      throw StateError('Attendance manager permission required.');
    }
  }

  tz.TZDateTime _localTime(DateTime now, String timezone) {
    return tz.TZDateTime.from(now.toUtc(), tz.getLocation(timezone));
  }

  Future<AttendanceLocalContext> _load({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String workDate,
    required DateTime now,
  }) async {
    final context = await _context.loadForWorkDate(
      lease: lease,
      businessId: businessId,
      employeeMembershipId: membershipId,
      workDate: workDate,
      now: now,
    );

    lease.ensureCurrent();
    _requireManager(context);

    return context;
  }

  Future<AttendanceLocalContext> _resolveCheckIn({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required DateTime now,
  }) async {
    // Resolve the cached business timezone before choosing work dates.
    final initial = await _load(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      workDate: AttendanceWorkCalendar.formatDate(now.toUtc()),
      now: now,
    );

    final wallTime = _localTime(now, initial.location.timezone);

    final contexts = <String, AttendanceLocalContext>{};
    final windows = <AttendanceShiftWindow>[];

    for (final date in _calendar.candidateWorkDates(wallTime)) {
      final context = await _load(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        workDate: date,
        now: now,
      );

      contexts[date] = context;

      for (final schedule in context.schedules) {
        if (schedule.isRestDay) continue;

        windows.add(
          AttendanceShiftWindow(
            workDate: date,
            startsAt: schedule.startsAt!,
            endsAt: schedule.endsAt!,
            endDayOffset: schedule.endDayOffset,
          ),
        );
      }
    }

    final workDate = _calendar.resolveScheduledWorkDate(
      localWallTime: wallTime,
      windows: windows,
    );

    if (workDate == null) {
      throw StateError('No matching work shift.');
    }

    final context = contexts[workDate]!;

    if (context.leaves.isNotEmpty) {
      throw StateError('Employee has an active full-day leave.');
    }

    lease.ensureCurrent();
    return context;
  }

  Future<void> _requirePin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    lease.ensureCurrent();

    final verified = await _verifyPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: pin,
    );

    lease.ensureCurrent();

    if (!verified) {
      throw StateError('Employee PIN verification failed.');
    }
  }

  Future<AttendanceRecord> checkIn({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    lease.ensureCurrent();

    final result = await _database.transaction(() async {
      final initialTime = _clock().toUtc();

      await _resolveCheckIn(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        now: initialTime,
      );

      await _requirePin(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: pin,
      );

      // Revalidate after PIN verification using the current instant.
      final now = _clock().toUtc();

      if (now.isBefore(initialTime)) {
        throw StateError('Device clock moved backwards.');
      }

      final context = await _resolveCheckIn(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        now: now,
      );

      final wallTime = _localTime(now, context.location.timezone);

      final workDate = _calendar.resolveScheduledWorkDate(
        localWallTime: wallTime,
        windows: context.schedules
            .where((schedule) => !schedule.isRestDay)
            .map(
              (schedule) => AttendanceShiftWindow(
                workDate: _calendar
                    .candidateWorkDates(wallTime)
                    .firstWhere(
                      (date) =>
                          AttendanceWorkCalendar.parseDate(date).weekday ==
                          schedule.dayOfWeek,
                    ),
                startsAt: schedule.startsAt!,
                endsAt: schedule.endsAt!,
                endDayOffset: schedule.endDayOffset,
              ),
            ),
      );

      if (workDate == null) {
        throw StateError('Work date could not be resolved.');
      }

      lease.ensureCurrent();

      return _local.persistValidatedCheckIn(
        lease: lease,
        id: _newId(),
        membershipId: membershipId,
        locationId: context.location.locationId,
        timezone: context.location.timezone,
        workDate: workDate,
        reportedAt: now,
        requiresReview: true,
      );
    });

    lease.ensureCurrent();
    _onLocalPunchRecorded?.call(businessId);
    return result;
  }

  Future<AttendanceRecord> checkOut({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String workDate,
    required String pin,
  }) async {
    lease.ensureCurrent();

    final result = await _database.transaction(() async {
      final initialTime = _clock().toUtc();

      await _load(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        workDate: workDate,
        now: initialTime,
      );

      await _requirePin(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        pin: pin,
      );

      final now = _clock().toUtc();

      if (now.isBefore(initialTime)) {
        throw StateError('Device clock moved backwards.');
      }

      final context = await _load(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        workDate: workDate,
        now: now,
      );

      final existing = await _local.findForWorkDate(
        lease: lease,
        membershipId: membershipId,
        workDate: workDate,
      );

      if (existing == null ||
          existing.businessLocationId != context.location.locationId) {
        throw StateError('Matching owned attendance record required.');
      }

      // Validate the original timezone without changing its snapshot.
      _localTime(now, existing.timezoneAtEvent);

      lease.ensureCurrent();

      return _local.persistValidatedCheckOut(
        lease: lease,
        id: existing.id,
        reportedAt: now,
        requiresReview: true,
      );
    });

    lease.ensureCurrent();
    _onLocalPunchRecorded?.call(businessId);
    return result;
  }
}
