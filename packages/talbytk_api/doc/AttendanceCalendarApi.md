# talbytk_api.api.AttendanceCalendarApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**attendanceCalendarLeaveCancel**](AttendanceCalendarApi.md#attendancecalendarleavecancel) | **POST** /businesses/{business}/attendance/memberships/{membership}/leaves/{leave}/cancel | 
[**attendanceCalendarLeaveCreate**](AttendanceCalendarApi.md#attendancecalendarleavecreate) | **POST** /businesses/{business}/attendance/memberships/{membership}/leaves | 
[**attendanceCalendarScheduleCreate**](AttendanceCalendarApi.md#attendancecalendarschedulecreate) | **POST** /businesses/{business}/attendance/memberships/{membership}/schedules | 
[**attendanceCalendarScheduleRevise**](AttendanceCalendarApi.md#attendancecalendarschedulerevise) | **POST** /businesses/{business}/attendance/memberships/{membership}/schedules/{schedule}/revise | 


# **attendanceCalendarLeaveCancel**
> AttendanceVersionedId attendanceCalendarLeaveCancel(business, membership, leave, attendanceLeaveCancelRequest)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceCalendarApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String leave = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceLeaveCancelRequest attendanceLeaveCancelRequest = ; // AttendanceLeaveCancelRequest | 

try {
    final response = api.attendanceCalendarLeaveCancel(business, membership, leave, attendanceLeaveCancelRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceCalendarApi->attendanceCalendarLeaveCancel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **leave** | **String**|  | 
 **attendanceLeaveCancelRequest** | [**AttendanceLeaveCancelRequest**](AttendanceLeaveCancelRequest.md)|  | 

### Return type

[**AttendanceVersionedId**](AttendanceVersionedId.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceCalendarLeaveCreate**
> AttendanceVersionedId attendanceCalendarLeaveCreate(business, membership, attendanceLeaveCreateRequest)



### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceCalendarApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceLeaveCreateRequest attendanceLeaveCreateRequest = ; // AttendanceLeaveCreateRequest | 

try {
    final response = api.attendanceCalendarLeaveCreate(business, membership, attendanceLeaveCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceCalendarApi->attendanceCalendarLeaveCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **attendanceLeaveCreateRequest** | [**AttendanceLeaveCreateRequest**](AttendanceLeaveCreateRequest.md)|  | 

### Return type

[**AttendanceVersionedId**](AttendanceVersionedId.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceCalendarScheduleCreate**
> AttendanceVersionedId attendanceCalendarScheduleCreate(business, membership, attendanceScheduleCreateRequest)



Rest day requires null times and offset zero. Working shift requires both times.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceCalendarApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceScheduleCreateRequest attendanceScheduleCreateRequest = ; // AttendanceScheduleCreateRequest | 

try {
    final response = api.attendanceCalendarScheduleCreate(business, membership, attendanceScheduleCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceCalendarApi->attendanceCalendarScheduleCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **attendanceScheduleCreateRequest** | [**AttendanceScheduleCreateRequest**](AttendanceScheduleCreateRequest.md)|  | 

### Return type

[**AttendanceVersionedId**](AttendanceVersionedId.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceCalendarScheduleRevise**
> AttendanceScheduleRevision attendanceCalendarScheduleRevise(business, membership, schedule, attendanceScheduleReviseRequest)



Creates a new dated schedule and closes the previous version.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceCalendarApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membership = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String schedule = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceScheduleReviseRequest attendanceScheduleReviseRequest = ; // AttendanceScheduleReviseRequest | 

try {
    final response = api.attendanceCalendarScheduleRevise(business, membership, schedule, attendanceScheduleReviseRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceCalendarApi->attendanceCalendarScheduleRevise: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **membership** | **String**|  | 
 **schedule** | **String**|  | 
 **attendanceScheduleReviseRequest** | [**AttendanceScheduleReviseRequest**](AttendanceScheduleReviseRequest.md)|  | 

### Return type

[**AttendanceScheduleRevision**](AttendanceScheduleRevision.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

