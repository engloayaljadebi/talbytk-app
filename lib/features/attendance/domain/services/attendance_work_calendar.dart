/// A civil-time schedule calculation.
///
/// UTC DateTime values here encode calendar components only.
/// They are NOT real UTC event timestamps.
///
/// The caller must first resolve the actual instant into the
/// business location's IANA timezone.
final class AttendanceShiftWindow {
  AttendanceShiftWindow._({
    required this.workDate,
    required this.start,
    required this.end,
  });

  final String workDate;
  final DateTime start;
  final DateTime end;

  factory AttendanceShiftWindow({
    required String workDate,
    required String startsAt,
    required String endsAt,
    required int endDayOffset,
  }) {
    final date = AttendanceWorkCalendar.parseDate(workDate);

    if (endDayOffset != 0 && endDayOffset != 1) {
      throw ArgumentError('Invalid shift day offset.');
    }

    final startSeconds = AttendanceWorkCalendar.parseTime(startsAt);

    final endSeconds = AttendanceWorkCalendar.parseTime(endsAt);

    if (endDayOffset == 0 && endSeconds <= startSeconds) {
      throw ArgumentError('Invalid same-day shift.');
    }

    if (endDayOffset == 1 && endSeconds > startSeconds) {
      throw ArgumentError('Invalid overnight shift.');
    }

    return AttendanceShiftWindow._(
      workDate: workDate,
      start: date.add(Duration(seconds: startSeconds)),
      end: date.add(Duration(days: endDayOffset, seconds: endSeconds)),
    );
  }

  bool containsCivilTime(DateTime localWallTime) {
    final civil = AttendanceWorkCalendar.civilComponents(localWallTime);

    return !civil.isBefore(start) && civil.isBefore(end);
  }
}

final class AttendanceWorkCalendar {
  const AttendanceWorkCalendar();

  static DateTime civilComponents(DateTime value) {
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }

  static DateTime parseDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);

    if (match == null) {
      throw ArgumentError('Invalid work date.');
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    final date = DateTime.utc(year, month, day);

    if (year < 1 ||
        date.year != year ||
        date.month != month ||
        date.day != day) {
      throw ArgumentError('Invalid calendar date.');
    }

    return date;
  }

  static int parseTime(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2}):(\d{2})$').firstMatch(value);

    if (match == null) {
      throw ArgumentError('Invalid shift time.');
    }

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final second = int.parse(match.group(3)!);

    if (hour > 23 || minute > 59 || second > 59) {
      throw ArgumentError('Invalid shift time.');
    }

    return hour * 3600 + minute * 60 + second;
  }

  static String formatDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  List<String> candidateWorkDates(DateTime localWallTime) {
    final today = DateTime.utc(
      localWallTime.year,
      localWallTime.month,
      localWallTime.day,
    );

    return List.unmodifiable([
      formatDate(today),
      formatDate(today.subtract(const Duration(days: 1))),
    ]);
  }

  /// Resolves an event inside exactly one known shift.
  ///
  /// A null result means that no known shift contains the event.
  /// It does not decide whether an exceptional punch is allowed.
  String? resolveScheduledWorkDate({
    required DateTime localWallTime,
    required Iterable<AttendanceShiftWindow> windows,
  }) {
    final matches = windows
        .where((window) => window.containsCivilTime(localWallTime))
        .toList();

    if (matches.length > 1) {
      throw StateError('Ambiguous overlapping work shifts.');
    }

    return matches.isEmpty ? null : matches.single.workDate;
  }
}
