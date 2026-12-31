# talbytk_api.api.AttendanceReadApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**attendanceHistory**](AttendanceReadApi.md#attendancehistory) | **GET** /businesses/{business}/attendance/history | 
[**attendanceRestore**](AttendanceReadApi.md#attendancerestore) | **GET** /businesses/{business}/attendance/restore | 
[**attendanceSnapshot**](AttendanceReadApi.md#attendancesnapshot) | **GET** /businesses/{business}/attendance/snapshot | 


# **attendanceHistory**
> AttendanceHistory attendanceHistory(business, fromWorkDate, toWorkDate)



Inclusive work dates, maximum 31 days and 5000 records.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceReadApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String fromWorkDate = fromWorkDate_example; // String | 
final String toWorkDate = toWorkDate_example; // String | 

try {
    final response = api.attendanceHistory(business, fromWorkDate, toWorkDate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceReadApi->attendanceHistory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **fromWorkDate** | **String**|  | 
 **toWorkDate** | **String**|  | 

### Return type

[**AttendanceHistory**](AttendanceHistory.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceRestore**
> AttendanceRestorePage attendanceRestore(business, fromWorkDate, toWorkDate, cursor)



Restore ordered attendance backup events and their current records. Cursor is signed, business-scoped, and bound to the optional inclusive date range.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceReadApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String fromWorkDate = fromWorkDate_example; // String | 
final String toWorkDate = toWorkDate_example; // String | 
final String cursor = cursor_example; // String | 

try {
    final response = api.attendanceRestore(business, fromWorkDate, toWorkDate, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceReadApi->attendanceRestore: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **fromWorkDate** | **String**|  | [optional] 
 **toWorkDate** | **String**|  | [optional] 
 **cursor** | **String**|  | [optional] 

### Return type

[**AttendanceRestorePage**](AttendanceRestorePage.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceSnapshot**
> AttendanceSnapshot attendanceSnapshot(business)



Complete authoritative context for the current actor and business. Excludes PIN secrets.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceReadApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.attendanceSnapshot(business);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceReadApi->attendanceSnapshot: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 

### Return type

[**AttendanceSnapshot**](AttendanceSnapshot.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

