import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for AttendanceEventApi
void main() {
  final instance = TalbytkApi().getAttendanceEventApi();

  group(AttendanceEventApi, () {
    // Reject and correct require reason. Only correction accepts official_at, in UTC with whole seconds.
    //
    //Future<AttendanceReviewResult> attendanceEventsReview(String business, String record, AttendanceReviewRequest attendanceReviewRequest) async
    test('test attendanceEventsReview', () async {
      // TODO
    });

    // Key must match attendance:{operation}:{client_attendance_id}. Checkout requires accepted check-in. Offline time requires review.
    //
    //Future<AttendanceEventReceipt> attendanceEventsSync(String business, AttendanceEventRequest attendanceEventRequest) async
    test('test attendanceEventsSync', () async {
      // TODO
    });

  });
}
