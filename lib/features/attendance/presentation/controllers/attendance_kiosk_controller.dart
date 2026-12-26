import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_context_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_snapshot_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_full_restore_coordinator.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_auto_check_out_service.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_credential_manager.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_management_helper.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_work_calendar.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final class AttendanceKioskBusinessOption {
  const AttendanceKioskBusinessOption({
    required this.id,
    required this.name,
    this.locationName,
    this.timezone,
  });

  final String id;
  final String name;
  final String? locationName;
  final String? timezone;
}

final class AttendanceKioskEmployeeOption {
  const AttendanceKioskEmployeeOption({
    required this.membershipId,
    required this.userId,
    required this.displayName,
    required this.roleCodes,
    required this.pinStatus,
    required this.kioskStatus,
    required this.activeWorkDate,
    required this.activeAttendanceId,
    required this.syncLabel,
    required this.reviewLabel,
    required this.hasConflict,
    required this.isManagerOrOwner,
    this.isFlexibleMode = false,
    this.hasFullDayLeave = false,
    this.flexibleExpectedCheckOutAt,
    this.flexibleReminderSkipped = false,
  });

  final String membershipId;
  final String userId;
  final String displayName;
  final List<String> roleCodes;
  final AttendancePinLocalStatus pinStatus;
  final AttendanceKioskStatus kioskStatus;
  final String? activeWorkDate;
  final String? activeAttendanceId;
  final String syncLabel;
  final String reviewLabel;
  final bool hasConflict;
  final bool isManagerOrOwner;
  final bool isFlexibleMode;
  final bool hasFullDayLeave;
  final DateTime? flexibleExpectedCheckOutAt;
  final bool flexibleReminderSkipped;
}

final class AttendanceKioskState {
  const AttendanceKioskState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.businesses = const [],
    this.selectedBusinessId,
    this.locationName,
    this.timezone,
    this.cacheExpiresAt,
    this.isCacheExpired = false,
    this.isManagerAuthorized = false,
    this.employees = const [],
    this.selectedMembershipId,
    this.bannerMessage,
    this.isBannerError = false,
    this.isRestoring = false,
    this.restoreCanResume = false,
    this.restoreDeferredForOutbox = false,
    this.restorePagesImported = 0,
    this.restoreEventsImported = 0,
    this.restoreIssueCount = 0,
    this.restoreErrorCount = 0,
  });

  final bool isLoading;
  final bool isRefreshing;
  final List<AttendanceKioskBusinessOption> businesses;
  final String? selectedBusinessId;
  final String? locationName;
  final String? timezone;
  final DateTime? cacheExpiresAt;
  final bool isCacheExpired;
  final bool isManagerAuthorized;
  final List<AttendanceKioskEmployeeOption> employees;
  final String? selectedMembershipId;
  final String? bannerMessage;
  final bool isBannerError;
  final bool isRestoring;
  final bool restoreCanResume;
  final bool restoreDeferredForOutbox;
  final int restorePagesImported;
  final int restoreEventsImported;
  final int restoreIssueCount;
  final int restoreErrorCount;

  AttendanceKioskBusinessOption? get selectedBusiness {
    if (selectedBusinessId == null) return null;
    for (final item in businesses) {
      if (item.id == selectedBusinessId) return item;
    }
    return null;
  }

  AttendanceKioskEmployeeOption? get selectedEmployee {
    if (selectedMembershipId == null) return null;
    for (final item in employees) {
      if (item.membershipId == selectedMembershipId) return item;
    }
    return null;
  }

  AttendanceKioskState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    List<AttendanceKioskBusinessOption>? businesses,
    String? selectedBusinessId,
    String? locationName,
    String? timezone,
    DateTime? cacheExpiresAt,
    bool? isCacheExpired,
    bool? isManagerAuthorized,
    List<AttendanceKioskEmployeeOption>? employees,
    String? selectedMembershipId,
    String? bannerMessage,
    bool? isBannerError,
    bool? isRestoring,
    bool? restoreCanResume,
    bool? restoreDeferredForOutbox,
    int? restorePagesImported,
    int? restoreEventsImported,
    int? restoreIssueCount,
    int? restoreErrorCount,
    bool clearSelectedBusiness = false,
    bool clearSelectedEmployee = false,
    bool clearLocation = false,
    bool clearBanner = false,
  }) {
    return AttendanceKioskState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      businesses: businesses ?? this.businesses,
      selectedBusinessId: clearSelectedBusiness
          ? null
          : (selectedBusinessId ?? this.selectedBusinessId),
      locationName: clearLocation ? null : (locationName ?? this.locationName),
      timezone: clearLocation ? null : (timezone ?? this.timezone),
      cacheExpiresAt: clearLocation
          ? null
          : (cacheExpiresAt ?? this.cacheExpiresAt),
      isCacheExpired: isCacheExpired ?? this.isCacheExpired,
      isManagerAuthorized: isManagerAuthorized ?? this.isManagerAuthorized,
      employees: employees ?? this.employees,
      selectedMembershipId: clearSelectedEmployee
          ? null
          : (selectedMembershipId ?? this.selectedMembershipId),
      bannerMessage: clearBanner ? null : (bannerMessage ?? this.bannerMessage),
      isBannerError: clearBanner
          ? false
          : (isBannerError ?? this.isBannerError),
      isRestoring: isRestoring ?? this.isRestoring,
      restoreCanResume: restoreCanResume ?? this.restoreCanResume,
      restoreDeferredForOutbox:
          restoreDeferredForOutbox ?? this.restoreDeferredForOutbox,
      restorePagesImported: restorePagesImported ?? this.restorePagesImported,
      restoreEventsImported:
          restoreEventsImported ?? this.restoreEventsImported,
      restoreIssueCount: restoreIssueCount ?? this.restoreIssueCount,
      restoreErrorCount: restoreErrorCount ?? this.restoreErrorCount,
    );
  }
}

final class AttendanceKioskController extends ChangeNotifier {
  AttendanceKioskController({
    required AppDatabase database,
    required this._sessionFence,
    required this._repository,
    required AttendanceRemoteDataSource remoteDataSource,
    required AttendanceSnapshotLocalDataSource snapshotLocalDataSource,
    required AttendanceHistoryLocalDataSource historyLocalDataSource,
    AttendanceFullRestoreCoordinator? fullRestoreCoordinator,
    required AttendancePinCredentialManager pinCredentialManager,
    AttendancePinManagementHelper? pinManagementHelper,
    required AttendanceAutoSyncDriver autoSyncDriver,
    AttendanceAutoCheckOutService? autoCheckOutService,
    AttendanceSyncPreferences? preferences,
    required this._readCurrentUser,
    required this._readLoadedBusinesses,
    DateTime Function()? clock,
  }) : _db = database,
       _remote = remoteDataSource,
       _snapshotLocal = snapshotLocalDataSource,
       _historyLocal = historyLocalDataSource,
       _fullRestore =
           fullRestoreCoordinator ??
           AttendanceFullRestoreCoordinator(
             remoteDataSource: remoteDataSource,
             localDataSource: historyLocalDataSource,
           ),
       _pinCredentials = pinCredentialManager,
       _pinHelper =
           pinManagementHelper ??
           AttendancePinManagementHelper(
             pinCredentialManager: pinCredentialManager,
           ),
       _autoSync = autoSyncDriver,
       _autoCheckOut = autoCheckOutService,
       // ignore: prefer_initializing_formals
       _preferences = preferences,
       _clock = clock ?? DateTime.now {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
    _local = AttendanceLocalDataSource(_db);
    _contextLocal = AttendanceContextLocalDataSource(_db);
  }

  static bool _tzReady = false;
  final AppDatabase _db;
  late final AttendanceLocalDataSource _local;
  late final AttendanceContextLocalDataSource _contextLocal;
  final AccountSessionFence _sessionFence;
  final AttendanceRepository _repository;
  final AttendanceRemoteDataSource _remote;
  final AttendanceSnapshotLocalDataSource _snapshotLocal;
  final AttendanceHistoryLocalDataSource _historyLocal;
  final AttendanceFullRestoreCoordinator _fullRestore;
  final AttendancePinCredentialManager _pinCredentials;
  final AttendancePinManagementHelper _pinHelper;
  final AttendanceAutoSyncDriver _autoSync;
  final AttendanceAutoCheckOutService? _autoCheckOut;
  final AttendanceSyncPreferences? _preferences;
  final AuthUserEntity? Function() _readCurrentUser;
  final List<BusinessEntity> Function() _readLoadedBusinesses;
  final DateTime Function() _clock;

  AttendanceKioskState _state = const AttendanceKioskState();
  AttendanceKioskState get state => _state;

  bool _disposed = false;
  int _generation = 0;

  void _emit(AttendanceKioskState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  void resetOnAccountChange() {
    _generation++;
    _emit(const AttendanceKioskState());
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
        const AttendanceKioskState(
          isLoading: false,
          bannerMessage: 'يجب تسجيل الدخول بحساب مدير مخول أولاً.',
          isBannerError: true,
        ),
      );
      return;
    }

    final businesses = await _loadBusinessOptions(
      lease,
      fallbackBusinessId: initialBusinessId,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    if (businesses.isEmpty) {
      _emit(
        const AttendanceKioskState(
          isLoading: false,
          businesses: [],
          bannerMessage: 'لا توجد أنشطة تجارية مرتبطة بهذا الحساب.',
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

  Future<List<AttendanceKioskBusinessOption>> _loadBusinessOptions(
    AccountSessionLease lease, {
    String? fallbackBusinessId,
  }) async {
    final byId = <String, AttendanceKioskBusinessOption>{};
    for (final b in _readLoadedBusinesses()) {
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

    for (final loc in cachedLocations) {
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
      byId[fallbackBusinessId] = AttendanceKioskBusinessOption(
        id: fallbackBusinessId,
        name: 'النشاط المحدد',
      );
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
        clearSelectedEmployee: true,
        clearBanner: true,
      ),
    );

    await _loadLocalBusinessContext(businessId, opGen);

    if (refreshFromServer && !_disposed && opGen == _generation) {
      await refreshBusinessFromServer(businessId: businessId);
    }
  }

  void selectEmployee(String membershipId) {
    if (_disposed) return;
    _emit(
      _state.copyWith(selectedMembershipId: membershipId, clearBanner: true),
    );
  }

  Future<void> refreshBusinessFromServer({String? businessId}) async {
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

    String? infoMessage;
    var isError = false;

    try {
      final snapshot = await _remote.fetchSnapshot(
        lease: lease,
        businessId: targetBusinessId,
      );
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      try {
        await _snapshotLocal.replaceSnapshot(
          lease: lease,
          businessId: targetBusinessId,
          snapshot: snapshot,
        );
      } on StateError {
        // Same-second snapshot refresh can be safely ignored if local cache
        // already holds the same generation timestamp.
      }
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      try {
        final restoreResult = await _fullRestore.restore(
          lease: lease,
          businessId: targetBusinessId,
          manual: false,
          onProgress: _applyRestoreProgress,
        );
        _applyRestoreProgress(restoreResult.progress);
        if (restoreResult.deferredForOutbox) {
          infoMessage =
              'تم تأجيل استعادة السجل لوجود عمليات حضور تنتظر المزامنة.';
        } else if (restoreResult.processed &&
            restoreResult.progress?.status ==
                AttendanceRestoreStatuses.completed) {
          infoMessage =
              'اكتملت استعادة ${restoreResult.progress!.eventsImported} حدث حضور عبر ${restoreResult.progress!.pagesImported} صفحة.';
        }
      } on Object {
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
          ),
        );
        infoMessage =
            'تعذرت استعادة السجل الكامل. أعد المحاولة عند توفر الاتصال؛ البيانات المحلية محفوظة.';
        isError = true;
      }
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      await _autoSync.triggerNow(
        businessId: targetBusinessId,
        onlyIfDue: false,
        refreshSnapshot: false,
      );
      if (_disposed || opGen != _generation || !lease.isCurrent) return;

      infoMessage ??= 'تم تحديث بيانات الكشك ومزامنة السجلات.';
    } on AttendanceReadFailure catch (error) {
      if (error.statusCode == 403) {
        infoMessage = 'هذا الحساب غير مخوّل لإدارة الحضور في هذا النشاط.';
        isError = true;
      } else if (error.statusCode == 503) {
        infoMessage =
            'خدمة الحضور غير مفعلة على الخادم حالياً — يعمل الكشك محلياً.';
      } else {
        infoMessage =
            'تعذر الاتصال بالخادم — يعمل الكشك بالبيانات المحلية المحفوظة.';
      }
    } on StateError {
      if (!_disposed && opGen == _generation && lease.isCurrent) {
        infoMessage =
            'تعذر تحديث لقطة الحضور — يتم الاعتماد على النسخة المحلية.';
      }
    } catch (_) {
      infoMessage =
          'تعذر الاتصال بالخادم — يعمل الكشك بالبيانات المحلية المحفوظة.';
    }

    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    final updatedBusinesses = await _loadBusinessOptions(
      lease,
      fallbackBusinessId: targetBusinessId,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    await _loadLocalBusinessContext(targetBusinessId, opGen);
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    _emit(
      _state.copyWith(
        isRefreshing: false,
        businesses: updatedBusinesses,
        bannerMessage: infoMessage,
        isBannerError: isError,
      ),
    );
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

  Future<void> _loadLocalBusinessContext(String businessId, int opGen) async {
    final AccountSessionLease lease;
    try {
      lease = _sessionFence.capture();
    } on StateError {
      _emit(_state.copyWith(isLoading: false, isManagerAuthorized: false));
      return;
    }

    final autoCheckOut = _autoCheckOut;
    if (autoCheckOut != null) {
      try {
        await autoCheckOut.runForBusiness(lease: lease, businessId: businessId);
      } on StateError {
        // Ignore transient context errors; status loading still proceeds.
      } catch (_) {}
      if (_disposed || opGen != _generation || !lease.isCurrent) return;
    }

    final now = _clock().toUtc();
    final location =
        await (_db.select(_db.businessLocationCacheRecords)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.businessId.equals(businessId),
            ))
            .getSingleOrNull();
    lease.ensureCurrent();

    final members =
        await (_db.select(_db.businessMembershipCacheRecords)
              ..where(
                (t) =>
                    t.ownerUserId.equals(lease.ownerUserId) &
                    t.businessId.equals(businessId) &
                    t.status.equals('active'),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.joinedAt)]))
            .get();
    lease.ensureCurrent();

    if (_disposed || opGen != _generation) return;

    if (location == null || members.isEmpty) {
      _emit(
        _state.copyWith(
          isLoading: false,
          clearLocation: true,
          isCacheExpired: true,
          isManagerAuthorized: false,
          employees: const [],
          clearSelectedEmployee: true,
          bannerMessage:
              _state.bannerMessage ??
              'لا توجد بيانات كشك محلية بعد. حدّث عند توفر الإنترنت.',
        ),
      );
      return;
    }

    final cacheExpired =
        !location.cacheExpiresAt.isAfter(now) ||
        members.any((m) => !m.cacheExpiresAt.isAfter(now));

    var managerAuthorized = false;
    final currentUser = _readCurrentUser();
    final options = <AttendanceKioskEmployeeOption>[];

    for (final member in members) {
      final roles = _decodeRoles(member.roleCodesJson);
      final isMgr = roles.contains('owner') || roles.contains('manager');
      if (member.userId == lease.ownerUserId && isMgr) {
        managerAuthorized = true;
      }

      final pinStatus = await _pinCredentials.inspectStatus(
        lease: lease,
        businessId: businessId,
        membershipId: member.businessMembershipId,
      );
      lease.ensureCurrent();

      final statusInfo = await _resolveEmployeeAttendanceStatus(
        lease: lease,
        businessId: businessId,
        membershipId: member.businessMembershipId,
        timezone: location.timezone,
        now: now,
      );
      lease.ensureCurrent();

      final displayName =
          AttendanceManagementLocalDataSource.formatMemberDisplayName(
            membershipId: member.businessMembershipId,
            memberUserId: member.userId,
            roles: roles,
            cachedDisplayName: member.displayName,
            cachedUsername: member.username,
            currentUser: currentUser,
          );

      options.add(
        AttendanceKioskEmployeeOption(
          membershipId: member.businessMembershipId,
          userId: member.userId,
          displayName: displayName,
          roleCodes: roles,
          pinStatus: pinStatus,
          kioskStatus: statusInfo.status,
          activeWorkDate: statusInfo.workDate,
          activeAttendanceId: statusInfo.attendanceRecordId,
          syncLabel: statusInfo.syncLabel,
          reviewLabel: statusInfo.reviewLabel,
          hasConflict: statusInfo.hasConflict,
          isManagerOrOwner: isMgr,
          isFlexibleMode: statusInfo.isFlexibleMode,
          hasFullDayLeave: statusInfo.hasFullDayLeave,
          flexibleExpectedCheckOutAt: statusInfo.flexibleExpectedCheckOutAt,
          flexibleReminderSkipped: statusInfo.flexibleReminderSkipped,
        ),
      );
    }

    if (_disposed || opGen != _generation) return;

    final previousSelected = _state.selectedMembershipId;
    final selectedMembershipId =
        previousSelected != null &&
            options.any((e) => e.membershipId == previousSelected)
        ? previousSelected
        : (options.isNotEmpty ? options.first.membershipId : null);
    final restoreProgress = await _historyLocal.fullRestoreProgress(
      lease: lease,
      businessId: businessId,
    );
    if (_disposed || opGen != _generation || !lease.isCurrent) return;

    _emit(
      _state.copyWith(
        isLoading: false,
        locationName: location.name,
        timezone: location.timezone,
        cacheExpiresAt: location.cacheExpiresAt,
        isCacheExpired: cacheExpired,
        isManagerAuthorized: managerAuthorized,
        employees: List<AttendanceKioskEmployeeOption>.unmodifiable(options),
        selectedMembershipId: selectedMembershipId,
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

  List<String> _decodeRoles(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {}
    return const [];
  }

  Future<
    ({
      AttendanceKioskStatus status,
      String? workDate,
      String? attendanceRecordId,
      String syncLabel,
      String reviewLabel,
      bool hasConflict,
      bool isFlexibleMode,
      bool hasFullDayLeave,
      DateTime? flexibleExpectedCheckOutAt,
      bool flexibleReminderSkipped,
    })
  >
  _resolveEmployeeAttendanceStatus({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
    required String timezone,
    required DateTime now,
  }) async {
    final wallTime = tz.TZDateTime.from(now.toUtc(), tz.getLocation(timezone));
    final todayStr = AttendanceWorkCalendar.formatDate(wallTime);
    final openRecords = await _local.findOpenRecords(
      lease: lease,
      membershipId: membershipId,
    );
    final todayRecords = await _local.findForWorkDate(
      lease: lease,
      membershipId: membershipId,
      workDate: todayStr,
    );
    final AttendanceRecord? openRecord = openRecords.isEmpty
        ? null
        : openRecords.first;

    var isFlexibleMode = false;
    var hasFullDayLeave = false;
    try {
      const calendar = AttendanceWorkCalendar();
      final candidateDates = calendar.candidateWorkDates(wallTime);
      AttendanceLocalContext? todayContext;
      final windows = <AttendanceShiftWindow>[];
      for (final date in candidateDates) {
        final ctx = await _contextLocal.loadForWorkDate(
          lease: lease,
          businessId: businessId,
          employeeMembershipId: membershipId,
          workDate: date,
          now: now,
        );
        if (date == todayStr) {
          todayContext = ctx;
        }
        for (final schedule in ctx.schedules) {
          if (schedule.isRestDay) continue;
          final startsAt = schedule.startsAt;
          final endsAt = schedule.endsAt;
          if (startsAt == null || endsAt == null) continue;
          windows.add(
            AttendanceShiftWindow(
              workDate: date,
              startsAt: startsAt,
              endsAt: endsAt,
              endDayOffset: schedule.endDayOffset,
            ),
          );
        }
      }
      if (todayContext != null) {
        hasFullDayLeave = todayContext.leaves.isNotEmpty;
        final matchedWorkDate = calendar.resolveScheduledWorkDate(
          localWallTime: wallTime,
          windows: windows,
        );
        if (matchedWorkDate == null && !todayContext.hasAnyEffectiveSchedule) {
          isFlexibleMode = true;
        }
      }
    } on StateError {
      // Cache missing/expired or ambiguous shifts: keep flexible mode disabled.
      isFlexibleMode = false;
    } on ArgumentError {
      isFlexibleMode = false;
    }

    FlexiblePeriodMetadata? flexibleMeta;
    if (openRecord != null && _preferences != null) {
      flexibleMeta = await _preferences.loadFlexiblePeriodMetadata(
        ownerUserId: lease.ownerUserId,
        businessId: businessId,
        attendanceRecordId: openRecord.id,
      );
    }
    final completedTodayRecords = todayRecords.where(
      (record) => record.checkOutAt != null,
    );
    final AttendanceRecord? completedToday = completedTodayRecords.isEmpty
        ? null
        : completedTodayRecords.first;
    final target = openRecords.length > 1
        ? openRecord
        : openRecord ?? completedToday;
    if (target == null) {
      return (
        status: AttendanceKioskStatus.notStarted,
        workDate: todayStr,
        attendanceRecordId: null,
        syncLabel: 'لا توجد بصمة اليوم',
        reviewLabel: '—',
        hasConflict: false,
        isFlexibleMode: isFlexibleMode,
        hasFullDayLeave: hasFullDayLeave,
        flexibleExpectedCheckOutAt: null,
        flexibleReminderSkipped: false,
      );
    }

    final AttendanceKioskStatus status;
    if (openRecords.length > 1) {
      status = AttendanceKioskStatus.conflict;
    } else if (openRecord != null && openRecord.checkOutReportedAt != null) {
      status =
          openRecord.checkOutApprovalStatus ==
              AttendanceApprovalStatuses.rejected
          ? AttendanceKioskStatus.checkoutRejected
          : AttendanceKioskStatus.checkoutPending;
    } else if (openRecord != null) {
      status = AttendanceKioskStatus.checkedIn;
    } else {
      status = AttendanceKioskStatus.checkedOut;
    }

    final outboxRows =
        await (_db.select(_db.syncOperations)..where(
              (t) =>
                  t.ownerUserId.equals(lease.ownerUserId) &
                  t.entityType.equals('attendance') &
                  t.entityId.equals(target.id),
            ))
            .get();

    final hasConflict =
        outboxRows.any(
          (r) =>
              r.status == SyncOperationStatuses.permanentFailure ||
              r.status == 'blocked',
        ) ||
        status == AttendanceKioskStatus.conflict;

    final String syncLabel;
    if (hasConflict) {
      syncLabel = 'تعارض — يحتاج مراجعة أو تسوية';
    } else if (outboxRows.any((r) => r.attempts > 0)) {
      syncLabel = 'بانتظار إعادة المحاولة للمزامنة';
    } else if (outboxRows.isNotEmpty) {
      syncLabel = 'محفوظ محلياً — بانتظار المزامنة';
    } else if (target.serverAttendanceId != null) {
      syncLabel = 'تم الاستلام في الخادم';
    } else {
      syncLabel = 'محفوظ محلياً';
    }

    final approvalStatus =
        status == AttendanceKioskStatus.checkedOut ||
            status == AttendanceKioskStatus.checkoutPending ||
            status == AttendanceKioskStatus.checkoutRejected
        ? target.checkOutApprovalStatus
        : target.checkInApprovalStatus;
    final reviewLabel = switch (approvalStatus) {
      AttendanceApprovalStatuses.approved => 'معتمد من الإدارة',
      AttendanceApprovalStatuses.rejected => 'مرفوض إدارياً',
      _ =>
        target.requiresReview
            ? 'قيد مراجعة الإدارة (غير موثق تلقائياً)'
            : 'قيد المراجعة',
    };

    return (
      status: status,
      workDate: target.workDate,
      attendanceRecordId: status == AttendanceKioskStatus.checkedIn
          ? target.id
          : null,
      syncLabel: syncLabel,
      reviewLabel: reviewLabel,
      hasConflict: hasConflict,
      isFlexibleMode: isFlexibleMode,
      hasFullDayLeave: hasFullDayLeave,
      flexibleExpectedCheckOutAt: flexibleMeta?.expectedCheckOutAt,
      flexibleReminderSkipped: flexibleMeta?.reminderSkipped ?? false,
    );
  }

  Future<void> checkInWithPin(String pin) async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    if (businessId == null || employee == null) {
      throw StateError('اختر النشاط والموظف أولاً.');
    }

    final lease = _sessionFence.capture();
    await _ensurePinAssignedLocally(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
    );

    await _repository.checkIn(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
      pin: pin,
    );

    await _loadLocalBusinessContext(businessId, _generation);
  }

  Future<void> checkInFlexibleWithPin({
    required String pin,
    DateTime? expectedCheckOutAt,
  }) async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    if (businessId == null || employee == null) {
      throw StateError('اختر النشاط والموظف أولاً.');
    }

    final expectedUtc = expectedCheckOutAt?.toUtc();
    if (expectedUtc != null && !expectedUtc.isAfter(_clock().toUtc())) {
      throw StateError('وقت الانصراف المتوقع يجب أن يكون في المستقبل.');
    }

    final lease = _sessionFence.capture();
    await _ensurePinAssignedLocally(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
    );

    final record = await _repository.checkIn(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
      pin: pin,
      allowFlexible: true,
    );

    if (expectedUtc != null && _preferences != null) {
      await _preferences.saveFlexiblePeriodMetadata(
        ownerUserId: lease.ownerUserId,
        businessId: businessId,
        attendanceRecordId: record.id,
        metadata: FlexiblePeriodMetadata(expectedCheckOutAt: expectedUtc),
      );
    }

    await _loadLocalBusinessContext(businessId, _generation);
  }

  Future<void> extendFlexiblePeriod(DateTime newExpectedCheckOutAt) async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    final attendanceRecordId = employee?.activeAttendanceId;
    if (businessId == null ||
        employee == null ||
        attendanceRecordId == null ||
        employee.kioskStatus != AttendanceKioskStatus.checkedIn) {
      throw StateError('لا يوجد سجل حضور مفتوح لتمديده.');
    }

    final expectedUtc = newExpectedCheckOutAt.toUtc();
    if (!expectedUtc.isAfter(_clock().toUtc())) {
      throw StateError('وقت الانصراف المتوقع يجب أن يكون في المستقبل.');
    }

    final lease = _sessionFence.capture();
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('خدمة التفضيلات المحلية غير متوفرة.');
    }

    await preferences.saveFlexiblePeriodMetadata(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      attendanceRecordId: attendanceRecordId,
      metadata: FlexiblePeriodMetadata(
        expectedCheckOutAt: expectedUtc,
        reminderSkipped: false,
      ),
    );

    await _loadLocalBusinessContext(businessId, _generation);
  }

  Future<void> skipFlexibleReminder() async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    final attendanceRecordId = employee?.activeAttendanceId;
    if (businessId == null ||
        employee == null ||
        attendanceRecordId == null ||
        employee.kioskStatus != AttendanceKioskStatus.checkedIn) {
      throw StateError('لا يوجد سجل حضور مفتوح.');
    }

    final lease = _sessionFence.capture();
    final preferences = _preferences;
    if (preferences == null) return;

    final existing = await preferences.loadFlexiblePeriodMetadata(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      attendanceRecordId: attendanceRecordId,
    );
    await preferences.saveFlexiblePeriodMetadata(
      ownerUserId: lease.ownerUserId,
      businessId: businessId,
      attendanceRecordId: attendanceRecordId,
      metadata: (existing ?? const FlexiblePeriodMetadata()).copyWith(
        reminderSkipped: true,
      ),
    );

    await _loadLocalBusinessContext(businessId, _generation);
  }

  Future<void> checkOutWithPin(String pin) async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    final attendanceRecordId = employee?.activeAttendanceId;
    if (businessId == null ||
        employee == null ||
        attendanceRecordId == null ||
        employee.kioskStatus != AttendanceKioskStatus.checkedIn) {
      throw StateError('لا يوجد سجل حضور مفتوح للانصراف.');
    }

    final lease = _sessionFence.capture();
    await _ensurePinAssignedLocally(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
    );

    await _repository.checkOut(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
      attendanceRecordId: attendanceRecordId,
      pin: pin,
    );

    await _loadLocalBusinessContext(businessId, _generation);
  }

  Future<void> _ensurePinAssignedLocally({
    required AccountSessionLease lease,
    required String businessId,
    required String membershipId,
  }) async {
    final pinStatus = await _pinCredentials.inspectStatus(
      lease: lease,
      businessId: businessId,
      membershipId: membershipId,
    );
    switch (pinStatus.state) {
      case AttendancePinCredentialState.active:
        return;
      case AttendancePinCredentialState.missing:
        throw StateError('لم يعيّن المدير PIN محلياً لهذا الموظف بعد.');
      case AttendancePinCredentialState.locked:
        throw StateError('PIN مقفل مؤقتاً بعد محاولات خاطئة.');
      case AttendancePinCredentialState.clockRollback:
        throw StateError('ساعة الجهاز متراجعة؛ اضبطها قبل التحقق من PIN.');
    }
  }

  Future<void> setSelectedEmployeePin(String pin) async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    if (businessId == null || employee == null) {
      throw StateError('اختر النشاط والموظف أولاً.');
    }

    final lease = _sessionFence.capture();
    await _ensureCanManagePin(lease, employee.membershipId);
    await _pinHelper.setPin(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
      pin: pin,
    );

    await _loadLocalBusinessContext(businessId, _generation);
    _emit(
      _state.copyWith(
        bannerMessage: 'تم تعيين PIN محلياً. سيعمل الكشك دون إنترنت.',
        isBannerError: false,
      ),
    );
  }

  Future<void> _ensureCanManagePin(
    AccountSessionLease lease,
    String membershipId,
  ) async {
    lease.ensureCurrent();
    AttendanceKioskEmployeeOption? target;
    AttendanceKioskEmployeeOption? actor;
    for (final employee in _state.employees) {
      if (employee.membershipId == membershipId) target = employee;
      if (employee.userId == lease.ownerUserId) actor = employee;
    }
    if (target == null || actor == null) {
      throw StateError('تعذر التحقق من صلاحية إدارة PIN.');
    }
    final actorIsOwner = actor.roleCodes.contains('owner');
    final actorIsManager = actor.roleCodes.contains('manager');
    if (!actorIsOwner && !actorIsManager) {
      throw StateError('يلزم أن يكون المستخدم مديراً لإدارة PIN.');
    }
    if (!actorIsOwner && target.isManagerOrOwner) {
      throw StateError('المدير لا يستطيع تغيير PIN لمالك أو مدير آخر.');
    }
  }

  Future<void> revokeSelectedEmployeePin() async {
    final businessId = _state.selectedBusinessId;
    final employee = _state.selectedEmployee;
    if (businessId == null || employee == null) {
      throw StateError('اختر النشاط والموظف أولاً.');
    }

    final lease = _sessionFence.capture();
    await _ensureCanManagePin(lease, employee.membershipId);
    await _pinHelper.revokePin(
      lease: lease,
      businessId: businessId,
      membershipId: employee.membershipId,
    );

    await _loadLocalBusinessContext(businessId, _generation);
    _emit(
      _state.copyWith(
        bannerMessage: 'تم إلغاء الرقم السري لهذا الموظف.',
        isBannerError: false,
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
