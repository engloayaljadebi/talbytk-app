# talbytk_api.api.GeocodingApi

## Load the API package
```dart
import 'package:talbytk_api/api.dart';
```

All URIs are relative to *http://127.0.0.1:8000/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**geocodingReverse**](GeocodingApi.md#geocodingreverse) | **GET** /geocoding/reverse | استخراج العنوان من الإحداثيات (Reverse Geocoding)


# **geocodingReverse**
> GeocodingReverse200Response geocodingReverse(lat, lng)

استخراج العنوان من الإحداثيات (Reverse Geocoding)

مسار عام بحد طلبات لكل IP، يستخدم Nominatim من الخادم مع حد طلب واحد في الثانية للتطبيق كله وتخزين مؤقت للنتائج.

### Example
```dart
import 'package:talbytk_api/api.dart';

final api = TalbytkApi().getGeocodingApi();
final num lat = 8.14; // num | 
final num lng = 8.14; // num | 

try {
    final response = api.geocodingReverse(lat, lng);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GeocodingApi->geocodingReverse: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lat** | **num**|  | 
 **lng** | **num**|  | 

### Return type

[**GeocodingReverse200Response**](GeocodingReverse200Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

