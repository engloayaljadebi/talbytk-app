import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';

void main() {
  const calendar = AttendanceWorkCalendar();

  AttendanceShiftWindow daytime() {
    return AttendanceShiftWindow(
      workDate: '2026-12-04',
      startsAt: '08:00:00',
      endsAt: '16:00:00',
      endDayOffset: 0,
    );
  }

  AttendanceShiftWindow overnight() {
    return AttendanceShiftWindow(
      workDate: '2026-12-04',
      startsAt: '22:00:00',
      endsAt: '06:00:00',
      endDayOffset: 1,
    );
  }

  test('normal daytime shift resolves its own work date', () {
    expect(
      calendar.resolveScheduledWorkDate(
        localWallTime: DateTime.utc(2026, 12, 4, 10),
        windows: [daytime()],
      ),
      '2026-12-04',
    );
  });

  test('overnight shift belongs to the previous work date', () {
    expect(
      calendar.resolveScheduledWorkDate(
        localWallTime: DateTime.utc(2026, 12, 5, 2),
        windows: [overnight()],
      ),
      '2026-12-04',
    );
  });

  test('shift start is included', () {
    expect(
      overnight().containsCivilTime(DateTime.utc(2026, 12, 4, 22)),
      isTrue,
    );
  });

  test('shift end is excluded from interval matching', () {
    expect(
      overnight().containsCivilTime(DateTime.utc(2026, 12, 5, 6)),
      isFalse,
    );
  });

  test('outside scheduled window remains unresolved', () {
    expect(
      calendar.resolveScheduledWorkDate(
        localWallTime: DateTime.utc(2026, 12, 4, 7),
        windows: [daytime()],
      ),
      isNull,
    );
  });

  test('overlapping shifts are rejected as ambiguous', () {
    final next = AttendanceShiftWindow(
      workDate: '2026-12-05',
      startsAt: '01:00:00',
      endsAt: '09:00:00',
      endDayOffset: 0,
    );

    expect(
      () => calendar.resolveScheduledWorkDate(
        localWallTime: DateTime.utc(2026, 12, 5, 2),
        windows: [overnight(), next],
      ),
      throwsStateError,
    );
  });

  test('previous work date handles year boundary', () {
    expect(calendar.candidateWorkDates(DateTime.utc(2027, 1, 1)), [
      '2027-01-01',
      '2026-12-31',
    ]);
  });

  test('previous work date handles leap year', () {
    expect(calendar.candidateWorkDates(DateTime.utc(2028, 3, 1)), [
      '2028-03-01',
      '2028-02-29',
    ]);
  });

  test('invalid calendar dates are rejected', () {
    expect(
      () => AttendanceWorkCalendar.parseDate('2026-02-30'),
      throwsArgumentError,
    );
  });

  test('invalid wall-clock times are rejected', () {
    for (final value in ['24:00:00', '12:60:00', '12:00:60', '8:00:00']) {
      expect(
        () => AttendanceWorkCalendar.parseTime(value),
        throwsArgumentError,
      );
    }
  });

  test('invalid overnight offset is rejected', () {
    expect(
      () => AttendanceShiftWindow(
        workDate: '2026-12-04',
        startsAt: '08:00:00',
        endsAt: '16:00:00',
        endDayOffset: 1,
      ),
      throwsArgumentError,
    );
  });

  test('invalid same-day shift is rejected', () {
    expect(
      () => AttendanceShiftWindow(
        workDate: '2026-12-04',
        startsAt: '22:00:00',
        endsAt: '06:00:00',
        endDayOffset: 0,
      ),
      throwsArgumentError,
    );
  });

  test('explicit 24-hour overnight shift is supported', () {
    final window = AttendanceShiftWindow(
      workDate: '2026-12-04',
      startsAt: '08:00:00',
      endsAt: '08:00:00',
      endDayOffset: 1,
    );

    expect(window.end.difference(window.start), const Duration(hours: 24));
  });
}
