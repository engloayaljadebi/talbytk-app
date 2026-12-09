import 'package:talbytk/features/attendance/data/datasources/remote/attendance_pin_remote_datasource.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// Shared manager workflow for provisioning, setting/updating, and revoking
/// employee Kiosk PINs without duplicating orchestration across screens.
final class AttendancePinManagementHelper {
  AttendancePinManagementHelper({
    required AttendancePinRemoteDataSource pinRemoteDataSource,
    required AttendancePinCredentialManager pinCredentialManager,
  }) : _pinRemote = pinRemoteDataSource,
       _pinCredentials = pinCredentialManager;

  final AttendancePinRemoteDataSource _pinRemote;
  final AttendancePinCredentialManager _pinCredentials;

  Future<int> provisionPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    final material = await _pinRemote.provisionPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: pin,
    );
    await _pinCredentials.saveProvisionedMaterial(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      material: material,
    );
    return material.pinVersion;
  }

  Future<int> setAndProvisionPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) async {
    await _pinRemote.setPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: pin,
    );
    await _pinCredentials.invalidate(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
    );
    return provisionPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: pin,
    );
  }

  Future<int> revokePin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) async {
    final newVersion = await _pinRemote.revokePin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
    );
    await _pinCredentials.invalidate(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
    );
    return newVersion;
  }
}
