import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_kiosk_controller.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_sync_status.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_pin_management_sheet.dart';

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final selectedBusiness = state.selectedBusiness;
    final selectedEmployee = state.selectedEmployee;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('جهاز الحضور والانصراف (Kiosk)'),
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
                icon: const Icon(Icons.vpn_key_outlined),
              ),
            IconButton(
              key: const ValueKey('kiosk-refresh'),
              tooltip: 'تحديث بيانات النشاط',
              onPressed: state.isRefreshing || selectedBusiness == null
                  ? null
                  : () => unawaited(controller.refreshBusinessFromServer()),
              icon: state.isRefreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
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
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: state.isLoading && state.businesses.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.businesses.length > 1)
                            DropdownButtonFormField<String>(
                              key: const ValueKey('kiosk-business-selector'),
                              initialValue: state.selectedBusinessId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'النشاط التجاري',
                                border: OutlineInputBorder(),
                                isDense: true,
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
                          if (state.businesses.length > 1)
                            const SizedBox(height: AppSpacing.sm),
                          if (state.employees.isNotEmpty)
                            DropdownButtonFormField<String>(
                              key: const ValueKey('kiosk-employee-selector'),
                              initialValue: state.selectedMembershipId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'الموظف',
                                border: OutlineInputBorder(),
                                isDense: true,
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
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              Chip(
                                avatar: Icon(
                                  syncState.isSyncing
                                      ? Icons.sync
                                      : Icons.cloud_done_outlined,
                                  size: 16,
                                ),
                                label: Text(_syncBadgeText(syncState)),
                              ),
                              if (selectedEmployee != null)
                                Chip(
                                  avatar: const Icon(
                                    Icons.schedule_outlined,
                                    size: 16,
                                  ),
                                  label: Text(selectedEmployee.syncLabel),
                                ),
                              if (selectedEmployee != null &&
                                  selectedEmployee.reviewLabel != '—')
                                Chip(
                                  avatar: const Icon(
                                    Icons.verified_user_outlined,
                                    size: 16,
                                  ),
                                  label: Text(selectedEmployee.reviewLabel),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              attendanceLastSyncText(syncState.lastSuccessAt),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (syncState.settingsError != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                syncState.settingsError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          if (state.isCacheExpired)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                'تحذير: انتهت صلاحية بيانات الكشك المحلية. حدّث عند توفر الإنترنت.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          if (selectedEmployee != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                _pinBadgeText(selectedEmployee.pinStatus),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      selectedEmployee
                                          .pinStatus
                                          .canVerifyOffline
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if (state.bannerMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                state.bannerMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: state.isBannerError
                                      ? colors.error
                                      : colors.primary,
                                ),
                              ),
                            ),
                          if (state.isRestoring ||
                              state.restoreCanResume ||
                              state.restorePagesImported > 0)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                'استعادة السجل: ${state.restorePagesImported} صفحة، '
                                '${state.restoreEventsImported} حدث.'
                                '${state.restoreDeferredForOutbox ? ' مؤجلة حتى مزامنة العمليات المعلقة.' : ''}'
                                '${state.restoreIssueCount > 0 ? ' سجلات/أحداث تحتاج مراجعة: ${state.restoreIssueCount}.' : ''}'
                                '${state.restoreErrorCount > 0 ? ' الأخطاء: ${state.restoreErrorCount}.' : ''}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      state.restoreErrorCount > 0 ||
                                          state.restoreIssueCount > 0 ||
                                          state.restoreDeferredForOutbox
                                      ? colors.error
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child:
                          !state.isManagerAuthorized ||
                              selectedBusiness == null ||
                              selectedEmployee == null
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.admin_panel_settings_outlined,
                                      size: 48,
                                      color: colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      state.employees.isEmpty
                                          ? 'لا توجد بيانات موظفين محلية لهذا النشاط بعد.'
                                          : 'يتطلب الكشك جلسة مالك أو مدير مخوّل لهذا النشاط.',
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    if (selectedBusiness != null)
                                      FilledButton.icon(
                                        onPressed: state.isRefreshing
                                            ? null
                                            : () => unawaited(
                                                controller
                                                    .refreshBusinessFromServer(),
                                              ),
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('تحديث بيانات الكشك'),
                                      ),
                                  ],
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
                              checkIn: controller.checkInWithPin,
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
