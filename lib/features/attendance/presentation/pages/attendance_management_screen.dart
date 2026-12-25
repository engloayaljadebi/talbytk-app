import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_calendar_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_history_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_review_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_sync_status.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

/// Central manager attendance workspace with 3 tabs: History, Review, and
/// Schedules & Leaves (+ PIN management).
class AttendanceManagementScreen extends ConsumerStatefulWidget {
  const AttendanceManagementScreen({
    super.key,
    this.initialBusinessId,
    this.initialTab = 'history',
  });

  final String? initialBusinessId;
  final String initialTab;

  static int resolveInitialTabIndex(String? tab) {
    return switch (tab?.trim().toLowerCase()) {
      'review' => 1,
      'calendar' => 2,
      _ => 0,
    };
  }

  @override
  ConsumerState<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState
    extends ConsumerState<AttendanceManagementScreen> {
  Future<void> _setSyncInterval(
    AttendanceAutoSyncDriver syncDriver,
    Duration interval,
  ) async {
    try {
      await syncDriver.setSyncInterval(interval);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم ضبط المزامنة ${attendanceSyncIntervalLabel(interval)}.',
          ),
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حفظ إعداد فاصل المزامنة.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final controller = ref.read(attendanceManagementControllerProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          controller.initialize(initialBusinessId: widget.initialBusinessId),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(attendanceManagementControllerProvider);
    final syncDriver = ref.watch(attendanceAutoSyncDriverProvider);
    final syncState = syncDriver.state;
    final state = controller.state;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        initialIndex: AttendanceManagementScreen.resolveInitialTabIndex(
          widget.initialTab,
        ),
        child: Scaffold(
          backgroundColor: AttendanceUi.canvas(context),
          appBar: AppBar(
            backgroundColor: AttendanceUi.canvas(context),
            surfaceTintColor: Colors.transparent,
            titleSpacing: 0,
            title: Text(
              'إدارة الحضور والسجلات',
              style: TextStyle(
                fontSize: AppFontSizes.bodyLarge,
                fontWeight: AppFontWeights.bold,
                color: AttendanceUi.textPrimary(context),
              ),
            ),
            actions: [
              IconButton(
                key: const ValueKey('attendance-management-refresh'),
                tooltip: 'تحديث بيانات الحضور',
                onPressed:
                    state.isRefreshing || state.selectedBusinessId == null
                    ? null
                    : () => unawaited(controller.refreshAll()),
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
                key: const ValueKey('attendance-management-sync-now'),
                tooltip: 'مزامنة الآن',
                onPressed:
                    syncState.isSyncing || state.selectedBusinessId == null
                    ? null
                    : () => unawaited(
                        syncDriver.triggerNow(
                          onlyIfDue: false,
                          businessId: state.selectedBusinessId,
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
              if (state.isManagerAuthorized)
                PopupMenuButton<Duration>(
                  key: const ValueKey('attendance-sync-interval'),
                  tooltip:
                      'موعد المزامنة: ${attendanceSyncIntervalLabel(syncDriver.syncInterval)}',
                  onSelected: (interval) =>
                      unawaited(_setSyncInterval(syncDriver, interval)),
                  itemBuilder: (context) => [
                    for (final interval
                        in AttendanceSyncPreferences.supportedIntervals)
                      PopupMenuItem<Duration>(
                        value: interval,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                attendanceSyncIntervalLabel(interval),
                              ),
                            ),
                            if (syncDriver.syncInterval == interval)
                              const Icon(
                                Icons.check,
                                size: 18,
                                color: AttendanceUi.accentRed,
                              ),
                          ],
                        ),
                      ),
                  ],
                  icon: const Icon(
                    Icons.schedule_outlined,
                    color: AttendanceUi.accentRed,
                  ),
                ),
            ],
            bottom: state.isManagerAuthorized
                ? TabBar(
                    labelColor: AttendanceUi.accentRed,
                    unselectedLabelColor: AttendanceUi.textSecondary(context),
                    indicatorColor: AttendanceUi.accentRed,
                    indicatorWeight: 2.5,
                    dividerColor: AttendanceUi.divider(context),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    labelStyle: const TextStyle(
                      fontSize: AppFontSizes.small,
                      fontWeight: AppFontWeights.bold,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: AppFontSizes.small,
                      fontWeight: AppFontWeights.medium,
                    ),
                    tabs: const [
                      Tab(icon: Icon(Icons.history_rounded), text: 'السجل'),
                      Tab(
                        icon: Icon(Icons.fact_check_outlined),
                        text: 'المراجعة',
                      ),
                      Tab(
                        icon: Icon(Icons.calendar_month_outlined),
                        text: 'الجداول والإجازات',
                      ),
                    ],
                  )
                : null,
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
                          AppSpacing.sm,
                          AppSpacing.md,
                          0,
                        ),
                        child: AttendanceElevatedCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          radius: 16,
                          child: Row(
                            children: [
                              AttendanceIconBadge(
                                icon: syncState.isSyncing
                                    ? Icons.sync_rounded
                                    : Icons.cloud_done_outlined,
                                size: 36,
                                iconSize: 18,
                                radius: 11,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  attendanceLastSyncText(
                                    syncState.lastSuccessAt,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.captionCompact,
                                    fontWeight: AppFontWeights.semiBold,
                                    color: AttendanceUi.textSecondary(context),
                                  ),
                                ),
                              ),
                              if (state.isManagerAuthorized) ...[
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: state.restoreCanResume
                                      ? 'استئناف استعادة سجل الحضور'
                                      : 'استعادة كل سجل الحضور',
                                  child: InkWell(
                                    key: const ValueKey(
                                      'attendance-full-restore',
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                    onTap:
                                        state.isRestoring ||
                                            state.isRefreshing ||
                                            state.selectedBusinessId == null
                                        ? null
                                        : () => unawaited(
                                            controller.restoreAllHistory(),
                                          ),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AttendanceUi.fieldFill(context),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: state.isRestoring
                                          ? const Padding(
                                              padding: EdgeInsets.all(9),
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AttendanceUi.accentRed,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.cloud_download_outlined,
                                              size: 18,
                                              color: AttendanceUi.accentRed,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (state.businesses.length > 1)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            0,
                          ),
                          child: DropdownButtonFormField<String>(
                            key: const ValueKey(
                              'management-business-selector',
                            ),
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
                        ),
                      if (syncState.settingsError != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            6,
                            AppSpacing.md,
                            0,
                          ),
                          child: AttendanceStatusPill(
                            icon: Icons.error_outline_rounded,
                            label: syncState.settingsError!,
                            isAlert: true,
                          ),
                        ),
                      if (state.isCacheExpired)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            6,
                            AppSpacing.md,
                            0,
                          ),
                          child: AttendanceStatusPill(
                            icon: Icons.wifi_off_rounded,
                            label: 'بيانات النشاط المحلية قديمة — حدّث عند الاتصال',
                            isAlert: true,
                          ),
                        ),
                      if (state.bannerMessage != null && state.isBannerError)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            6,
                            AppSpacing.md,
                            0,
                          ),
                          child: AttendanceStatusPill(
                            icon: Icons.info_outline_rounded,
                            label: state.bannerMessage!,
                            isAlert: true,
                          ),
                        ),
                      if (state.isRestoring)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            6,
                            AppSpacing.md,
                            0,
                          ),
                          child: LinearProgressIndicator(
                            color: AttendanceUi.accentRed,
                            minHeight: 3,
                          ),
                        ),
                      Expanded(
                        child: !state.isManagerAuthorized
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
                                          'هذه الشاشة متاحة للمالك أو المدير فقط.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: AttendanceUi.textPrimary(
                                              context,
                                            ),
                                            fontWeight: AppFontWeights.semiBold,
                                          ),
                                        ),
                                        if (state.selectedBusinessId !=
                                            null) ...[
                                          const SizedBox(height: 14),
                                          AttendancePrimaryButton(
                                            onPressed: state.isRefreshing
                                                ? null
                                                : () => unawaited(
                                                    controller.refreshAll(),
                                                  ),
                                            icon: Icons.refresh_rounded,
                                            label: 'إعادة التحقق',
                                            compact: true,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : TabBarView(
                                children: [
                                  AttendanceHistoryTab(controller: controller),
                                  AttendanceReviewTab(controller: controller),
                                  AttendanceCalendarTab(controller: controller),
                                ],
                              ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
