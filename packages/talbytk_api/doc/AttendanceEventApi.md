# talbytk_api.api.AttendanceEventApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**attendanceEventsReview**](AttendanceEventApi.md#attendanceeventsreview) | **POST** /businesses/{business}/attendance/records/{record}/review | 
[**attendanceEventsSync**](AttendanceEventApi.md#attendanceeventssync) | **POST** /businesses/{business}/attendance/events | 


# **attendanceEventsReview**
> AttendanceReviewResult attendanceEventsReview(business, record, attendanceReviewRequest)



Reject and correct require reason. Only correction accepts official_at, in UTC with whole seconds.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceEventApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String record = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceReviewRequest attendanceReviewRequest = ; // AttendanceReviewRequest | 

try {
    final response = api.attendanceEventsReview(business, record, attendanceReviewRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceEventApi->attendanceEventsReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **record** | **String**|  | 
 **attendanceReviewRequest** | [**AttendanceReviewRequest**](AttendanceReviewRequest.md)|  | 

### Return type

[**AttendanceReviewResult**](AttendanceReviewResult.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **attendanceEventsSync**
> AttendanceEventReceipt attendanceEventsSync(business, attendanceEventRequest)



Key must match attendance:{operation}:{client_attendance_id}. Checkout requires accepted check-in. Offline time requires review.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getAttendanceEventApi();
final String business = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AttendanceEventRequest attendanceEventRequest = ; // AttendanceEventRequest | 

try {
    final response = api.attendanceEventsSync(business, attendanceEventRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AttendanceEventApi->attendanceEventsSync: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **business** | **String**|  | 
 **attendanceEventRequest** | [**AttendanceEventRequest**](AttendanceEventRequest.md)|  | 

### Return type

[**AttendanceEventReceipt**](AttendanceEventReceipt.md)

### Authorization

[http](../README.md#http)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

