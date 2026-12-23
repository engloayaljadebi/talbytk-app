import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for CatalogSchemaApi
void main() {
  final instance = TalbytkApi().getCatalogSchemaApi();

  group(CatalogSchemaApi, () {
    //Future<CatalogSchemaAttributes200Response> catalogSchemaAttributes(String business, String productCategory) async
    test('test catalogSchemaAttributes', () async {
      // TODO
    });

    //Future<CatalogSchemaCategories200Response> catalogSchemaCategories(String business) async
    test('test catalogSchemaCategories', () async {
      // TODO
    });

  });
}
