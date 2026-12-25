import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_sync_preferences.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final ownerA = _id(1);
  final ownerB = _id(2);
  final businessA = _id(10);
  final businessB = _id(11);
  final memberA = _id(20);
  final memberB = _id(21);
  final locationA = _id(30);
  final localId1 = _id(40);
  final localId2 = _id(41);
  final serverId1 = _id(50);

  late AppDatabase db;
  late AttendanceLocalDataSource local;
  late GeneratedApiClient client;
  late AttendanceSyncCoordinator coordinator;
  late AttendanceAutoSyncDriver driver;
  late AttendanceSyncPreferences syncPreferences;
  late DateTime now;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late int historyCalls;
  late int eventSyncCalls;
  late int httpStatus;
  Completer<void>? requestGate;
  Completer<void>? requestStarted;

  Future<void> seedMembership({
    required String ownerId,
    required String businessId,
    required String membershipId,
  }) async {
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: ownerId,
            businessMembershipId: membershipId,
            userId: ownerId,
            businessId: businessId,
            status: 'active',
            roleCodesJson: jsonEncode(['owner']),
            joinedAt: DateTime.utc(2026, 1, 1),
            cacheExpiresAt: now.add(const Duration(hours: 24)),
            lastSyncedAt: now,
          ),
        );
  }

  Future<void> seedPunch({
    required AccountSessionLease lease,
    required String id,
    required String membershipId,
    required String workDate,
    required DateTime reportedAt,
  }) async {
    await local.persistValidatedCheckIn(
      lease: lease,
      id: id,
      membershipId: membershipId,
      locationId: locationA,
      timezone: 'Asia/Aden',
      workDate: workDate,
      reportedAt: reportedAt,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    now = DateTime.utc(2026, 12, 6, 10, 0);
    session = makeSession(ownerA);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('test-token-a');
    historyCalls = 0;
    eventSyncCalls = 0;
    httpStatus = 200;
    requestGate = null;
    requestStarted = null;

    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (requestStarted != null && !requestStarted!.isCompleted) {
            requestStarted!.complete();
          }
          if (requestGate != null) {
            await requestGate!.future;
          }
          if (httpStatus != 200) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response<Object>(
                  requestOptions: options,
                  statusCode: httpStatus,
                ),
                type: DioExceptionType.badResponse,
              ),
            );
            return;
          }
          if (options.method == 'GET' && options.path.endsWith('/history')) {
            historyCalls++;
            final from = options.queryParameters['from_work_date'] as String;
            final to = options.queryParameters['to_work_date'] as String;
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'schema_version': 1,
                  'complete': true,
                  'business_id': businessA,
                  'owner_user_id': ownerA,
                  'generated_at': '2026-12-06T10:00:00Z',
                  'record_count': 0,
                  'records': <Object>[],
                  'from_work_date': from,
                  'to_work_date': to,
                },
              ),
            );
            return;
          }
          if (options.method == 'POST' && options.path.endsWith('/events')) {
            eventSyncCalls++;
            final body = Map<String, Object?>.from(options.data as Map);
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'idempotency_key': body['idempotency_key'],
                  'client_attendance_id': body['client_attendance_id'],
                  'server_attendance_id': serverId1,
                  'server_event_id': '99999999-9999-4999-8999-999999999999',
                  'sequence': 1,
                  'payload_sha256':
                      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
                  'operation': body['operation'],
                  'accepted_version': 1,
                  'accepted_at': '2026-12-06T10:00:01Z',
                  'replayed': false,
                },
              ),
            );
            return;
          }
          handler.reject(DioException(requestOptions: options));
        },
      ),
    );

    coordinator = AttendanceSyncCoordinator(db, client, clock: () => now);
    syncPreferences = AttendanceSyncPreferences.platform();
    driver = AttendanceAutoSyncDriver(
      database: db,
      sessionFence: fence,
      coordinator: coordinator,
      preferences: syncPreferences,
      clock: () => now,
    );
  });

  tearDown(() async {
    driver.dispose();
    await db.close();
  });

  test('updates and persists the configured sync interval', () async {
    final observedIntervals = <Duration>[];
    driver.addListener(() => observedIntervals.add(driver.syncInterval));

    await driver.setSyncInterval(const Duration(minutes: 30));

    expect(driver.syncInterval, const Duration(minutes: 30));
    expect(
      await syncPreferences.loadSyncInterval(),
      const Duration(minutes: 30),
    );
    expect(observedIntervals, contains(const Duration(minutes: 30)));
  });

  test('persists the latest successful sync under its owning user', () async {
    await seedMembership(
      ownerId: ownerA,
      businessId: businessA,
      membershipId: memberA,
    );
    await seedPunch(
      lease: fence.capture(),
      id: localId1,
      membershipId: memberA,
      workDate: '2026-12-06',
      reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
    );

    await driver.triggerNow(onlyIfDue: false, businessId: businessA);

    expect(driver.state.status, AttendanceAutoSyncStatus.succeeded);
    expect(driver.state.lastSuccessAt, now);
    expect(await syncPreferences.loadLastSuccessAt(ownerA), now);
    expect(await syncPreferences.loadLastSuccessAt(ownerB), isNull);
  });

  test(
    'read-only inspection ignores orders/products, other accounts, and future retry deadlines without mutating rows',
    () async {
      final leaseA = fence.capture();
      await seedMembership(
        ownerId: ownerA,
        businessId: businessA,
        membershipId: memberA,
      );

      // Unrelated entity types belonging to ownerA must be ignored.
      await db
          .into(db.syncOperations)
          .insert(
            SyncOperationsCompanion.insert(
              id: 'order:create:ord-1',
              ownerUserId: Value(ownerA),
              entityType: 'order',
              entityId: 'ord-1',
              operation: 'create',
              payloadJson: '{}',
              createdAt: now,
            ),
          );
      await db
          .into(db.syncOperations)
          .insert(
            SyncOperationsCompanion.insert(
              id: 'product:update:prod-1',
              ownerUserId: Value(ownerA),
              entityType: 'product',
              entityId: 'prod-1',
              operation: 'update',
              payloadJson: '{}',
              createdAt: now,
            ),
          );

      // Attendance belonging to ownerB must be ignored while signed in as ownerA.
      session = makeSession(ownerB);
      final leaseB = fence.capture();
      await seedMembership(
        ownerId: ownerB,
        businessId: businessB,
        membershipId: memberB,
      );
      await seedPunch(
        lease: leaseB,
        id: localId2,
        membershipId: memberB,
        workDate: '2026-12-06',
        reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
      );

      // Switch back to ownerA and insert a future-scheduled retrying attendance operation.
      session = makeSession(ownerA);
      await seedPunch(
        lease: fence.capture(),
        id: localId1,
        membershipId: memberA,
        workDate: '2026-12-06',
        reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
      );
      await (db.update(
        db.syncOperations,
      )..where((t) => t.id.equals('attendance:check_in:$localId1'))).write(
        SyncOperationsCompanion(
          status: const Value(SyncOperationStatuses.retrying),
          attempts: const Value(1),
          nextAttemptAt: Value(now.add(const Duration(seconds: 60))),
        ),
      );

      expect(await driver.hasDuePendingOperations(), isFalse);
      await driver.triggerNow(onlyIfDue: true);
      expect(historyCalls, 0);
      expect(eventSyncCalls, 0);

      // Advance clock past retry deadline -> now due without mutating SyncOperations.
      now = now.add(const Duration(seconds: 61));
      final targets = await driver.inspectDueTargets();
      expect(targets, hasLength(1));
      expect(targets.single.businessId, businessA);
      expect(targets.single.fromWorkDate, '2026-12-06');
      expect(targets.single.toWorkDate, '2026-12-06');
      expect(targets.single.dueOperationCount, 1);

      final rowBefore =
          await (db.select(db.syncOperations)
                ..where((t) => t.id.equals('attendance:check_in:$localId1')))
              .getSingle();
      expect(rowBefore.attempts, 1);
      expect(rowBefore.status, SyncOperationStatuses.retrying);

      expect(leaseA.isCurrent, isFalse);
    },
  );

  test('does not guess businessId when membership cache is absent', () async {
    await seedPunch(
      lease: fence.capture(),
      id: localId1,
      membershipId: memberA,
      workDate: '2026-12-06',
      reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
    );
    expect(await driver.inspectDueTargets(), isEmpty);
    await driver.triggerNow(onlyIfDue: true);
    expect(historyCalls, 0);
    expect(eventSyncCalls, 0);
  });

  test('splits multi-month pending punches into <=31-day windows', () async {
    await seedMembership(
      ownerId: ownerA,
      businessId: businessA,
      membershipId: memberA,
    );
    await seedPunch(
      lease: fence.capture(),
      id: localId1,
      membershipId: memberA,
      workDate: '2026-10-01',
      reportedAt: DateTime.utc(2026, 10, 1, 8, 0),
    );
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: localId1,
      reportedAt: DateTime.utc(2026, 10, 1, 16, 0),
    );
    await seedPunch(
      lease: fence.capture(),
      id: localId2,
      membershipId: memberA,
      workDate: '2026-12-05',
      reportedAt: DateTime.utc(2026, 12, 5, 8, 0),
    );
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: localId2,
      reportedAt: DateTime.utc(2026, 12, 5, 16, 0),
    );
    final targets = await driver.inspectDueTargets();
    expect(targets, hasLength(2));
    expect(targets[0].fromWorkDate, '2026-10-01');
    expect(targets[0].toWorkDate, '2026-10-01');
    expect(targets[1].fromWorkDate, '2026-12-05');
    expect(targets[1].toWorkDate, '2026-12-05');
  });

  test(
    'single-flight coalesces overlapping lifecycle and manual triggers',
    () async {
      await seedMembership(
        ownerId: ownerA,
        businessId: businessA,
        membershipId: memberA,
      );
      await seedPunch(
        lease: fence.capture(),
        id: localId1,
        membershipId: memberA,
        workDate: '2026-12-06',
        reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
      );

      requestStarted = Completer<void>();
      requestGate = Completer<void>();

      final first = driver.triggerNow(onlyIfDue: true);
      await requestStarted!.future;
      final second = driver.triggerNow(onlyIfDue: true);
      driver.onAppResumed();

      requestGate!.complete();
      await Future.wait([first, second]);
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(eventSyncCalls, 1);
      expect(driver.state.status, AttendanceAutoSyncStatus.succeeded);
      expect(driver.state.lastSentCount, 1);
    },
  );

  test('retries after the next periodic or explicit sync trigger', () async {
    await seedMembership(
      ownerId: ownerA,
      businessId: businessA,
      membershipId: memberA,
    );
    await seedPunch(
      lease: fence.capture(),
      id: localId1,
      membershipId: memberA,
      workDate: '2026-12-06',
      reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
    );

    httpStatus = 503;
    await driver.triggerNow(onlyIfDue: true);
    expect(driver.state.status, AttendanceAutoSyncStatus.retryScheduled);
    expect(eventSyncCalls, 0);

    // Move past 10s initial backoff and simulate network recovery.
    httpStatus = 200;
    now = now.add(const Duration(seconds: 15));
    await driver.onPeriodicTick();
    for (var i = 0; i < 80; i++) {
      if (driver.state.status == AttendanceAutoSyncStatus.succeeded) break;
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }

    expect(eventSyncCalls, 1);
    expect(driver.state.status, AttendanceAutoSyncStatus.succeeded);
    expect(await driver.hasDuePendingOperations(), isFalse);
  });

  test('account switch cancels queued work and isolates old queue', () async {
    await seedMembership(
      ownerId: ownerA,
      businessId: businessA,
      membershipId: memberA,
    );
    await seedPunch(
      lease: fence.capture(),
      id: localId1,
      membershipId: memberA,
      workDate: '2026-12-06',
      reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
    );

    session = makeSession(ownerB);
    client.setAccessToken('test-token-b');
    driver.onAccountChangedOrSignedOut();

    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(historyCalls, 0);
    expect(eventSyncCalls, 0);
    expect(driver.state.status, AttendanceAutoSyncStatus.idle);
  });

  test(
    'daily midnight mode skips auto sync on same day and catches up after midnight',
    () async {
      await seedMembership(
        ownerId: ownerA,
        businessId: businessA,
        membershipId: memberA,
      );
      await seedPunch(
        lease: fence.capture(),
        id: localId1,
        membershipId: memberA,
        workDate: '2026-12-06',
        reportedAt: DateTime.utc(2026, 12, 6, 8, 0),
      );

      // Simulate a backup that already succeeded earlier today (Dec 6).
      final todaySuccess = DateTime.utc(2026, 12, 6, 12, 0);
      await syncPreferences.saveLastSuccessAt(ownerA, todaySuccess);
      driver.onSessionRestored();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      now = DateTime.utc(2026, 12, 6, 14, 0);
      driver.onShellOpened();
      driver.onAppResumed();
      driver.onAppBackgrounded();
      await driver.onPeriodicTick();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Still same local calendar day: automatic sync stays local.
      expect(eventSyncCalls, 0);

      // Advance past midnight into the next day: automatic sync catches up.
      now = DateTime.utc(2026, 12, 7, 10, 0);
      await driver.onPeriodicTick();
      expect(eventSyncCalls, 1);
      expect(
        driver.state.status,
        AttendanceAutoSyncStatus.succeeded,
        reason: driver.state.lastFailureReason,
      );
    },
  );
}
