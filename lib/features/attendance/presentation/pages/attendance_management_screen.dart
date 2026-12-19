import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_calendar_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_history_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_review_tab.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_sync_status.dart';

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
            'تم ضبط المزامنة كل ${attendanceSyncIntervalText(interval)}.',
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        initialIndex: AttendanceManagementScreen.resolveInitialTabIndex(
          widget.initialTab,
        ),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('إدارة الحضور والسجلات'),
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
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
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
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
              ),
              if (state.isManagerAuthorized)
                PopupMenuButton<Duration>(
                  key: const ValueKey('attendance-sync-interval'),
                  tooltip:
                      'فاصل المزامنة: كل ${attendanceSyncIntervalText(syncDriver.syncInterval)}',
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
                                'كل ${attendanceSyncIntervalText(interval)}',
                              ),
                            ),
                            if (syncDriver.syncInterval == interval)
                              const Icon(Icons.check, size: 18),
                          ],
                        ),
                      ),
                  ],
                  icon: const Icon(Icons.schedule_outlined),
                ),
            ],
            bottom: state.isManagerAuthorized
                ? const TabBar(
                    tabs: [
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
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.xs,
                        ),
                        child: Text(
                          attendanceLastSyncText(syncState.lastSuccessAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.xs,
                        ),
                        child: Text(
                          attendanceSyncStatusText(syncState),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                syncState.status ==
                                        AttendanceAutoSyncStatus.failed ||
                                    syncState.status ==
                                        AttendanceAutoSyncStatus
                                            .authenticationRequired
                                ? colors.error
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (syncState.settingsError != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSpacing.xs,
                          ),
                          child: Text(
                            syncState.settingsError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ),
                      if (state.businesses.length > 1 ||
                          state.isCacheExpired ||
                          state.hasDeferredImport ||
                          state.bannerMessage != null)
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
                                  key: const ValueKey(
                                    'management-business-selector',
                                  ),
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
                                      unawaited(
                                        controller.selectBusiness(value),
                                      );
                                    }
                                  },
                                ),
                              if (state.isCacheExpired)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.xs,
                                  ),
                                  child: Text(
                                    'تحذير: بيانات النشاط المحلية منتهية الصلاحية — حدّث عند توفر الإنترنت.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.error,
                                    ),
                                  ),
                                ),
                              if (state.hasDeferredImport &&
                                  state.deferredSummary != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.xs,
                                  ),
                                  child: Text(
                                    state.deferredSummary!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.error,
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
                            ],
                          ),
                        ),
                      if (state.isManagerAuthorized) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: OutlinedButton.icon(
                            key: const ValueKey('attendance-full-restore'),
                            onPressed:
                                state.isRestoring ||
                                    state.isRefreshing ||
                                    state.selectedBusinessId == null
                                ? null
                                : () =>
                                      unawaited(controller.restoreAllHistory()),
                            icon: state.isRestoring
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.cloud_download_outlined),
                            label: Text(
                              state.restoreCanResume
                                  ? 'استئناف استعادة سجل الحضور'
                                  : 'استعادة كل سجل الحضور',
                            ),
                          ),
                        ),
                        if (state.isRestoring ||
                            state.restoreCanResume ||
                            state.restorePagesImported > 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              0,
                              AppSpacing.md,
                              AppSpacing.xs,
                            ),
                            child: Text(
                              'الاستعادة: ${state.restorePagesImported} صفحة، '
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
                      Expanded(
                        child: !state.isManagerAuthorized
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
                                      const Text(
                                        'هذه الشاشة متاحة لمالك النشاط أو المدير المخوّل فقط.',
                                        textAlign: TextAlign.center,
                                      ),
                                      if (state.selectedBusinessId != null) ...[
                                        const SizedBox(height: AppSpacing.md),
                                        FilledButton.icon(
                                          onPressed: state.isRefreshing
                                              ? null
                                              : () => unawaited(
                                                  controller.refreshAll(),
                                                ),
                                          icon: const Icon(Icons.refresh),
                                          label: const Text(
                                            'إعادة التحقق من الصلاحية',
                                          ),
                                        ),
                                      ],
                                    ],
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
