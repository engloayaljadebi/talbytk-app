import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_admin_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_support.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_full_restore_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_management_helper.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/controllers/attendance_kiosk_controller.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

enum AttendanceHistoryStatusFilter { all, needsReview, pendingSync }

enum AttendanceDatePreset { currentMonth, previousMonth, last14Days, custom }

final class AttendanceManagementState {
  const AttendanceManagementState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.isMutating = false,
    this.businesses = const [],
    this.selectedBusinessId,
    this.locationName,
    this.timezone,
    this.isCacheExpired = false,
    this.isManagerAuthorized = false,
    this.actorIsOwner = false,
    this.members = const [],
    this.pinStatusByMembershipId = const {},
    required this.fromWorkDate,
    required this.toWorkDate,
    this.datePreset = AttendanceDatePreset.currentMonth,
    this.selectedMembershipFilterId,
    this.statusFilter = AttendanceHistoryStatusFilter.all,
    this.records = const [],
    this.periodReport = const AttendancePeriodReport(
      businessOpenDays: 0,
      businessCompletedDays: 0,
      businessCompletedPeriods: 0,
      openRecordsCount: 0,
      businessOpenDuration: Duration.zero,
      approvedBusinessOpenDuration: Duration.zero,
      totalEmployeesWorkedDuration: Duration.zero,
      employeeSummaries: [],
    ),
    this.hasDeferredImport = false,
    this.deferredSummary,
    this.isRestoring = false,
    this.restoreCanResume = false,
    this.restoreDeferredForOutbox = false,
    this.restorePagesImported = 0,
    this.restoreEventsImported = 0,
    this.restoreIssueCount = 0,
    this.restoreErrorCount = 0,
    this.selectedCalendarMembershipId,
    this.schedules = const [],
    this.allBusinessSchedules = const [],
    this.leaves = const [],
    this.bannerMessage,
    this.isBannerError = false,
  });

  final bool isLoading;
  final bool isRefreshing;
  final bool isMutating;
  final List<AttendanceKioskBusinessOption> businesses;
  final String? selectedBusinessId;
  final String? locationName;
  final String? timezone;
  final bool isCacheExpired;
  final bool isManagerAuthorized;
  final bool actorIsOwner;
  final List<AttendanceMemberSummary> members;
  final Map<String, AttendancePinLocalStatus> pinStatusByMembershipId;
  final String fromWorkDate;
  final String toWorkDate;
  final AttendanceDatePreset datePreset;
  final String? selectedMembershipFilterId;
  final AttendanceHistoryStatusFilter statusFilter;
  final List<AttendanceManagedRecordItem> records;
  final AttendancePeriodReport periodReport;
  final bool hasDeferredImport;
  final String? deferredSummary;
  final bool isRestoring;
  final bool restoreCanResume;
  final bool restoreDeferredForOutbox;
  final int restorePagesImported;
  final int restoreEventsImported;
  final int restoreIssueCount;
  final int restoreErrorCount;
  final String? selectedCalendarMembershipId;
  final List<EmployeeWorkScheduleRecord> schedules;
  final List<EmployeeWorkScheduleRecord> allBusinessSchedules;
  final List<EmployeeLeaveRecord> leaves;
  final String? bannerMessage;
  final bool isBannerError;

  AttendanceKioskBusinessOption? get selectedBusiness {
    if (selectedBusinessId == null) return null;
    for (final b in businesses) {
      if (b.id == selectedBusinessId) return b;
    }
    return null;
  }

  List<AttendanceManagedRecordItem> get filteredRecords {
    return switch (statusFilter) {
      AttendanceHistoryStatusFilter.all => records,
      AttendanceHistoryStatusFilter.needsReview =>
        records.where((r) => r.needsReview).toList(growable: false),
      AttendanceHistoryStatusFilter.pendingSync =>
        records
            .where(
              (r) =>
                  r.hasOutboxOperation || r.record.serverAttendanceId == null,
            )
            .toList(growable: false),
    };
  }

  List<AttendanceManagedRecordItem> get reviewQueueRecords {
    return records
        .where(
          (r) =>
              r.needsReview ||
              r.hasOutboxOperation ||
              r.record.serverAttendanceId == null,
        )
        .toList(growable: false);
  }

  AttendanceMemberSummary? findMember(String membershipId) {
    for (final m in members) {
      if (m.membershipId == membershipId) return m;
    }
    return null;
  }

  AttendanceManagementState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    bool? isMutating,
    List<AttendanceKioskBusinessOption>? businesses,
    String? selectedBusinessId,
    String? locationName,
    String? timezone,
    bool? isCacheExpired,
    bool? isManagerAuthorized,
    bool? actorIsOwner,
    List<AttendanceMemberSummary>? members,
    Map<String, AttendancePinLocalStatus>? pinStatusByMembershipId,
    String? fromWorkDate,
    String? toWorkDate,
    AttendanceDatePreset? datePreset,
    String? selectedMembershipFilterId,
    AttendanceHistoryStatusFilter? statusFilter,
    List<AttendanceManagedRecordItem>? records,
    AttendancePeriodReport? periodReport,
    bool? hasDeferredImport,
    String? deferredSummary,
    bool? isRestoring,
    bool? restoreCanResume,
    bool? restoreDeferredForOutbox,
    int? restorePagesImported,
    int? restoreEventsImported,
    int? restoreIssueCount,
    int? restoreErrorCount,
    String? selectedCalendarMembershipId,
    List<EmployeeWorkScheduleRecord>? schedules,
    List<EmployeeWorkScheduleRecord>? allBusinessSchedules,
    List<EmployeeLeaveRecord>? leaves,
    String? bannerMessage,
    bool? isBannerError,
    bool clearSelectedBusiness = false,
    bool clearLocation = false,
    bool clearMembershipFilter = false,
    bool clearCalendarMembership = false,
    bool clearDeferred = false,
    bool clearBanner = false,
  }) {
    return AttendanceManagementState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isMutating: isMutating ?? this.isMutating,
      businesses: businesses ?? this.businesses,
      selectedBusinessId: clearSelectedBusiness
          ? null
          : (selectedBusinessId ?? this.selectedBusinessId),
      locationName: clearLocation ? null : (locationName ?? this.locationName),
      timezone: clearLocation ? null : (timezone ?? this.timezone),
      isCacheExpired: isCacheExpired ?? this.isCacheExpired,
      isManagerAuthorized: isManagerAuthorized ?? this.isManagerAuthorized,
      actorIsOwner: actorIsOwner ?? this.actorIsOwner,
      members: members ?? this.members,
      pinStatusByMembershipId:
          pinStatusByMembershipId ?? this.pinStatusByMembershipId,
      fromWorkDate: fromWorkDate ?? this.fromWorkDate,
      toWorkDate: toWorkDate ?? this.toWorkDate,
      datePreset: datePreset ?? this.datePreset,
      selectedMembershipFilterId: clearMembershipFilter
          ? null
          : (selectedMembershipFilterId ?? this.selectedMembershipFilterId),
      statusFilter: statusFilter ?? this.statusFilter,
      records: records ?? this.records,
      periodReport: periodReport ?? this.periodReport,
      hasDeferredImport: clearDeferred
          ? false
          : (hasDeferredImport ?? this.hasDeferredImport),
      deferredSummary: clearDeferred
          ? null
          : (deferredSummary ?? this.deferredSummary),
      isRestoring: isRestoring ?? this.isRestoring,
      restoreCanResume: restoreCanResume ?? this.restoreCanResume,
      restoreDeferredForOutbox:
          restoreDeferredForOutbox ?? this.restoreDeferredForOutbox,
      restorePagesImported: restorePagesImported ?? this.restorePagesImported,
      restoreEventsImported:
          restoreEventsImported ?? this.restoreEventsImported,
      restoreIssueCount: restoreIssueCount ?? this.restoreIssueCount,
      restoreErrorCount: restoreErrorCount ?? this.restoreErrorCount,
      selectedCalendarMembershipId: clearCalendarMembership
          ? null
          : (selectedCalendarMembershipId ?? this.selectedCalendarMembershipId),
      schedules: schedules ?? this.schedules,
      allBusinessSchedules: allBusinessSchedules ?? this.allBusinessSchedules,
      leaves: leaves ?? this.leaves,
      bannerMessage: clearBanner ? null : (bannerMessage ?? this.bannerMessage),
      isBannerError: clearBanner
          ? false
          : (isBannerError ?? this.isBannerError),
    );
  }
}

final class AttendanceManagementController extends ChangeNotifier {
  AttendanceManagementController({
    required AppDatabase database,
    required this._sessionFence,
    required AttendanceManagementLocalDataSource localDataSource,
    required AttendanceRemoteDataSource remoteDataSource,
    required AttendanceAdminRemoteDataSource adminRemoteDataSource,
    required AttendanceSnapshotLocalDataSource snapshotLocalDataSource,
    required AttendanceHistoryLocalDataSource historyLocalDataSource,
    AttendanceFullRestoreCoordinator? fullRestoreCoordinator,
    required AttendancePinCredentialManager pinCredentialManager,
    required AttendancePinManagementHelper pinManagementHelper,
    required AttendanceAutoSyncDriver autoSyncDriver,
    required this._readCurrentUser,
    required this._readLoadedBusinesses,
    DateTime Function()? clock,
  }) : _db = database,
       _local = localDataSource,
       _remote = remoteDataSource,
       _adminRemote = adminRemoteDataSource,
       _snapshotLocal = snapshotLocalDataSource,
       _historyLocal = historyLocalDataSource,
       _fullRestore =
           fullRestoreCoordinator ??
           AttendanceFullRestoreCoordinator(
             remoteDataSource: remoteDataSource,
             localDataSource: historyLocalDataSource,
           ),
       _pinCredentials = pinCredentialManager,
       _pinHelper = pinManagementHelper,
       _autoSync = autoSyncDriver,
       _clock = clock ?? DateTime.now {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
    _state = _initialState();
  }

  static bool _tzReady = false;

  final AppDatabase _db;
  final AccountSessionFence _sessionFence;
  final AttendanceManagementLocalDataSource _local;
  final AttendanceRemoteDataSource _remote;
  final AttendanceAdminRemoteDataSource _adminRemote;
  final AttendanceSnapshotLocalDataSource _snapshotLocal;
  final AttendanceHistoryLocalDataSource _historyLocal;
  final AttendanceFullRestoreCoordinator _fullRestore;
  final AttendancePinCredentialManager _pinCredentials;
  final AttendancePinManagementHelper _pinHelper;
  final AttendanceAutoSyncDriver _autoSync;
  final AuthUserEntity? Function() _readCurrentUser;
  final List<BusinessEntity> Function() _readLoadedBusinesses;
  final DateTime Function() _clock;

  late AttendanceManagementState _state;
  AttendanceManagementState get state => _state;

  bool _disposed = false;
  bool _hasCustomDateRange = false;
  int _generation = 0;

  AttendanceManagementState _initialState() {
    final nowUtc = _clock().toUtc();
    final today = AttendanceWorkCalendar.formatDate(nowUtc);
    final from = AttendanceWorkCalendar.formatDate(
      DateTime.utc(nowUtc.year, nowUtc.month, 1),
    );
    return AttendanceManagementState(
      fromWorkDate: from,
      toWorkDate: today,
      datePreset: AttendanceDatePreset.currentMonth,
    );
  }

  void _emit(AttendanceManagementState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  void resetOnAccountChange() {
    _generation++;
    _emit(_initialState());
  }

  Future<void> initialize({
    String? initialBusinessId,
    bool refreshFromServer = true,
  }) async {
    final opGen = ++_generation;
    _emit(_state.copyWith(isLoading: true, clearBanner: true));

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      _emit(
        _initialState().copyWith(
          isLoading: false,
          bannerMessage: 'يجب تسجيل الدخول بحساب مدير أو مالك مخوّل أولاً.',
          isBannerError: true,
        ),
      );
      return;
    }

    final businesses = await _loadManagerBusinessOptions(
      lease,
      fallbackBusinessId: initialBusinessId,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    if (businesses.isEmpty) {
      _emit(
        _initialState().copyWith(
          isLoading: false,
          businesses: const [],
          bannerMessage: 'لا توجد أنشطة مخولة لإدارة الحضور لهذا الحساب.',
          isBannerError: true,
        ),
      );
      return;
    }

    final chosenId =
        initialBusinessId != null &&
            businesses.any((b) => b.id == initialBusinessId)
        ? initialBusinessId
        : businesses.first.id;

    _emit(
      _state.copyWith(
        businesses: businesses,
        selectedBusinessId: chosenId,
        isLoading: false,
      ),
    );

    await selectBusiness(chosenId, refreshFromServer: refreshFromServer);
  }

  Future<List<AttendanceKioskBusinessOption>> _loadManagerBusinessOptions(
    AccountSessionLease lease, {
    String? fallbackBusinessId,
  }) async {
    final byId = <String, AttendanceKioskBusinessOption>{};
    for (final b in _readLoadedBusinesses()) {
      if (b.roleCodes.isNotEmpty && !b.isAttendanceManagerOrOwner) {
        continue;
      }
      byId[b.id] = AttendanceKioskBusinessOption(
        id: b.id,
        name: b.name,
        locationName: b.location,
      );
    }

    final cachedLocations = await (_db.select(
      _db.businessLocationCacheRecords,
    )..where((t) => t.ownerUserId.equals(lease.ownerUserId))).get();
    lease.ensureCurrent();

    final cachedMemberships =
        await (_db.select(_db.businessMembershipCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.userId.equals(lease.ownerUserId) &
                  t.status.equals('active'),
            ))
            .get();
    lease.ensureCurrent();

    final roleCacheByBusiness = <String, List<String>>{};
    for (final m in cachedMemberships) {
      roleCacheByBusiness[m.businessId] =
          AttendanceManagementLocalDataSource.decodeRoles(m.roleCodesJson);
    }

    for (final loc in cachedLocations) {
      final cachedRoles = roleCacheByBusiness[loc.businessId];
      if (cachedRoles != null &&
          !AttendanceManagementLocalDataSource.hasManagerRole(cachedRoles)) {
        byId.remove(loc.businessId);
        continue;
      }
      final existing = byId[loc.businessId];
      byId[loc.businessId] = AttendanceKioskBusinessOption(
        id: loc.businessId,
        name: existing?.name ?? loc.name,
        locationName: loc.name,
        timezone: loc.timezone,
      );
    }

    if (fallbackBusinessId != null &&
        fallbackBusinessId.trim().isNotEmpty &&
        !byId.containsKey(fallbackBusinessId)) {
      final cachedRoles = roleCacheByBusiness[fallbackBusinessId];
      if (cachedRoles == null ||
          AttendanceManagementLocalDataSource.hasManagerRole(cachedRoles)) {
        byId[fallbackBusinessId] = AttendanceKioskBusinessOption(
          id: fallbackBusinessId,
          name: 'النشاط المحدد',
        );
      }
    }

    return List<AttendanceKioskBusinessOption>.unmodifiable(byId.values);
  }

  Future<void> selectBusiness(
    String businessId, {
    bool refreshFromServer = true,
  }) async {
    final opGen = ++_generation;
    _emit(
      _state.copyWith(
        selectedBusinessId: businessId,
        isLoading: true,
        clearMembershipFilter: true,
        clearCalendarMembership: true,
        clearDeferred: true,
        clearBanner: true,
      ),
    );

    await _loadLocalState(businessId, opGen);

    if (refreshFromServer && !_disposed && opGen == _generation) {
      await refreshAll(businessId: businessId);
    }
  }

  Future<void> refreshAll({String? businessId}) async {
    final targetBusinessId = businessId ?? _state.selectedBusinessId;
    if (targetBusinessId == null) return;
    final opGen = _generation;

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }

    _emit(_state.copyWith(isRefreshing: true, clearBanner: true));

    try {
      await _syncSnapshotAndPins(lease, targetBusinessId);
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      // Align default date window to the business's local date once location timezone is known.
      await _loadLocalState(targetBusinessId, opGen);
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      if (_state.isManagerAuthorized) {
        final tzName = _state.timezone;
        if (!_hasCustomDateRange && tzName != null && tzName.isNotEmpty) {
          final wallNow = tz.TZDateTime.from(
            _clock().toUtc(),
            tz.getLocation(tzName),
          );
          final localToday = AttendanceWorkCalendar.formatDate(wallNow);
          final localFrom = AttendanceWorkCalendar.formatDate(
            DateTime.utc(wallNow.year, wallNow.month, 1),
          );
          if (localToday != _state.toWorkDate ||
              localFrom != _state.fromWorkDate) {
            _emit(
              _state.copyWith(
                fromWorkDate: localFrom,
                toWorkDate: localToday,
                datePreset: AttendanceDatePreset.currentMonth,
              ),
            );
          }
        }
        var skipHistoryImport = false;
        try {
          final restoreResult = await _fullRestore.restore(
            lease: lease,
            businessId: targetBusinessId,
            manual: false,
            onProgress: _applyRestoreProgress,
          );
          _applyRestoreProgress(restoreResult.progress);
          skipHistoryImport =
              restoreResult.processed || restoreResult.deferredForOutbox;
          if (restoreResult.deferredForOutbox) {
            _emit(
              _state.copyWith(
                bannerMessage:
                    'تم تأجيل الاستعادة لوجود عمليات حضور تنتظر المزامنة.',
                isBannerError: false,
              ),
            );
          } else if (restoreResult.processed &&
              restoreResult.progress?.status ==
                  AttendanceRestoreStatuses.completed) {
            _emit(
              _state.copyWith(
                bannerMessage:
                    'اكتملت استعادة ${restoreResult.progress!.eventsImported} حدث حضور عبر ${restoreResult.progress!.pagesImported} صفحة.',
                isBannerError: false,
              ),
            );
          }
        } on Object {
          skipHistoryImport = true;
          final progress = await _historyLocal.fullRestoreProgress(
            lease: lease,
            businessId: targetBusinessId,
          );
          _applyRestoreProgress(progress);
          _emit(
            _state.copyWith(
              isRestoring: false,
              restoreCanResume: true,
              restoreErrorCount: _state.restoreErrorCount + 1,
              bannerMessage:
                  'تعذرت استعادة السجل الكامل. أعد المحاولة من زر الاستعادة؛ لم تُحذف البيانات المستوردة.',
              isBannerError: true,
            ),
          );
        }
        if (_disposed || opGen != _generation || !lease.isCurrent) return;
        await _autoSync.triggerNow(
          onlyIfDue: true,
          businessId: targetBusinessId,
        );
        if (!skipHistoryImport) {
          await _fetchAndImportHistory(
            lease: lease,
            businessId: targetBusinessId,
            fromWorkDate: _state.fromWorkDate,
            toWorkDate: _state.toWorkDate,
          );
        }
      }

      await _loadLocalState(targetBusinessId, opGen);
    } on AttendanceReadFailure catch (error) {
      if (_disposed || opGen != _generation) return;
      if (error.statusCode == 403) {
        _emit(
          _state.copyWith(
            isManagerAuthorized: false,
            bannerMessage:
                'هذه الشاشة متاحة لمالك النشاط أو المدير المخوّل فقط.',
            isBannerError: true,
          ),
        );
      } else {
        await _loadLocalState(targetBusinessId, opGen);
        if (_disposed || opGen != _generation) return;
        _emit(
          _state.copyWith(
            bannerMessage:
                'تعذر التحديث من الخادم — يتم عرض البيانات المخزنة محلياً.',
            isBannerError: false,
          ),
        );
      }
    } catch (_) {
      if (_disposed || opGen != _generation) return;
      await _loadLocalState(targetBusinessId, opGen);
    } finally {
      if (!_disposed && opGen == _generation) {
        _emit(_state.copyWith(isRefreshing: false));
      }
    }
  }

  void _applyRestoreProgress(AttendanceRestoreProgressRecord? progress) {
    if (progress == null) return;
    final canResume =
        progress.status == AttendanceRestoreStatuses.inProgress ||
        progress.status == AttendanceRestoreStatuses.pausedOutbox;
    _emit(
      _state.copyWith(
        isRestoring: progress.status == AttendanceRestoreStatuses.inProgress,
        restoreCanResume: canResume,
        restoreDeferredForOutbox:
            progress.status == AttendanceRestoreStatuses.pausedOutbox,
        restorePagesImported: progress.pagesImported,
        restoreEventsImported: progress.eventsImported,
        restoreIssueCount:
            progress.pendingRecords +
            progress.collisions +
            progress.unsupportedLegacy +
            progress.unlinkedEvents,
      ),
    );
  }

  Future<void> restoreAllHistory() async {
    final businessId = _state.selectedBusinessId;
    if (businessId == null ||
        !_state.isManagerAuthorized ||
        _state.isRestoring) {
      return;
    }

    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      return;
    }

    _emit(
      _state.copyWith(
        isRestoring: true,
        restoreDeferredForOutbox: false,
        restoreErrorCount: 0,
        clearBanner: true,
      ),
    );
    try {
      final result = await _fullRestore.restore(
        lease: lease,
        businessId: businessId,
        manual: true,
        onProgress: _applyRestoreProgress,
      );
      if (_disposed || !lease.isCurrent) return;
      _applyRestoreProgress(result.progress);
      if (result.deferredForOutbox) {
        _emit(
          _state.copyWith(
            isRestoring: false,
            restoreDeferredForOutbox: true,
            restoreCanResume: true,
            bannerMessage:
                'لم تبدأ الاستعادة: توجد عمليات حضور غير مرسلة. أعد المحاولة بعد مزامنتها.',
            isBannerError: true,
          ),
        );
      } else {
        _emit(
          _state.copyWith(
            isRestoring: false,
            restoreDeferredForOutbox: false,
            restoreCanResume: false,
            bannerMessage:
                'اكتملت الاستعادة: ${result.progress?.eventsImported ?? 0} حدث عبر ${result.progress?.pagesImported ?? 0} صفحة.',
            isBannerError: false,
          ),
        );
      }
      await _loadLocalState(businessId, _generation);
    } on Object {
      final progress = await _historyLocal.fullRestoreProgress(
        lease: lease,
        businessId: businessId,
      );
      if (_disposed || !lease.isCurrent) return;
      _applyRestoreProgress(progress);
      _emit(
        _state.copyWith(
          isRestoring: false,
          restoreCanResume: true,
          restoreErrorCount: _state.restoreErrorCount + 1,
          bannerMessage:
              'تعذرت الاستعادة (${_state.restoreErrorCount + 1} خطأ). أعد المحاولة؛ سيُستأنف العمل من آخر صفحة محفوظة.',
          isBannerError: true,
        ),
      );
    }
  }

  Future<void> _syncSnapshotAndPins(
    AccountSessionLease lease,
    String businessId,
  ) async {
    final snapshot = await _remote.fetchSnapshot(
      lease: lease,
      businessId: businessId,
    );
    await _snapshotLocal.replaceSnapshot(
      lease: lease,
      businessId: businessId,
      snapshot: snapshot,
    );
  }

  Future<void> _fetchAndImportHistory({
    required AccountSessionLease lease,
    required String businessId,
    required String fromWorkDate,
    required String toWorkDate,
  }) async {
    String? cursor;
    final seenCursors = <String>{};
    var inserted = 0;
    var updated = 0;
    var unchanged = 0;
    var pending = 0;
    var collisions = 0;
    var unsupportedLegacy = 0;
    var unlinkedEvents = 0;
    while (true) {
      lease.ensureCurrent();
      final page = await _remote.fetchRestorePage(
        lease: lease,
        businessId: businessId,
        fromWorkDate: fromWorkDate,
        toWorkDate: toWorkDate,
        cursor: cursor,
      );
      final imported = await _historyLocal.importRestorePage(
        lease: lease,
        businessId: businessId,
        page: page,
        requestedFromWorkDate: fromWorkDate,
        requestedToWorkDate: toWorkDate,
      );
      inserted += imported.inserted;
      updated += imported.updated;
      unchanged += imported.unchanged;
      pending += imported.pending;
      collisions += imported.collisions;
      unsupportedLegacy += imported.unsupportedLegacy;
      unlinkedEvents += imported.unlinkedEvents;
      cursor = page.nextCursor;
      if (!page.hasMore) break;
      if (cursor == null || !seenCursors.add(cursor)) {
        throw StateError('Attendance restore cursor did not advance.');
      }
    }
    final importResult = AttendanceHistoryImportResult(
      inserted: inserted,
      updated: updated,
      unchanged: unchanged,
      pending: pending,
      collisions: collisions,
      unsupportedLegacy: unsupportedLegacy,
      unlinkedEvents: unlinkedEvents,
    );

    if (importResult.hasDeferred) {
      _emit(
        _state.copyWith(
          hasDeferredImport: true,
          deferredSummary:
              'سجلات معلقة محلياً (${importResult.pending}) أو متعارضة (${importResult.collisions})، وأحداث انصراف غير مرتبطة (${importResult.unlinkedEvents}) بانتظار المزامنة أو التصحيح.',
        ),
      );
    } else {
      _emit(_state.copyWith(clearDeferred: true));
    }
  }

  Future<void> _loadLocalState(String businessId, int opGen) async {
    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      _emit(_state.copyWith(isLoading: false, isManagerAuthorized: false));
      return;
    }

    final currentUser = _readCurrentUser();
    final overview = await _local.loadBusinessOverview(
      lease: lease,
      businessId: businessId,
      currentUser: currentUser,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    final actorIsOwner = overview.members.any(
      (m) => m.userId == lease.ownerUserId && m.roleCodes.contains('owner'),
    );

    final pinMap = <String, AttendancePinLocalStatus>{};
    for (final member in overview.members) {
      pinMap[member.membershipId] = await _pinCredentials.inspectStatus(
        lease: lease,
        businessId: businessId,
        membershipId: member.membershipId,
      );
      if (_disposed || opGen != _generation || !lease.isCurrent) return;
    }

    final validMemberIds = overview.members.map((m) => m.membershipId).toSet();

    final memberFilter =
        _state.selectedMembershipFilterId != null &&
            validMemberIds.contains(_state.selectedMembershipFilterId)
        ? _state.selectedMembershipFilterId
        : null;

    final calendarMembership =
        _state.selectedCalendarMembershipId != null &&
            validMemberIds.contains(_state.selectedCalendarMembershipId)
        ? _state.selectedCalendarMembershipId
        : (overview.members.isNotEmpty
              ? overview.members.first.membershipId
              : null);

    final allPeriodRecords = await _local.loadHistoryRecords(
      lease: lease,
      businessId: businessId,
      fromWorkDate: _state.fromWorkDate,
      toWorkDate: _state.toWorkDate,
      membershipIdFilter: null,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    final records = memberFilter == null
        ? allPeriodRecords
        : allPeriodRecords
              .where((item) => item.record.businessMembershipId == memberFilter)
              .toList(growable: false);

    final periodReport = AttendanceReportCalculator.buildReport(
      members: overview.members,
      periodRecords: allPeriodRecords,
    );

    final allBusinessSchedules = await _local.loadSchedules(
      lease: lease,
      businessId: businessId,
      membershipIdFilter: null,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    final schedules = calendarMembership == null
        ? allBusinessSchedules
        : allBusinessSchedules
              .where((s) => s.businessMembershipId == calendarMembership)
              .toList(growable: false);

    final leaves = await _local.loadLeaves(
      lease: lease,
      businessId: businessId,
      membershipIdFilter: calendarMembership,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;
    final restoreProgress = await _historyLocal.fullRestoreProgress(
      lease: lease,
      businessId: businessId,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    _emit(
      _state.copyWith(
        isLoading: false,
        locationName: overview.location?.name,
        timezone: overview.location?.timezone,
        isCacheExpired: overview.cacheExpired,
        isManagerAuthorized: overview.actorIsManagerOrOwner,
        actorIsOwner: actorIsOwner,
        members: overview.members,
        pinStatusByMembershipId:
            Map<String, AttendancePinLocalStatus>.unmodifiable(pinMap),
        selectedMembershipFilterId: memberFilter,
        clearMembershipFilter: memberFilter == null,
        selectedCalendarMembershipId: calendarMembership,
        clearCalendarMembership: calendarMembership == null,
        records: records,
        periodReport: periodReport,
        schedules: schedules,
        allBusinessSchedules: allBusinessSchedules,
        leaves: leaves,
        isRestoring:
            restoreProgress?.status == AttendanceRestoreStatuses.inProgress,
        restoreCanResume:
            restoreProgress?.status == AttendanceRestoreStatuses.inProgress ||
            restoreProgress?.status == AttendanceRestoreStatuses.pausedOutbox,
        restoreDeferredForOutbox:
            restoreProgress?.status == AttendanceRestoreStatuses.pausedOutbox,
        restorePagesImported: restoreProgress?.pagesImported ?? 0,
        restoreEventsImported: restoreProgress?.eventsImported ?? 0,
        restoreIssueCount: restoreProgress == null
            ? 0
            : restoreProgress.pendingRecords +
                  restoreProgress.collisions +
                  restoreProgress.unsupportedLegacy +
                  restoreProgress.unlinkedEvents,
      ),
    );
  }

  DateTime _currentBusinessCivilDate() {
    final tzName = _state.timezone;
    final utcNow = _clock().toUtc();
    if (tzName != null && tzName.isNotEmpty) {
      try {
        final wall = tz.TZDateTime.from(utcNow, tz.getLocation(tzName));
        return DateTime.utc(wall.year, wall.month, wall.day);
      } catch (_) {}
    }
    return DateTime.utc(utcNow.year, utcNow.month, utcNow.day);
  }

  Future<void> selectCurrentMonth({bool fetchRemote = true}) async {
    final today = _currentBusinessCivilDate();
    final first = DateTime.utc(today.year, today.month, 1);
    await setDateRange(
      fromWorkDate: AttendanceWorkCalendar.formatDate(first),
      toWorkDate: AttendanceWorkCalendar.formatDate(today),
      fetchRemote: fetchRemote,
      preset: AttendanceDatePreset.currentMonth,
      markCustomRange: false,
    );
  }

  Future<void> selectPreviousMonth({bool fetchRemote = true}) async {
    final today = _currentBusinessCivilDate();
    final firstOfCurrent = DateTime.utc(today.year, today.month, 1);
    final lastOfPrev = firstOfCurrent.subtract(const Duration(days: 1));
    final firstOfPrev = DateTime.utc(lastOfPrev.year, lastOfPrev.month, 1);
    await setDateRange(
      fromWorkDate: AttendanceWorkCalendar.formatDate(firstOfPrev),
      toWorkDate: AttendanceWorkCalendar.formatDate(lastOfPrev),
      fetchRemote: fetchRemote,
      preset: AttendanceDatePreset.previousMonth,
    );
  }

  Future<void> selectLast14Days({bool fetchRemote = true}) async {
    final today = _currentBusinessCivilDate();
    final from = today.subtract(const Duration(days: 13));
    await setDateRange(
      fromWorkDate: AttendanceWorkCalendar.formatDate(from),
      toWorkDate: AttendanceWorkCalendar.formatDate(today),
      fetchRemote: fetchRemote,
      preset: AttendanceDatePreset.last14Days,
    );
  }

  Future<void> setDateRange({
    required String fromWorkDate,
    required String toWorkDate,
    bool fetchRemote = true,
    AttendanceDatePreset preset = AttendanceDatePreset.custom,
    bool markCustomRange = true,
  }) async {
    try {
      AttendanceRemoteSupport.requireDateRangeWithin31Days(
        fromWorkDate,
        toWorkDate,
      );
    } on ArgumentError {
      _emit(
        _state.copyWith(
          bannerMessage: 'يجب أن يكون نطاق التاريخ صحيحاً ولا يتجاوز 31 يوماً.',
          isBannerError: true,
        ),
      );
      return;
    }

    _hasCustomDateRange = markCustomRange;
    _emit(
      _state.copyWith(
        fromWorkDate: fromWorkDate,
        toWorkDate: toWorkDate,
        datePreset: preset,
        clearBanner: true,
      ),
    );
    final businessId = _state.selectedBusinessId;
    if (businessId == null) return;

    final opGen = _generation;
    await _loadLocalState(businessId, opGen);

    if (fetchRemote && _state.isManagerAuthorized) {
      try {
        final lease = _sessionFence.capture();
        await _fetchAndImportHistory(
          lease: lease,
          businessId: businessId,
          fromWorkDate: fromWorkDate,
          toWorkDate: toWorkDate,
        );
        await _loadLocalState(businessId, opGen);
      } on AttendanceReadFailure {
        // Keep locally loaded records when offline.
      } catch (_) {}
    }
  }

  Future<void> setHistoryEmployeeFilter(String? membershipId) async {
    _emit(
      _state.copyWith(
        selectedMembershipFilterId: membershipId,
        clearMembershipFilter: membershipId == null,
      ),
    );
    final businessId = _state.selectedBusinessId;
    if (businessId != null) {
      await _loadLocalState(businessId, _generation);
    }
  }

  void setStatusFilter(AttendanceHistoryStatusFilter filter) {
    _emit(_state.copyWith(statusFilter: filter));
  }

  Future<void> selectCalendarEmployee(String membershipId) async {
    _emit(_state.copyWith(selectedCalendarMembershipId: membershipId));
    final businessId = _state.selectedBusinessId;
    if (businessId != null) {
      await _loadLocalState(businessId, _generation);
    }
  }

  Future<void> reviewRecord({
    required AttendanceManagedRecordItem item,
    required api.AttendanceReviewRequestEventEnum event,
    required api.AttendanceReviewRequestDecisionEnum decision,
    String? reason,
    int? localHour,
    int? localMinute,
  }) async {
    final businessId = _state.selectedBusinessId;
    final timezone = _state.timezone;
    if (businessId == null || timezone == null || !_state.isManagerAuthorized) {
      throw StateError('بيانات النشاط أو صلاحية المدير غير متوفرة.');
    }
    if (!item.canReview || item.record.serverAttendanceId == null) {
      throw StateError('لا يمكن مراجعة سجل معلق بانتظار المزامنة.');
    }

    String? officialAtUtc;
    if (decision == api.AttendanceReviewRequestDecisionEnum.correct) {
      if (localHour == null || localMinute == null) {
        throw ArgumentError('حدد الوقت الرسمي الجديد للتصحيح.');
      }
      officialAtUtc = _local.localWallTimeToUtcIso(
        workDate: item.record.workDate,
        hour: localHour,
        minute: localMinute,
        timezone: timezone,
      );
    }

    final opGen = _generation;
    final lease = _sessionFence.capture();
    _emit(_state.copyWith(isMutating: true, clearBanner: true));

    try {
      await _adminRemote.reviewRecord(
        lease: lease,
        businessId: businessId,
        recordId: item.record.serverAttendanceId!,
        event: event,
        decision: decision,
        expectedVersion: item.record.version,
        reason: reason,
        officialAtUtc: officialAtUtc,
      );

      await _fetchAndImportHistory(
        lease: lease,
        businessId: businessId,
        fromWorkDate: item.record.workDate,
        toWorkDate: item.record.workDate,
      );
      await _loadLocalState(businessId, opGen);

      if (_disposed || opGen != _generation) return;
      if (!_state.hasDeferredImport) {
        _emit(
          _state.copyWith(
            bannerMessage: 'تم حفظ قرار المراجعة وتحديث السجل.',
            isBannerError: false,
          ),
        );
      }
    } on AttendanceAdminFailure catch (error) {
      if (error.isConflict) {
        try {
          await _fetchAndImportHistory(
            lease: lease,
            businessId: businessId,
            fromWorkDate: item.record.workDate,
            toWorkDate: item.record.workDate,
          );
          await _loadLocalState(businessId, opGen);
        } catch (_) {}
        _emit(
          _state.copyWith(
            bannerMessage:
                'تعارض في نسخة السجل (409) — تم تحديث أحدث بيانات من الخادم، أعد المحاولة.',
            isBannerError: true,
          ),
        );
      } else {
        _emit(
          _state.copyWith(
            bannerMessage: _adminErrorMessage(error),
            isBannerError: true,
          ),
        );
      }
      rethrow;
    } finally {
      if (!_disposed && opGen == _generation) {
        _emit(_state.copyWith(isMutating: false));
      }
    }
  }

  Future<void> createEmployee({
    required String displayName,
    required String username,
    required String password,
    required api.StoreBusinessEmployeeRequestRoleCodeEnum roleCode,
  }) async {
    String? createdMembershipId;
    await _runCalendarMutation(
      action: (lease, businessId) async {
        final created = await _adminRemote.createEmployee(
          lease: lease,
          businessId: businessId,
          displayName: displayName,
          username: username,
          password: password,
          roleCode: roleCode,
        );
        createdMembershipId = created.businessMembershipId;
        return created;
      },
      successMessage: 'تمت إضافة الموظف وتحديث القائمة فوراً.',
    );

    if (createdMembershipId != null &&
        _state.members.any((m) => m.membershipId == createdMembershipId)) {
      await selectCalendarEmployee(createdMembershipId!);
    }
  }

  Future<void> createSchedule({
    required String membershipId,
    required int dayOfWeek,
    required bool isRestDay,
    String? startsAt,
    String? endsAt,
    required int endDayOffset,
    required String effectiveFrom,
    String? effectiveTo,
  }) async {
    await _runCalendarMutation(
      action: (lease, businessId) => _adminRemote.createSchedule(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        dayOfWeek: dayOfWeek,
        isRestDay: isRestDay,
        startsAt: startsAt,
        endsAt: endsAt,
        endDayOffset: endDayOffset,
        effectiveFrom: effectiveFrom,
        effectiveTo: effectiveTo,
      ),
      successMessage: 'تم إنشاء جدول الدوام وتحديث الكاش المحلي.',
    );
  }

  Future<void> reviseSchedule({
    required String membershipId,
    required String scheduleId,
    required int expectedVersion,
    required bool isRestDay,
    String? startsAt,
    String? endsAt,
    required int endDayOffset,
    required String effectiveFrom,
  }) async {
    await _runCalendarMutation(
      action: (lease, businessId) => _adminRemote.reviseSchedule(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        scheduleId: scheduleId,
        expectedVersion: expectedVersion,
        isRestDay: isRestDay,
        startsAt: startsAt,
        endsAt: endsAt,
        endDayOffset: endDayOffset,
        effectiveFrom: effectiveFrom,
      ),
      successMessage: 'تم تعديل جدول الدوام وتحديث الكشك فوراً.',
    );
  }

  Future<void> createLeave({
    required String membershipId,
    required api.AttendanceLeaveCreateRequestTypeEnum type,
    required String startsOn,
    required String endsOn,
    String? reason,
  }) async {
    await _runCalendarMutation(
      action: (lease, businessId) => _adminRemote.createLeave(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        type: type,
        startsOn: startsOn,
        endsOn: endsOn,
        reason: reason,
      ),
      successMessage: 'تم تسجيل الإجازة وتحديث الكاش المحلي.',
    );
  }

  Future<void> cancelLeave({
    required String membershipId,
    required String leaveId,
    required int expectedVersion,
  }) async {
    await _runCalendarMutation(
      action: (lease, businessId) => _adminRemote.cancelLeave(
        lease: lease,
        businessId: businessId,
        membershipId: membershipId,
        leaveId: leaveId,
        expectedVersion: expectedVersion,
      ),
      successMessage: 'تم إلغاء الإجازة وتحديث الكشك فوراً.',
    );
  }

  Future<void> _runCalendarMutation({
    required Future<Object?> Function(
      AccountSessionLease lease,
      String businessId,
    )
    action,
    required String successMessage,
  }) async {
    final businessId = _state.selectedBusinessId;
    if (businessId == null || !_state.isManagerAuthorized) {
      throw StateError('صلاحية المدير غير متوفرة.');
    }

    final opGen = _generation;
    final lease = _sessionFence.capture();
    _emit(_state.copyWith(isMutating: true, clearBanner: true));

    try {
      await action(lease, businessId);
      await _syncSnapshotAndPins(lease, businessId);
      await _loadLocalState(businessId, opGen);

      if (_disposed || opGen != _generation) return;
      _emit(
        _state.copyWith(bannerMessage: successMessage, isBannerError: false),
      );
    } on AttendanceAdminFailure catch (error) {
      if (error.isConflict) {
        try {
          await _syncSnapshotAndPins(lease, businessId);
          await _loadLocalState(businessId, opGen);
        } catch (_) {}
      }
      _emit(
        _state.copyWith(
          bannerMessage: _adminErrorMessage(error),
          isBannerError: true,
        ),
      );
      rethrow;
    } finally {
      if (!_disposed && opGen == _generation) {
        _emit(_state.copyWith(isMutating: false));
      }
    }
  }

  Future<void> setEmployeePin({
    required String membershipId,
    required String pin,
  }) async {
    final businessId = _state.selectedBusinessId;
    if (businessId == null) throw StateError('اختر النشاط أولاً.');
    final lease = _sessionFence.capture();
    _ensureCanManagePin(lease, membershipId);
    await _pinHelper.setPin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
      pin: pin,
    );
    await _loadLocalState(businessId, _generation);
    _emit(
      _state.copyWith(
        bannerMessage: 'تم تعيين PIN محلياً. سيعمل الكشك دون إنترنت.',
        isBannerError: false,
      ),
    );
  }

  void _ensureCanManagePin(AccountSessionLease lease, String membershipId) {
    lease.ensureCurrent();
    AttendanceMemberSummary? target;
    AttendanceMemberSummary? actor;
    for (final member in _state.members) {
      if (member.membershipId == membershipId) target = member;
      if (member.userId == lease.ownerUserId) actor = member;
    }
    if (target == null || actor == null) {
      throw StateError('تعذر التحقق من صلاحية إدارة PIN.');
    }
    final actorIsOwner = actor.roleCodes.contains('owner');
    final actorIsManager = actor.roleCodes.contains('manager');
    if (!actorIsOwner && !actorIsManager) {
      throw StateError('يلزم أن يكون المستخدم مديراً لإدارة PIN.');
    }
    final targetIsElevated =
        target.roleCodes.contains('owner') ||
        target.roleCodes.contains('manager');
    if (!actorIsOwner && targetIsElevated) {
      throw StateError('المدير لا يستطيع تغيير PIN لمالك أو مدير آخر.');
    }
  }

  Future<void> revokeEmployeePin({required String membershipId}) async {
    final businessId = _state.selectedBusinessId;
    if (businessId == null) throw StateError('اختر النشاط أولاً.');
    final lease = _sessionFence.capture();
    _ensureCanManagePin(lease, membershipId);
    await _pinHelper.revokePin(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
    );
    await _loadLocalState(businessId, _generation);
    _emit(
      _state.copyWith(
        bannerMessage: 'تم إلغاء الرقم السري لهذا الموظف.',
        isBannerError: false,
      ),
    );
  }

  String formatInstant(DateTime? utcInstant) {
    final timezone = _state.timezone;
    if (timezone == null || timezone.isEmpty) {
      if (utcInstant == null) return '—';
      final u = utcInstant.toUtc();
      return '${u.hour.toString().padLeft(2, '0')}:${u.minute.toString().padLeft(2, '0')}';
    }
    return _local.formatTimeInTimezone(utcInstant, timezone);
  }

  ({int hour, int minute})? extractLocalHourMinute(DateTime? utcInstant) {
    final timezone = _state.timezone;
    if (utcInstant == null || timezone == null || timezone.isEmpty) {
      return null;
    }
    final local = tz.TZDateTime.from(
      utcInstant.toUtc(),
      tz.getLocation(timezone),
    );
    return (hour: local.hour, minute: local.minute);
  }

  String _adminErrorMessage(AttendanceAdminFailure error) {
    if (error.code == 'invalid_or_duplicate_username') {
      return 'اسم المستخدم غير صالح أو مستخدم مسبقاً.';
    }
    return switch (error.statusCode) {
      403 => 'ليست لديك صلاحية تنفيذ هذا الإجراء.',
      409 =>
        'حدث تعارض في البيانات أو تم تعديل السجل مسبقاً. حدّث وحاول مجدداً.',
      422 => 'البيانات المدخلة غير صالحة. تحقق من الحقول المطلوبة.',
      503 => 'خدمة الحضور غير مفعلة حالياً على الخادم.',
      _ => 'تعذر إتمام العملية. تأكد من الاتصال بالإنترنت.',
    };
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
