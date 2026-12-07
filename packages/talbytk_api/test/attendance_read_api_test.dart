import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for AttendanceReadApi
void main() {
  final instance = TalbytkApi().getAttendanceReadApi();

  group(AttendanceReadApi, () {
    // Inclusive work dates, maximum 31 days and 5000 records.
    //
    //Future<AttendanceHistory> attendanceHistory(String business, String fromWorkDate, String toWorkDate) async
    test('test attendanceHistory', () async {
      // TODO
    });

    // Complete authoritative context for the current actor and business. Excludes PIN secrets.
    //
    //Future<AttendanceSnapshot> attendanceSnapshot(String business) async
    test('test attendanceSnapshot', () async {
      // TODO
    });

  });
}
