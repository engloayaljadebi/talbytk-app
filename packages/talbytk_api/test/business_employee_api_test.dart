import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for BusinessEmployeeApi
void main() {
  final instance = TalbytkApi().getBusinessEmployeeApi();

  group(BusinessEmployeeApi, () {
    // إضافة موظف جديد وربطه بالنشاط مباشرة
    //
    // يملك المالك إضافة مدير أو موظف، بينما يملك المدير إضافة موظف فقط.
    //
    //Future<BusinessEmployeeStore201Response> businessEmployeeStore(String business, StoreBusinessEmployeeRequest storeBusinessEmployeeRequest) async
    test('test businessEmployeeStore', () async {
      // TODO
    });

  });
}
