import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for GeocodingApi
void main() {
  final instance = TalbytkApi().getGeocodingApi();

  group(GeocodingApi, () {
    // استخراج العنوان من الإحداثيات (Reverse Geocoding)
    //
    // مسار عام بحد طلبات لكل IP، يستخدم Nominatim من الخادم مع حد طلب واحد في الثانية للتطبيق كله وتخزين مؤقت للنتائج.
    //
    //Future<GeocodingReverse200Response> geocodingReverse(num lat, num lng) async
    test('test geocodingReverse', () async {
      // TODO
    });

  });
}
