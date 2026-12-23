# talbytk_api.api.CatalogSchemaApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**catalogSchemaAttributes**](CatalogSchemaApi.md#catalogschemaattributes) | **GET** /businesses/{business}/product-categories/{productCategory}/attributes | 
[**catalogSchemaCategories**](CatalogSchemaApi.md#catalogschemacategories) | **GET** /businesses/{business}/product-categories | 


# **catalogSchemaAttributes**
> CatalogSchemaAttributes200Response catalogSchemaAttributes(business, productCategory)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getCatalogSchemaApi();
final String business = business_example; // String | 
final String productCategory = productCategory_example; // String | 

try {
    final response = api.catalogSchemaAttributes(business, productCategory);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CatalogSchemaApi->catalogSchemaAttributes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **productCategory** | **String**|  | 

### Return type

[**CatalogSchemaAttributes200Response**](CatalogSchemaAttributes200Response.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **catalogSchemaCategories**
> CatalogSchemaCategories200Response catalogSchemaCategories(business)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getCatalogSchemaApi();
final String business = business_example; // String | 

try {
    final response = api.catalogSchemaCategories(business);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CatalogSchemaApi->catalogSchemaCategories: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 

### Return type

[**CatalogSchemaCategories200Response**](CatalogSchemaCategories200Response.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

