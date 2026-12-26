import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_kiosk_controller.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_sync_status.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_pin_management_sheet.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

/// Production Kiosk screen with local secure PIN verification and sync.
class AttendanceKioskScreen extends ConsumerStatefulWidget {
  const AttendanceKioskScreen({super.key, this.initialBusinessId});

  final String? initialBusinessId;

  @override
  ConsumerState<AttendanceKioskScreen> createState() =>
      _AttendanceKioskScreenState();
}

class _AttendanceKioskScreenState extends ConsumerState<AttendanceKioskScreen> {
  @override
  void initState() {
    super.initState();
    final controller = ref.read(attendanceKioskControllerProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          controller.initialize(initialBusinessId: widget.initialBusinessId),
        );
      }
    });
  }

  String _syncBadgeText(AttendanceAutoSyncState syncState) {
    return switch (syncState.status) {
      AttendanceAutoSyncStatus.syncing => 'جاري المزامنة...',
      AttendanceAutoSyncStatus.succeeded => 'المزامنة محدّثة',
      AttendanceAutoSyncStatus.retryScheduled =>
        'بانتظار عودة الاتصال لإعادة المزامنة',
      AttendanceAutoSyncStatus.authenticationRequired =>
        'يلزم إعادة تسجيل الدخول للمزامنة',
      AttendanceAutoSyncStatus.conflictNeedsReview =>
        'يوجد تعارض أو سجل يحتاج مراجعة',
      AttendanceAutoSyncStatus.failed => 'تعذر إكمال المزامنة',
      AttendanceAutoSyncStatus.idle => 'جاهز للعمل محلياً',
    };
  }

  String _pinBadgeText(AttendancePinLocalStatus status) =>
      describeAttendancePinStatus(status);

  Future<void> _showPinManagementSheet(
    AttendanceKioskController controller,
    AttendanceKioskEmployeeOption employee,
  ) {
    return showAttendancePinManagementSheet(
      context: context,
      employeeName: employee.displayName,
      pinStatus: employee.pinStatus,
      onSet: controller.setSelectedEmployeePin,
      onRevoke: controller.revokeSelectedEmployeePin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(attendanceKioskControllerProvider);
    final syncDriver = ref.watch(attendanceAutoSyncDriverProvider);
    final state = controller.state;
    final syncState = syncDriver.state;

    final selectedBusiness = state.selectedBusiness;
    final selectedEmployee = state.selectedEmployee;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AttendanceUi.canvas(context),
        appBar: AppBar(
          backgroundColor: AttendanceUi.canvas(context),
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          title: Text(
            'جهاز الحضور والانصراف (Kiosk)',
            style: TextStyle(
              fontSize: AppFontSizes.bodyMedium,
              fontWeight: AppFontWeights.bold,
              color: AttendanceUi.textPrimary(context),
            ),
          ),
          actions: [
            if (selectedEmployee != null && state.isManagerAuthorized)
              IconButton(
                key: const ValueKey('kiosk-manage-pin'),
                tooltip: 'إدارة الرقم السري PIN',
                onPressed: state.isRefreshing
                    ? null
                    : () => unawaited(
                        _showPinManagementSheet(controller, selectedEmployee),
                      ),
                icon: const Icon(
                  Icons.vpn_key_outlined,
                  color: AttendanceUi.accentRed,
                ),
              ),
            IconButton(
              key: const ValueKey('kiosk-refresh'),
              tooltip: 'تحديث بيانات النشاط',
              onPressed: state.isRefreshing || selectedBusiness == null
                  ? null
                  : () => unawaited(controller.refreshBusinessFromServer()),
              icon: state.isRefreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AttendanceUi.accentRed,
                      ),
                    )
                  : const Icon(
                      Icons.sync_rounded,
                      color: AttendanceUi.accentRed,
                    ),
            ),
            IconButton(
              key: const ValueKey('kiosk-sync-now'),
              tooltip: 'مزامنة الآن',
              onPressed: syncState.isSyncing || selectedBusiness == null
                  ? null
                  : () => unawaited(
                      syncDriver.triggerNow(
                        onlyIfDue: false,
                        businessId: selectedBusiness.id,
                      ),
                    ),
              icon: syncState.isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AttendanceUi.accentRed,
                      ),
                    )
                  : const Icon(
                      Icons.cloud_upload_outlined,
                      color: AttendanceUi.accentRed,
                    ),
            ),
          ],
        ),
        body: SafeArea(
          child: state.isLoading && state.businesses.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AttendanceUi.accentRed,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.businesses.length > 1) ...[
                            DropdownButtonFormField<String>(
                              key: const ValueKey('kiosk-business-selector'),
                              initialValue: state.selectedBusinessId,
                              isExpanded: true,
                              decoration: AttendanceUi.fieldDecoration(
                                context,
                                labelText: 'النشاط التجاري',
                                prefixIcon: Icons.storefront_outlined,
                              ),
                              items: state.businesses
                                  .map(
                                    (b) => DropdownMenuItem<String>(
                                      value: b.id,
                                      child: Text(
                                        b.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  unawaited(controller.selectBusiness(value));
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          if (state.employees.isNotEmpty)
                            DropdownButtonFormField<String>(
                              key: const ValueKey('kiosk-employee-selector'),
                              initialValue: state.selectedMembershipId,
                              isExpanded: true,
                              decoration: AttendanceUi.fieldDecoration(
                                context,
                                labelText: 'الموظف',
                                prefixIcon: Icons.person_outline_rounded,
                              ),
                              items: state.employees
                                  .map(
                                    (emp) => DropdownMenuItem<String>(
                                      value: emp.membershipId,
                                      child: Text(
                                        emp.displayName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  controller.selectEmployee(value);
                                }
                              },
                            ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              AttendanceStatusPill(
                                icon: syncState.isSyncing
                                    ? Icons.sync_rounded
                                    : Icons.cloud_done_outlined,
                                label: _syncBadgeText(syncState),
                              ),
                              if (selectedEmployee != null)
                                AttendanceStatusPill(
                                  icon: Icons.schedule_outlined,
                                  label: selectedEmployee.syncLabel,
                                ),
                              if (selectedEmployee != null)
                                AttendanceStatusPill(
                                  icon: selectedEmployee
                                          .pinStatus
                                          .canVerifyOffline
                                      ? Icons.verified_user_outlined
                                      : Icons.lock_open_outlined,
                                  label: selectedEmployee
                                          .pinStatus
                                          .canVerifyOffline
                                      ? 'PIN محلي مفعّل'
                                      : _pinBadgeText(
                                          selectedEmployee.pinStatus,
                                        ),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              attendanceLastSyncText(syncState.lastSuccessAt),
                              style: TextStyle(
                                fontSize: AppFontSizes.captionCompact,
                                color: AttendanceUi.textSecondary(context),
                              ),
                            ),
                          ),
                          if (syncState.settingsError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: AttendanceStatusPill(
                                icon: Icons.error_outline_rounded,
                                label: syncState.settingsError!,
                                isAlert: true,
                              ),
                            ),
                          if (state.isCacheExpired)
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: AttendanceStatusPill(
                                icon: Icons.wifi_off_rounded,
                                label: 'بيانات محلية قديمة — حدّث عند الاتصال',
                                isAlert: true,
                              ),
                            ),
                          if (state.bannerMessage != null &&
                              state.isBannerError)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: AttendanceStatusPill(
                                icon: Icons.info_outline_rounded,
                                label: state.bannerMessage!,
                                isAlert: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child:
                          !state.isManagerAuthorized ||
                              selectedBusiness == null ||
                              selectedEmployee == null
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: AttendanceElevatedCard(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const AttendanceIconBadge(
                                        icon: Icons
                                            .admin_panel_settings_outlined,
                                        size: 56,
                                        iconSize: 26,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        state.employees.isEmpty
                                            ? 'لا توجد بيانات موظفين محلية بعد.'
                                            : 'يتطلب الكشك جلسة مالك أو مدير.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: AttendanceUi.textPrimary(
                                            context,
                                          ),
                                          fontWeight: AppFontWeights.semiBold,
                                        ),
                                      ),
                                      if (selectedBusiness != null) ...[
                                        const SizedBox(height: 14),
                                        AttendancePrimaryButton(
                                          onPressed: state.isRefreshing
                                              ? null
                                              : () => unawaited(
                                                  controller
                                                      .refreshBusinessFromServer(),
                                                ),
                                          icon: Icons.refresh_rounded,
                                          label: 'تحديث البيانات',
                                          compact: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : AttendanceKioskPage(
                              key: ValueKey(
                                '${selectedBusiness.id}:${selectedEmployee.membershipId}',
                              ),
                              showAppBar: false,
                              businessName: selectedBusiness.name,
                              employeeName: selectedEmployee.displayName,
                              initialStatus: selectedEmployee.kioskStatus,
                              isFlexibleMode: selectedEmployee.isFlexibleMode,
                              hasFullDayLeave: selectedEmployee.hasFullDayLeave,
                              timezone: state.timezone ?? selectedBusiness.timezone,
                              flexibleExpectedCheckOutAt:
                                  selectedEmployee.flexibleExpectedCheckOutAt,
                              flexibleReminderSkipped:
                                  selectedEmployee.flexibleReminderSkipped,
                              checkIn: controller.checkInWithPin,
                              checkInFlexible: (pin, expectedCheckOutAt) =>
                                  controller.checkInFlexibleWithPin(
                                    pin: pin,
                                    expectedCheckOutAt: expectedCheckOutAt,
                                  ),
                              onExtendFlexible:
                                  controller.extendFlexiblePeriod,
                              onSkipFlexible: controller.skipFlexibleReminder,
                              checkOut: controller.checkOutWithPin,
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
