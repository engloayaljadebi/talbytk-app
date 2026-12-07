# talbytk_api.model.AttendanceHistory

## Load the model package
```dart
import 'package:talbytk_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**schemaVersion** | **int** |  | 
**complete** | **bool** | Must be true; false is not accepted by the attendance protocol. | 
**businessId** | **String** |  | 
**ownerUserId** | **String** |  | 
**generatedAt** | **String** |  | 
**recordCount** | **int** |  | 
**records** | [**BuiltList&lt;AttendanceHistoryRecord&gt;**](AttendanceHistoryRecord.md) |  | 
**fromWorkDate** | **String** |  | 
**toWorkDate** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


