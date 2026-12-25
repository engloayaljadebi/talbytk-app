import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_management_controller.dart';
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
    extends ConsumerState<AttendanceManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: AttendanceManagementScreen.resolveInitialTabIndex(
        widget.initialTab,
      ),
    );
    _tabController.addListener(_onTabChanged);
    final controller = ref.read(attendanceManagementControllerProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          controller.initialize(initialBusinessId: widget.initialBusinessId),
        );
      }
    });
  }

  void _onTabChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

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

  ({IconData icon, Color color, String tooltip}) _cloudVisual(
    BuildContext context,
    AttendanceAutoSyncState syncState,
    AttendanceManagementState state,
  ) {
    final colors = Theme.of(context).colorScheme;
    if (syncState.isSyncing || state.isRestoring || state.isRefreshing) {
      return (
        icon: Icons.cloud_sync_outlined,
        color: colors.primary,
        tooltip: 'جارٍ المزامنة أو التحديث — عرض التفاصيل',
      );
    }
    if (syncState.status == AttendanceAutoSyncStatus.failed ||
        syncState.status == AttendanceAutoSyncStatus.authenticationRequired ||
        syncState.settingsError != null ||
        state.restoreErrorCount > 0) {
      return (
        icon: Icons.cloud_off_outlined,
        color: colors.error,
        tooltip: 'يوجد خطأ في المزامنة أو الاستعادة — عرض التفاصيل',
      );
    }
    if (syncState.status == AttendanceAutoSyncStatus.retryScheduled ||
        syncState.status == AttendanceAutoSyncStatus.conflictNeedsReview ||
        state.restoreIssueCount > 0 ||
        state.restoreDeferredForOutbox) {
      return (
        icon: Icons.sync_problem_outlined,
        color: AppColors.warningStrong,
        tooltip: 'المزامنة مؤجلة أو تحتاج مراجعة — عرض التفاصيل',
      );
    }
    return (
      icon: Icons.cloud_done_outlined,
      color: AppColors.successStrong,
      tooltip: 'حالة المزامنة والاستعادة',
    );
  }

  Future<void> _openSyncSheet() async {
    final businessId = ref
        .read(attendanceManagementControllerProvider)
        .state
        .selectedBusinessId;
    if (businessId != null) {
      unawaited(
        ref
            .read(attendanceAutoSyncDriverProvider)
            .loadAutoCheckOutSettings(businessId),
      );
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Consumer(
            builder: (context, sheetRef, _) {
              final controller = sheetRef.watch(
                attendanceManagementControllerProvider,
              );
              final syncDriver = sheetRef.watch(attendanceAutoSyncDriverProvider);
              final syncState = syncDriver.state;
              final state = controller.state;
              final colors = Theme.of(context).colorScheme;
              final visual = _cloudVisual(context, syncState, state);
              final hasRestoreInfo =
                  state.isRestoring ||
                  state.restoreCanResume ||
                  state.restoreDeferredForOutbox ||
                  state.restorePagesImported > 0 ||
                  state.restoreEventsImported > 0 ||
                  state.restoreIssueCount > 0 ||
                  state.restoreErrorCount > 0;

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: visual.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppRadius.iconBadge,
                            ),
                          ),
                          child: Icon(
                            visual.icon,
                            color: visual.color,
                            size: AppIcons.large,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'المزامنة والاستعادة',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: AppFontWeights.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                attendanceLastSyncText(syncState.lastSuccessAt),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AttendanceUi.textSecondary(
                                        context,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AttendanceUi.fieldFill(context),
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      child: Text(
                        attendanceSyncStatusText(syncState),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AttendanceUi.textPrimary(context),
                          fontWeight: AppFontWeights.semiBold,
                        ),
                      ),
                    ),
                    if (syncState.settingsError != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AttendanceStatusPill(
                        icon: Icons.error_outline_rounded,
                        label: syncState.settingsError!,
                        color: colors.error,
                        isAlert: true,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey(
                              'attendance-management-refresh',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed:
                                state.isRefreshing ||
                                    state.selectedBusinessId == null
                                ? null
                                : () => unawaited(controller.refreshAll()),
                            icon: state.isRefreshing
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.primary,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded, size: 18),
                            label: const Text('تحديث البيانات'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey(
                              'attendance-management-sync-now',
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed:
                                syncState.isSyncing ||
                                    state.selectedBusinessId == null
                                ? null
                                : () => unawaited(
                                    syncDriver.triggerNow(
                                      onlyIfDue: false,
                                      businessId: state.selectedBusinessId,
                                    ),
                                  ),
                            icon: syncState.isSyncing
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.onPrimary,
                                    ),
                                  )
                                : const Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 18,
                                  ),
                            label: const Text('مزامنة الآن'),
                          ),
                        ),
                      ],
                    ),
                    if (state.isManagerAuthorized) ...[
                      const SizedBox(height: AppSpacing.sm),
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
                                    Icon(
                                      Icons.check,
                                      size: 18,
                                      color: colors.primary,
                                    ),
                                ],
                              ),
                            ),
                        ],
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AttendanceUi.fieldFill(context),
                            borderRadius: BorderRadius.circular(
                              AppRadius.input,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule_outlined,
                                size: AppIcons.medium,
                                color: colors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'موعد المزامنة: ${attendanceSyncIntervalLabel(syncDriver.syncInterval)}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontWeight: AppFontWeights.semiBold,
                                        color: AttendanceUi.textPrimary(
                                          context,
                                        ),
                                      ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down_rounded,
                                color: AttendanceUi.textSecondary(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.selectedBusinessId != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _AutoCheckOutSettingsCard(
                          syncDriver: syncDriver,
                          businessId: state.selectedBusinessId!,
                          members: state.members,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      AttendanceSoftButton(
                        key: const ValueKey('attendance-full-restore'),
                        height: 44,
                        onPressed:
                            state.isRestoring ||
                                state.isRefreshing ||
                                state.selectedBusinessId == null
                            ? null
                            : () => unawaited(controller.restoreAllHistory()),
                        icon: Icons.cloud_download_outlined,
                        label: state.restoreCanResume
                            ? 'استئناف استعادة سجل الحضور'
                            : 'استعادة كل سجل الحضور',
                      ),
                      if (state.isRestoring) ...[
                        const SizedBox(height: AppSpacing.xs),
                        LinearProgressIndicator(
                          color: colors.primary,
                          minHeight: 3,
                        ),
                      ],
                      if (hasRestoreInfo) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'الاستعادة: ${state.restorePagesImported} صفحة، '
                          '${state.restoreEventsImported} حدث.'
                          '${state.restoreDeferredForOutbox ? ' مؤجلة حتى مزامنة العمليات المعلقة.' : ''}'
                          '${state.restoreIssueCount > 0 ? ' تحتاج مراجعة: ${state.restoreIssueCount}.' : ''}'
                          '${state.restoreErrorCount > 0 ? ' الأخطاء: ${state.restoreErrorCount}.' : ''}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color:
                                    state.restoreErrorCount > 0 ||
                                        state.restoreIssueCount > 0 ||
                                        state.restoreDeferredForOutbox
                                    ? colors.error
                                    : AttendanceUi.textSecondary(context),
                              ),
                        ),
                      ],
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(attendanceManagementControllerProvider);
    final syncDriver = ref.watch(attendanceAutoSyncDriverProvider);
    final syncState = syncDriver.state;
    final state = controller.state;
    final colors = Theme.of(context).colorScheme;
    final visual = _cloudVisual(context, syncState, state);
    final reviewCount = state.reviewQueueRecords.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AttendanceUi.canvas(context),
        appBar: AppBar(
          backgroundColor: AttendanceUi.canvas(context),
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          title: Text(
            'إدارة الحضور والسجلات',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.bodyLarge,
              fontWeight: AppFontWeights.bold,
              color: AttendanceUi.textPrimary(context),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: Tooltip(
                message: visual.tooltip,
                child: Material(
                  color: visual.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                  child: InkWell(
                    key: const ValueKey('attendance-sync-sheet-button'),
                    borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                    onTap: () => unawaited(_openSyncSheet()),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: syncState.isSyncing || state.isRestoring
                          ? Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: visual.color,
                                ),
                              ),
                            )
                          : Icon(
                              visual.icon,
                              color: visual.color,
                              size: AppIcons.large,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: state.isLoading && state.businesses.isEmpty
              ? Center(child: CircularProgressIndicator(color: colors.primary))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.isManagerAuthorized)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.xs,
                        ),
                        child: _AttendanceSegmentedTabs(
                          currentIndex: _tabController.index,
                          reviewCount: reviewCount,
                          onSelect: (index) => _tabController.animateTo(index),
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
                          key: const ValueKey('management-business-selector'),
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
                    if (state.isCacheExpired)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          0,
                        ),
                        child: AttendanceStatusPill(
                          icon: Icons.wifi_off_rounded,
                          label: 'بيانات النشاط المحلية قديمة — حدّث عند الاتصال',
                          isAlert: true,
                        ),
                      ),
                    if (state.hasDeferredImport &&
                        state.deferredSummary != null &&
                        state.deferredSummary!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          0,
                        ),
                        child: AttendanceStatusPill(
                          icon: Icons.cloud_queue_outlined,
                          label: state.deferredSummary!,
                          color: AppColors.warningStrong,
                          isAlert: true,
                        ),
                      ),
                    if (state.bannerMessage != null &&
                        state.bannerMessage!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          0,
                        ),
                        child: AttendanceStatusPill(
                          icon: Icons.info_outline_rounded,
                          label: state.bannerMessage!,
                          color: state.isBannerError
                              ? colors.error
                              : colors.primary,
                          isAlert: state.isBannerError,
                        ),
                      ),
                    if (state.isRestoring)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          0,
                        ),
                        child: LinearProgressIndicator(
                          color: colors.primary,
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
                                      const SizedBox(height: AppSpacing.sm),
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
                                      if (state.selectedBusinessId != null) ...[
                                        const SizedBox(height: AppSpacing.md),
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
                              controller: _tabController,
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
    );
  }
}

class _AttendanceSegmentedTabs extends StatelessWidget {
  const _AttendanceSegmentedTabs({
    required this.currentIndex,
    required this.reviewCount,
    required this.onSelect,
  });

  final int currentIndex;
  final int reviewCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.micro),
      decoration: BoxDecoration(
        color: AttendanceUi.fieldFill(context),
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Row(
        children: [
          _SegmentTab(
            label: 'السجل',
            selected: currentIndex == 0,
            isDark: isDark,
            colors: colors,
            onTap: () => onSelect(0),
          ),
          _SegmentTab(
            label: 'المراجعة',
            badgeCount: reviewCount,
            selected: currentIndex == 1,
            isDark: isDark,
            colors: colors,
            onTap: () => onSelect(1),
          ),
          _SegmentTab(
            label: 'الجداول والإجازات',
            selected: currentIndex == 2,
            isDark: isDark,
            colors: colors,
            onTap: () => onSelect(2),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.colors,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final ColorScheme colors;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? AttendanceUi.textPrimary(context)
        : AttendanceUi.textSecondary(context);

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? colors.surfaceContainerHigh : AppColors.surfaceElevated)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: selected ? AttendanceUi.badgeShadow(context) : const [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: selected
                        ? AppFontWeights.bold
                        : AppFontWeights.semiBold,
                    color: textColor,
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: AppSpacing.micro),
                Badge(
                  label: Text('$badgeCount'),
                  backgroundColor: colors.primary,
                  textColor: colors.onPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoCheckOutSettingsCard extends StatelessWidget {
  const _AutoCheckOutSettingsCard({
    required this.syncDriver,
    required this.businessId,
    required this.members,
  });

  final AttendanceAutoSyncDriver syncDriver;
  final String businessId;
  final List<AttendanceMemberSummary> members;

  Future<void> _openExclusionsPicker(
    BuildContext context,
    AttendanceAutoCheckOutSettings settings,
  ) async {
    final draft = Set<String>.from(settings.excludedMembershipIds);
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.72,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'استثناء موظفين من الانصراف التلقائي',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: AppFontWeights.bold),
                            ),
                          ),
                          if (draft.isNotEmpty)
                            TextButton(
                              onPressed: () =>
                                  setModalState(() => draft.clear()),
                              child: const Text('إلغاء الكل'),
                            ),
                        ],
                      ),
                      Text(
                        'ينطبق الانصراف التلقائي على الجميع افتراضياً. حدد الموظفين الذين تريد استثناءهم.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AttendanceUi.textSecondary(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (members.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: Center(
                            child: Text(
                              'لا يوجد موظفون محمّلون حالياً.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AttendanceUi.textSecondary(context),
                                  ),
                            ),
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: members.length,
                            itemBuilder: (context, index) {
                              final member = members[index];
                              final excluded = draft.contains(
                                member.membershipId,
                              );
                              return CheckboxListTile(
                                key: ValueKey(
                                  'attendance-auto-checkout-exclude-${member.membershipId}',
                                ),
                                contentPadding: EdgeInsets.zero,
                                value: excluded,
                                title: Text(member.displayName),
                                onChanged: (checked) {
                                  setModalState(() {
                                    if (checked == true) {
                                      draft.add(member.membershipId);
                                    } else {
                                      draft.remove(member.membershipId);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        key: const ValueKey(
                          'attendance-auto-checkout-exclude-save',
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(draft),
                        child: const Text('حفظ'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (result != null) {
      await syncDriver.setAutoCheckOutExcludedMembershipIds(
        businessId: businessId,
        excludedMembershipIds: result,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = syncDriver.autoCheckOutSettingsFor(businessId);
    final colors = Theme.of(context).colorScheme;
    final excludedCount = settings.excludedMembershipIds.length;
    final scopeLabel = excludedCount == 0
        ? 'ينطبق على: الكل'
        : 'ينطبق على الجميع (مستثنى: $excludedCount)';

    return Material(
      color: AttendanceUi.fieldFill(context),
      borderRadius: BorderRadius.circular(AppRadius.input),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              key: const ValueKey('attendance-auto-checkout-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                'انصراف تلقائي',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: AppFontWeights.semiBold,
                  color: AttendanceUi.textPrimary(context),
                ),
              ),
              subtitle: Text(
                'يُسجَّل الانصراف بوقت نهاية الدوام بعد انتهاء المهلة المختارة. فعّله على جهاز الكيوسك فقط',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AttendanceUi.textSecondary(context),
                ),
              ),
              value: settings.enabled,
              activeThumbColor: colors.primary,
              onChanged: (enabled) {
                unawaited(
                  syncDriver.setAutoCheckOutEnabled(
                    businessId: businessId,
                    enabled: enabled,
                  ),
                );
              },
            ),
            if (settings.enabled) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'مهلة الانتظار بعد نهاية الدوام',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AttendanceUi.textSecondary(context),
                  fontWeight: AppFontWeights.semiBold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final option
                      in AttendanceSyncPreferences
                          .supportedAutoCheckOutGracePeriods)
                    ChoiceChip(
                      key: ValueKey(
                        'attendance-auto-checkout-grace-${option.inMinutes}',
                      ),
                      label: Text(
                        attendanceAutoCheckOutGracePeriodLabel(option),
                      ),
                      selected: settings.gracePeriod == option,
                      onSelected: (_) {
                        unawaited(
                          syncDriver.setAutoCheckOutGracePeriod(
                            businessId: businessId,
                            gracePeriod: option,
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                key: const ValueKey('attendance-auto-checkout-exclusions'),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () =>
                    unawaited(_openExclusionsPicker(context, settings)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.group_outlined,
                        size: AppIcons.small,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          scopeLabel,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AttendanceUi.textPrimary(context),
                                fontWeight: AppFontWeights.semiBold,
                              ),
                        ),
                      ),
                      Text(
                        'تعديل',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: AppIcons.small,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
            ],
          ],
        ),
      ),
    );
  }
}
