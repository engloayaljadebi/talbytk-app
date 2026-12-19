import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_history_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_full_restore_coordinator.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import '../datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String _id(int value) =>
    '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}';

void main() {
  final owner = _id(1);
  final business = _id(2);
  final membership = _id(3);
  final location = _id(4);
  final serverRecord1 = _id(11);
  final serverRecord2 = _id(12);
  final now = DateTime.utc(2026, 12, 10, 10);

  late AppDatabase db;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late AttendanceHistoryLocalDataSource local;
  late GeneratedApiClient client;
  late AttendanceRemoteDataSource remote;
  late AttendanceFullRestoreCoordinator coordinator;
  late List<String?> requestedCursors;
  late api.AttendanceRestorePage Function(String? cursor) pageForCursor;
  late bool failSecondPage;

  api.AttendanceHistoryRecord record({
    required String serverRecordId,
    required String workDate,
  }) => api.AttendanceHistoryRecord(
    (v) => v
      ..serverAttendanceId = serverRecordId
      ..businessMembershipId = membership
      ..businessLocationId = location
      ..workDate = workDate
      ..timezoneAtEvent = 'Asia/Aden'
      ..checkInReportedAt = '${workDate}T05:00:00Z'
      ..checkInReceivedAt = '${workDate}T05:00:01Z'
      ..checkInSource = api.AttendanceHistoryRecordCheckInSourceEnum.kiosk
      ..checkInTimeTrusted = true
      ..checkInApprovalStatus =
          api.AttendanceHistoryRecordCheckInApprovalStatusEnum.approved
      ..checkInAt = '${workDate}T05:00:00Z'
      ..checkInApprovedByUserId = owner
      ..checkInApprovedAt = '${workDate}T05:00:01Z'
      ..checkOutTimeTrusted = false
      ..checkOutApprovalStatus =
          api.AttendanceHistoryRecordCheckOutApprovalStatusEnum.pending
      ..recordedByUserId = owner
      ..requiresReview = false
      ..version = 1
      ..createdAt = '${workDate}T05:00:01Z'
      ..updatedAt = '${workDate}T05:00:01Z'
      ..receipts.clear(),
  );

  api.AttendanceRestoreEvent event({
    required int sequence,
    required String eventId,
    required String clientId,
    required String serverRecordId,
    required String workDate,
  }) => api.AttendanceRestoreEvent(
    (v) => v
      ..sequence = sequence
      ..serverEventId = eventId
      ..idempotencyKey = 'attendance:check_in:$clientId'
      ..clientAttendanceId = clientId
      ..businessMembershipId = membership
      ..businessLocationId = location
      ..timezoneAtEvent = 'Asia/Aden'
      ..workDate = workDate
      ..operation = api.AttendanceRestoreEventOperationEnum.checkIn
      ..reportedAt = '${workDate}T05:00:00Z'
      ..source_ = api.AttendanceRestoreEventSource_Enum.kiosk
      ..payloadSha256 =
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
      ..acceptedVersion = 1
      ..acceptedAt = '${workDate}T05:00:01Z'
      ..serverAttendanceIdAtAccept = serverRecordId
      ..attendanceRecordId = serverRecordId,
  );

  api.AttendanceRestorePage page({
    required int sequence,
    required String serverRecordId,
    required String workDate,
    bool hasMore = false,
    String? nextCursor,
  }) {
    final clientId = _id(sequence + 30);
    return api.AttendanceRestorePage(
      (v) => v
        ..schemaVersion = api.AttendanceRestorePageSchemaVersionEnum.number1
        ..complete = true
        ..businessId = business
        ..ownerUserId = owner
        ..generatedAt = '2026-12-10T09:00:00Z'
        ..fromWorkDate = null
        ..toWorkDate = null
        ..pageSize = 100
        ..hasMore = hasMore
        ..nextCursor = nextCursor
        ..events.replace([
          event(
            sequence: sequence,
            eventId: _id(sequence + 50),
            clientId: clientId,
            serverRecordId: serverRecordId,
            workDate: workDate,
          ),
        ])
        ..records.replace([
          record(serverRecordId: serverRecordId, workDate: workDate),
        ]),
    );
  }

  Future<void> seedBusinessCache() async {
    await db
        .into(db.businessLocationCacheRecords)
        .insert(
          BusinessLocationCacheRecordsCompanion.insert(
            ownerUserId: owner,
            businessId: business,
            locationId: location,
            timezone: 'Asia/Aden',
            name: 'Main',
            cacheExpiresAt: now.add(const Duration(days: 1)),
            lastSyncedAt: now,
          ),
        );
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: owner,
            businessMembershipId: membership,
            userId: owner,
            businessId: business,
            status: 'active',
            roleCodesJson: jsonEncode(['owner']),
            joinedAt: now.subtract(const Duration(days: 10)),
            cacheExpiresAt: now.add(const Duration(days: 1)),
            lastSyncedAt: now,
          ),
        );
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    local = AttendanceHistoryLocalDataSource(db, clock: () => now);
    client = GeneratedApiClient.create(
      baseUrl: 'https://restore.invalid/api/v1',
    );
    client.setAccessToken('restore-test-token');
    requestedCursors = [];
    failSecondPage = false;
    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final cursor = options.queryParameters['cursor'] as String?;
          requestedCursors.add(cursor);
          if (cursor == 'cursor-page-2' && failSecondPage) {
            failSecondPage = false;
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
            return;
          }
          final pageData = api.serializers.serializeWith(
            api.AttendanceRestorePage.serializer,
            pageForCursor(cursor),
          );
          handler.resolve(
            Response<Object?>(
              requestOptions: options,
              statusCode: 200,
              data: pageData,
            ),
          );
        },
      ),
    );
    remote = AttendanceRemoteDataSource(client);
    coordinator = AttendanceFullRestoreCoordinator(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  tearDown(() async => db.close());

  test(
    'imports multiple pages atomically and resumes after interruption',
    () async {
      await seedBusinessCache();
      failSecondPage = true;
      pageForCursor = (cursor) {
        if (cursor == null) {
          return page(
            sequence: 1,
            serverRecordId: serverRecord1,
            workDate: '2026-12-08',
            hasMore: true,
            nextCursor: 'cursor-page-2',
          );
        }
        if (cursor == 'cursor-page-2' && failSecondPage) {
          failSecondPage = false;
          throw StateError('simulated interruption');
        }
        return page(
          sequence: 2,
          serverRecordId: serverRecord2,
          workDate: '2026-12-09',
        );
      };

      await expectLater(
        coordinator.restore(
          lease: fence.capture(),
          businessId: business,
          manual: false,
        ),
        throwsA(isA<AttendanceReadFailure>()),
      );

      var progress = await local.fullRestoreProgress(
        lease: fence.capture(),
        businessId: business,
      );
      expect(progress?.status, AttendanceRestoreStatuses.inProgress);
      expect(progress?.nextCursor, 'cursor-page-2');
      expect(progress?.pagesImported, 1);
      expect(await db.select(db.attendanceRestoreEvents).get(), hasLength(1));
      expect(await db.select(db.attendanceRecords).get(), hasLength(1));

      final resumed = await coordinator.restore(
        lease: fence.capture(),
        businessId: business,
        manual: false,
      );
      progress = resumed.progress;
      expect(resumed.processed, isTrue);
      expect(progress?.status, AttendanceRestoreStatuses.completed);
      expect(progress?.pagesImported, 2);
      expect(progress?.eventsImported, 2);
      expect(requestedCursors, [null, 'cursor-page-2', 'cursor-page-2']);

      final replay = await coordinator.restore(
        lease: fence.capture(),
        businessId: business,
        manual: true,
      );
      expect(replay.progress?.status, AttendanceRestoreStatuses.completed);
      expect(replay.progress?.pagesImported, 2);
      expect(replay.progress?.eventsImported, 2);
      expect(await db.select(db.attendanceRestoreEvents).get(), hasLength(2));
      expect(await db.select(db.attendanceRecords).get(), hasLength(2));
      expect(requestedCursors, [
        null,
        'cursor-page-2',
        'cursor-page-2',
        null,
        'cursor-page-2',
      ]);
    },
  );

  test(
    'preserves an unmatched local record alongside restored history',
    () async {
      await seedBusinessCache();
      final localId = _id(80);
      final localCheckIn = DateTime.utc(2026, 12, 8, 6);
      await db
          .into(db.attendanceRecords)
          .insert(
            AttendanceRecordsCompanion.insert(
              id: localId,
              ownerUserId: owner,
              serverAttendanceId: const Value(null),
              businessMembershipId: membership,
              businessLocationId: location,
              timezoneAtEvent: 'Asia/Aden',
              workDate: '2026-12-08',
              checkInReportedAt: Value(localCheckIn),
              checkInAt: Value(localCheckIn),
              checkInSource: 'kiosk',
              checkInTimeTrusted: const Value(true),
              checkInApprovalStatus: const Value(
                AttendanceApprovalStatuses.approved,
              ),
              checkInApprovedByUserId: Value(owner),
              checkInApprovedAt: Value(localCheckIn),
              recordedByUserId: Value(owner),
              requiresReview: const Value(false),
              createdAt: localCheckIn,
              updatedAt: localCheckIn,
            ),
          );
      pageForCursor = (_) => page(
        sequence: 1,
        serverRecordId: serverRecord1,
        workDate: '2026-12-08',
      );

      await coordinator.restore(
        lease: fence.capture(),
        businessId: business,
        manual: true,
      );

      final rows = await db.select(db.attendanceRecords).get();
      expect(rows, hasLength(2));
      final localRecord = rows.singleWhere((row) => row.id == localId);
      final restored = rows.singleWhere(
        (row) =>
            row.id == serverRecord1 && row.serverAttendanceId == serverRecord1,
      );
      expect(localRecord.serverAttendanceId, isNull);
      expect(localRecord.checkInReportedAt?.toUtc(), localCheckIn);
      expect(restored.workDate, '2026-12-08');
      final progress = await local.fullRestoreProgress(
        lease: fence.capture(),
        businessId: business,
      );
      expect(progress?.status, AttendanceRestoreStatuses.completed);
      expect(progress?.pendingRecords, 0);
    },
  );

  test('defers manual restore while attendance outbox is pending', () async {
    await seedBusinessCache();
    await db
        .into(db.attendanceRecords)
        .insert(
          AttendanceRecordsCompanion.insert(
            id: _id(90),
            ownerUserId: owner,
            businessMembershipId: membership,
            businessLocationId: location,
            timezoneAtEvent: 'Asia/Aden',
            workDate: '2026-12-09',
            checkInReportedAt: Value(DateTime.utc(2026, 12, 9, 5)),
            checkInSource: 'kiosk',
            requiresReview: const Value(false),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.syncOperations)
        .insert(
          SyncOperationsCompanion.insert(
            id: 'attendance:check_in:${_id(90)}',
            ownerUserId: Value(owner),
            entityType: 'attendance',
            entityId: _id(90),
            operation: 'check_in',
            payloadJson: '{}',
            createdAt: now,
          ),
        );
    pageForCursor = (_) => throw StateError('must not fetch');

    final result = await coordinator.restore(
      lease: fence.capture(),
      businessId: business,
      manual: true,
    );

    expect(result.deferredForOutbox, isTrue);
    expect(requestedCursors, isEmpty);
    expect(await db.select(db.attendanceRestoreProgressRecords).get(), isEmpty);
  });
}
