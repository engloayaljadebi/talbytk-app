# talbytk_api.api.CatalogSchemaApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**catalogSchemaAllCategories**](CatalogSchemaApi.md#catalogschemaallcategories) | **GET** /product-categories | 
[**catalogSchemaAttributes**](CatalogSchemaApi.md#catalogschemaattributes) | **GET** /businesses/{business}/product-categories/{productCategory}/attributes | 
[**catalogSchemaCategories**](CatalogSchemaApi.md#catalogschemacategories) | **GET** /businesses/{business}/product-categories | 


# **catalogSchemaAllCategories**
> CatalogSchemaAllCategories200Response catalogSchemaAllCategories()



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getCatalogSchemaApi();

try {
    final response = api.catalogSchemaAllCategories();
    print(response);
} on DioException catch (e) {
    print('Exception when calling CatalogSchemaApi->catalogSchemaAllCategories: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CatalogSchemaAllCategories200Response**](CatalogSchemaAllCategories200Response.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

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
> CatalogSchemaAllCategories200Response catalogSchemaCategories(business)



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

[**CatalogSchemaAllCategories200Response**](CatalogSchemaAllCategories200Response.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

