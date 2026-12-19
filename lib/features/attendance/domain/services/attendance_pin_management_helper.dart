import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

/// Shared local workflow for setting, rotating, and revoking employee PINs.
final class AttendancePinManagementHelper {
  AttendancePinManagementHelper({
    required AttendancePinCredentialManager pinCredentialManager,
  }) : _pinCredentials = pinCredentialManager;

  final AttendancePinCredentialManager _pinCredentials;

  Future<int> setPin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String pin,
  }) => _pinCredentials.setPin(
    lease: lease,
    businessId: businessId,
    membershipId: membershipId,
    pin: pin,
  );

  Future<void> revokePin({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) => _pinCredentials.invalidate(
    lease: lease,
    businessId: businessId,
    membershipId: membershipId,
  );
}
