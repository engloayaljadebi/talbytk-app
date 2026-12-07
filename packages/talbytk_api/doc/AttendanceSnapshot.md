# talbytk_api.model.AttendanceSnapshot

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
**actorMembershipId** | **String** |  | 
**expiresAt** | **String** |  | 
**location** | [**AttendanceSnapshotLocation**](AttendanceSnapshotLocation.md) |  | 
**memberships** | [**BuiltList&lt;AttendanceSnapshotMembership&gt;**](AttendanceSnapshotMembership.md) |  | 
**schedules** | [**BuiltList&lt;AttendanceSnapshotSchedule&gt;**](AttendanceSnapshotSchedule.md) |  | 
**leaves** | [**BuiltList&lt;AttendanceSnapshotLeave&gt;**](AttendanceSnapshotLeave.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


