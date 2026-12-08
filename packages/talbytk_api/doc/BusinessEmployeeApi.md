# talbytk_api.api.BusinessEmployeeApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**businessEmployeeStore**](BusinessEmployeeApi.md#businessemployeestore) | **POST** /businesses/{business}/employees | إضافة موظف جديد وربطه بالنشاط مباشرة


# **businessEmployeeStore**
> BusinessEmployeeStore201Response businessEmployeeStore(business, storeBusinessEmployeeRequest)

إضافة موظف جديد وربطه بالنشاط مباشرة

يملك المالك إضافة مدير أو موظف، بينما يملك المدير إضافة موظف فقط.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getBusinessEmployeeApi();
final String business = business_example; // String | 
final StoreBusinessEmployeeRequest storeBusinessEmployeeRequest = ; // StoreBusinessEmployeeRequest | 

try {
    final response = api.businessEmployeeStore(business, storeBusinessEmployeeRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BusinessEmployeeApi->businessEmployeeStore: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **storeBusinessEmployeeRequest** | [**StoreBusinessEmployeeRequest**](StoreBusinessEmployeeRequest.md)|  | 

### Return type

[**BusinessEmployeeStore201Response**](BusinessEmployeeStore201Response.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

