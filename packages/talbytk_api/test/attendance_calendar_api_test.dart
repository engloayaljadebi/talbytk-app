import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for AttendanceCalendarApi
void main() {
  final instance = TalbytkApi().getAttendanceCalendarApi();

  group(AttendanceCalendarApi, () {
    //Future<AttendanceVersionedId> attendanceCalendarLeaveCancel(String business, String membership, String leave, AttendanceLeaveCancelRequest attendanceLeaveCancelRequest) async
    test('test attendanceCalendarLeaveCancel', () async {
      // TODO
    });

    //Future<AttendanceVersionedId> attendanceCalendarLeaveCreate(String business, String membership, AttendanceLeaveCreateRequest attendanceLeaveCreateRequest) async
    test('test attendanceCalendarLeaveCreate', () async {
      // TODO
    });

    // Rest day requires null times and offset zero. Working shift requires both times.
    //
    //Future<AttendanceVersionedId> attendanceCalendarScheduleCreate(String business, String membership, AttendanceScheduleCreateRequest attendanceScheduleCreateRequest) async
    test('test attendanceCalendarScheduleCreate', () async {
      // TODO
    });

    // Creates a new dated schedule and closes the previous version.
    //
    //Future<AttendanceScheduleRevision> attendanceCalendarScheduleRevise(String business, String membership, String schedule, AttendanceScheduleReviseRequest attendanceScheduleReviseRequest) async
    test('test attendanceCalendarScheduleRevise', () async {
      // TODO
    });

  });
}
