import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';

/// Calculated daily work duration for one attendance record.
final class AttendanceRecordDuration {
  const AttendanceRecordDuration({
    required this.duration,
    required this.isOpen,
    required this.isRejected,
    required this.isApproved,
  });

  final Duration? duration;
  final bool isOpen;
  final bool isRejected;
  final bool isApproved;
}

/// Aggregated attendance totals for a single business employee in a date range.
final class AttendanceEmployeeReportSummary {
  const AttendanceEmployeeReportSummary({
    required this.membershipId,
    required this.displayName,
    required this.workedDays,
    required this.completedDays,
    required this.openDays,
    required this.totalPeriods,
    required this.completedPeriods,
    required this.openPeriods,
    required this.totalDuration,
    required this.approvedDuration,
  });

  final String membershipId;
  final String displayName;
  final int workedDays;
  final int completedDays;
  final int openDays;
  final int totalPeriods;
  final int completedPeriods;
  final int openPeriods;
  final Duration totalDuration;
  final Duration approvedDuration;
}

/// Aggregated business open days/hours and per-employee worked totals for a period.
final class AttendancePeriodReport {
  const AttendancePeriodReport({
    required this.businessOpenDays,
    required this.businessCompletedDays,
    required this.businessCompletedPeriods,
    required this.openRecordsCount,
    required this.businessOpenDuration,
    required this.approvedBusinessOpenDuration,
    required this.totalEmployeesWorkedDuration,
    required this.employeeSummaries,
  });

  final int businessOpenDays;
  final int businessCompletedDays;
  final int businessCompletedPeriods;
  final int openRecordsCount;
  final Duration businessOpenDuration;
  final Duration approvedBusinessOpenDuration;
  final Duration totalEmployeesWorkedDuration;
  final List<AttendanceEmployeeReportSummary> employeeSummaries;

  AttendanceEmployeeReportSummary? findEmployee(String membershipId) {
    for (final item in employeeSummaries) {
      if (item.membershipId == membershipId) return item;
    }
    return null;
  }
}

/// Pure domain calculator for daily work durations, merged business operating
/// hours (overlapping employee shifts count once), and per-employee totals.
abstract final class AttendanceReportCalculator {
  static AttendanceRecordDuration evaluateRecord(AttendanceRecord record) {
    final checkInRejected = record.checkInApprovalStatus == 'rejected';
    final effectiveIn = record.checkInAt ?? record.checkInReportedAt;
    final hasCheckOut =
        record.checkOutAt != null || record.checkOutReportedAt != null;
    final checkOutRejected =
        hasCheckOut && record.checkOutApprovalStatus == 'rejected';

    if (checkInRejected || checkOutRejected) {
      return const AttendanceRecordDuration(
        duration: null,
        isOpen: false,
        isRejected: true,
        isApproved: false,
      );
    }

    if (effectiveIn == null) {
      return const AttendanceRecordDuration(
        duration: null,
        isOpen: false,
        isRejected: false,
        isApproved: false,
      );
    }

    final effectiveOut = record.checkOutAt ?? record.checkOutReportedAt;
    if (effectiveOut == null) {
      return const AttendanceRecordDuration(
        duration: null,
        isOpen: true,
        isRejected: false,
        isApproved: false,
      );
    }

    if (!effectiveOut.isAfter(effectiveIn)) {
      return const AttendanceRecordDuration(
        duration: null,
        isOpen: false,
        isRejected: false,
        isApproved: false,
      );
    }

    final approved =
        record.checkInApprovalStatus == 'approved' &&
        record.checkOutApprovalStatus == 'approved';

    return AttendanceRecordDuration(
      duration: effectiveOut.difference(effectiveIn),
      isOpen: false,
      isRejected: false,
      isApproved: approved,
    );
  }

  static AttendancePeriodReport buildReport({
    required List<AttendanceMemberSummary> members,
    required List<AttendanceManagedRecordItem> periodRecords,
  }) {
    final businessDatesOpened = <String>{};
    final businessDatesCompleted = <String>{};
    var openRecordsCount = 0;
    var businessCompletedPeriods = 0;

    final dailyIntervals = <String, List<({DateTime start, DateTime end})>>{};
    final approvedDailyIntervals =
        <String, List<({DateTime start, DateTime end})>>{};

    final employeeBuckets = <String, _EmployeeAccumulator>{
      for (final m in members)
        m.membershipId: _EmployeeAccumulator(
          membershipId: m.membershipId,
          displayName: m.displayName,
        ),
    };

    for (final item in periodRecords) {
      final record = item.record;
      if (record.checkInApprovalStatus == 'rejected') {
        continue;
      }

      final effectiveIn = record.checkInAt ?? record.checkInReportedAt;
      if (effectiveIn == null) {
        continue;
      }

      businessDatesOpened.add(record.workDate);

      final bucket = employeeBuckets.putIfAbsent(
        record.businessMembershipId,
        () => _EmployeeAccumulator(
          membershipId: record.businessMembershipId,
          displayName:
              AttendanceManagementLocalDataSource.formatMemberDisplayName(
                membershipId: record.businessMembershipId,
                memberUserId: '',
                roles: const [],
              ),
        ),
      );

      bucket.workedDates.add(record.workDate);
      bucket.totalPeriods++;

      final eval = evaluateRecord(record);
      if (eval.isOpen) {
        openRecordsCount++;
        bucket.openDates.add(record.workDate);
        bucket.openPeriods++;
        continue;
      }

      final duration = eval.duration;
      if (duration == null) {
        continue;
      }

      final effectiveOut = record.checkOutAt ?? record.checkOutReportedAt!;
      businessDatesCompleted.add(record.workDate);
      businessCompletedPeriods++;
      dailyIntervals.putIfAbsent(record.workDate, () => []).add((
        start: effectiveIn.toUtc(),
        end: effectiveOut.toUtc(),
      ));

      if (eval.isApproved) {
        approvedDailyIntervals.putIfAbsent(record.workDate, () => []).add((
          start: effectiveIn.toUtc(),
          end: effectiveOut.toUtc(),
        ));
      }

      bucket.completedDates.add(record.workDate);
      bucket.completedPeriods++;
      bucket.totalDuration += duration;
      if (eval.isApproved) {
        bucket.approvedDuration += duration;
      }
    }

    final businessOpenDuration = _sumMergedIntervals(dailyIntervals);
    final approvedBusinessOpenDuration = _sumMergedIntervals(
      approvedDailyIntervals,
    );

    final employeeSummaries = employeeBuckets.values
        .map(
          (b) => AttendanceEmployeeReportSummary(
            membershipId: b.membershipId,
            displayName: b.displayName,
            workedDays: b.workedDates.length,
            completedDays: b.completedDates.length,
            openDays: b.openDates.length,
            totalPeriods: b.totalPeriods,
            completedPeriods: b.completedPeriods,
            openPeriods: b.openPeriods,
            totalDuration: b.totalDuration,
            approvedDuration: b.approvedDuration,
          ),
        )
        .toList(growable: false);

    var totalEmployeesDuration = Duration.zero;
    for (final emp in employeeSummaries) {
      totalEmployeesDuration += emp.totalDuration;
    }

    return AttendancePeriodReport(
      businessOpenDays: businessDatesOpened.length,
      businessCompletedDays: businessDatesCompleted.length,
      businessCompletedPeriods: businessCompletedPeriods,
      openRecordsCount: openRecordsCount,
      businessOpenDuration: businessOpenDuration,
      approvedBusinessOpenDuration: approvedBusinessOpenDuration,
      totalEmployeesWorkedDuration: totalEmployeesDuration,
      employeeSummaries: List<AttendanceEmployeeReportSummary>.unmodifiable(
        employeeSummaries,
      ),
    );
  }

  /// Merges overlapping or contiguous employee shift intervals per work date so
  /// two coworkers covering the same hours count once toward business open time.
  static Duration _sumMergedIntervals(
    Map<String, List<({DateTime start, DateTime end})>> byDate,
  ) {
    var total = Duration.zero;
    for (final intervals in byDate.values) {
      if (intervals.isEmpty) continue;
      final sorted = [...intervals]..sort((a, b) => a.start.compareTo(b.start));
      var currentStart = sorted.first.start;
      var currentEnd = sorted.first.end;
      for (var i = 1; i < sorted.length; i++) {
        final next = sorted[i];
        if (!next.start.isAfter(currentEnd)) {
          if (next.end.isAfter(currentEnd)) {
            currentEnd = next.end;
          }
        } else {
          total += currentEnd.difference(currentStart);
          currentStart = next.start;
          currentEnd = next.end;
        }
      }
      total += currentEnd.difference(currentStart);
    }
    return total;
  }

  static String formatDurationCompact(Duration duration) {
    if (duration.inMinutes <= 0) {
      return '0س';
    }
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours == 0) {
      return '$minutesد';
    }
    if (minutes == 0) {
      return '$hoursس';
    }
    return '$hoursس $minutesد';
  }
}

final class _EmployeeAccumulator {
  _EmployeeAccumulator({required this.membershipId, required this.displayName});

  final String membershipId;
  final String displayName;
  final Set<String> workedDates = <String>{};
  final Set<String> completedDates = <String>{};
  final Set<String> openDates = <String>{};
  int totalPeriods = 0;
  int completedPeriods = 0;
  int openPeriods = 0;
  Duration totalDuration = Duration.zero;
  Duration approvedDuration = Duration.zero;
}
