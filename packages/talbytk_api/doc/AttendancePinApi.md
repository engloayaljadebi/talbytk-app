# talbytk_api.api.AttendancePinApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**attendancePinProvision**](AttendancePinApi.md#attendancepinprovision) | **POST** /businesses/{business}/attendance/memberships/{membership}/pin/provision | 
[**attendancePinRevoke**](AttendancePinApi.md#attendancepinrevoke) | **DELETE** /businesses/{business}/attendance/memberships/{membership}/pin | 
[**attendancePinSet**](AttendancePinApi.md#attendancepinset) | **PUT** /businesses/{business}/attendance/memberships/{membership}/pin | 


# **attendancePinProvision**
> AttendancePinMaterial attendancePinProvision(business, membership, attendancePinRequest)



Sensitive response; do not log or cache.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendancePinApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendancePinRequest attendancePinRequest = ; // AttendancePinRequest | 

try {
    final response = api.attendancePinProvision(business, membership, attendancePinRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendancePinApi->attendancePinProvision: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **attendancePinRequest** | [**AttendancePinRequest**](AttendancePinRequest.md)|  | 

### Return type

[**AttendancePinMaterial**](AttendancePinMaterial.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendancePinRevoke**
> AttendancePinVersion attendancePinRevoke(business, membership)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendancePinApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.attendancePinRevoke(business, membership);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendancePinApi->attendancePinRevoke: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 

### Return type

[**AttendancePinVersion**](AttendancePinVersion.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendancePinSet**
> AttendancePinVersion attendancePinSet(business, membership, attendancePinRequest)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendancePinApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendancePinRequest attendancePinRequest = ; // AttendancePinRequest | 

try {
    final response = api.attendancePinSet(business, membership, attendancePinRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendancePinApi->attendancePinSet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **attendancePinRequest** | [**AttendancePinRequest**](AttendancePinRequest.md)|  | 

### Return type

[**AttendancePinVersion**](AttendancePinVersion.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

