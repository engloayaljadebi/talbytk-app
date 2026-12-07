import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for AttendancePinApi
void main() {
  final instance = TalbytkApi().getAttendancePinApi();

  group(AttendancePinApi, () {
    // Sensitive response; do not log or cache.
    //
    //Future<AttendancePinMaterial> attendancePinProvision(String business, String membership, AttendancePinRequest attendancePinRequest) async
    test('test attendancePinProvision', () async {
      // TODO
    });

    //Future<AttendancePinVersion> attendancePinRevoke(String business, String membership) async
    test('test attendancePinRevoke', () async {
      // TODO
    });

    //Future<AttendancePinVersion> attendancePinSet(String business, String membership, AttendancePinRequest attendancePinRequest) async
    test('test attendancePinSet', () async {
      // TODO
    });

  });
}
