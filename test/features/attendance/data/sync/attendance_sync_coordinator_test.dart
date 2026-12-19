import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_sync_coordinator.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final owner = id(1),
      business = id(2),
      member = id(3),
      location = id(4),
      localId = id(5),
      server = id(6);
  final inKey = 'attendance:check_in:$localId',
      outKey = 'attendance:check_out:$localId';
  final inTime = DateTime.utc(2026, 12, 4, 5),
      outTime = DateTime.utc(2026, 12, 4, 13);
  late AppDatabase db;
  late AttendanceLocalDataSource local;
  late GeneratedApiClient client;
  late AttendanceSyncCoordinator coordinator;
  late DateTime now;
  late int reads;
  late int snapshots;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late List<Map<String, Object?>> requests;
  late int status;
  late bool invalidReceipt, replayed;
  late bool badHistory;
  late bool lostReceipt;
  void Function()? duringRequest;
  Completer<void>? gate, started;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('fictional-test-token');
    now = DateTime.utc(2026, 12, 4, 14);
    reads = 0;
    snapshots = 0;
    coordinator = AttendanceSyncCoordinator(db, client, clock: () => now);
    badHistory = false;
    lostReceipt = false;
    requests = [];
    status = 200;
    invalidReceipt = false;
    replayed = false;
    duringRequest = null;
    gate = null;
    started = null;
    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.method == 'GET') {
            if (options.path.endsWith('/history')) {
              reads++;
              handler.resolve(
                Response<Object>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'schema_version': 1,
                    'complete': !badHistory,
                    'business_id': business,
                    'owner_user_id': owner,
                    'generated_at': '2026-12-04T13:30:00Z',
                    'record_count': lostReceipt ? 1 : 0,
                    'records': [
                      if (lostReceipt)
                        {
                          'server_attendance_id': server,
                          'business_membership_id': member,
                          'business_location_id': location,
                          'work_date': '2026-12-04',
                          'timezone_at_event': 'Asia/Aden',
                          'check_in_reported_at': '2026-12-04T05:00:00Z',
                          'check_in_received_at': '2026-12-04T05:01:00Z',
                          'check_in_at': '2026-12-04T05:00:00Z',
                          'check_in_source': 'kiosk',
                          'check_in_time_trusted': true,
                          'check_in_approval_status': 'approved',
                          'check_in_approved_by_user_id': owner,
                          'check_in_approved_at': '2026-12-04T05:00:00Z',
                          'check_in_approval_reason': null,
                          'check_out_reported_at': null,
                          'check_out_received_at': null,
                          'check_out_at': null,
                          'check_out_source': null,
                          'check_out_time_trusted': false,
                          'check_out_approval_status': 'pending',
                          'check_out_approved_by_user_id': null,
                          'check_out_approved_at': null,
                          'check_out_approval_reason': null,
                          'recorded_by_user_id': owner,
                          'notes': null,
                          'corrected_by_user_id': null,
                          'correction_reason': null,
                          'corrected_at': null,
                          'requires_review': false,
                          'version': 1,
                          'created_at': '2026-12-04T05:01:00Z',
                          'updated_at': '2026-12-04T05:01:00Z',
                          'receipts': [
                            {
                              'server_event_id': id(9),
                              'sequence': 1,
                              'payload_sha256': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
                              'idempotency_key': inKey,
                              'client_attendance_id': localId,
                              'operation': 'check_in',
                              'accepted_version': 1,
                              'accepted_at': '2026-12-04T05:01:00Z',
                            },
                          ],
                        },
                    ],
                    'from_work_date': '2026-12-04',
                    'to_work_date': '2026-12-04',
                  },
                ),
              );
            } else {
              snapshots++;
              handler.resolve(
                Response<Object>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'schema_version': 1,
                    'complete': true,
                    'business_id': business,
                    'owner_user_id': owner,
                    'actor_membership_id': id(8),
                    'generated_at': '2026-12-04T13:30:00Z',
                    'expires_at': '2026-12-05T13:30:00Z',
                    'location': {
                      'id': location,
                      'business_id': business,
                      'name': 'Test',
                      'timezone': 'Asia/Aden',
                    },
                    'memberships': [
                      {
                        'business_membership_id': id(8),
                        'user_id': owner,
                        'business_id': business,
                        'status': 'active',
                        'joined_at': '2026-12-01T00:00:00Z',
                        'attendance_pin_version': 0,
                        'pin_enrolled': false,
                        'role_codes': ['manager'],
                      },
                      {
                        'business_membership_id': member,
                        'user_id': id(7),
                        'business_id': business,
                        'status': 'active',
                        'joined_at': '2026-12-01T00:00:00Z',
                        'attendance_pin_version': 0,
                        'pin_enrolled': false,
                        'role_codes': ['staff'],
                      },
                    ],
                    'schedules': [],
                    'leaves': [],
                  },
                ),
              );
            }
            return;
          }
          final body = Map<String, Object?>.from(options.data as Map);
          requests.add(body);
          started?.complete();
          if (gate != null) await gate!.future;
          duringRequest?.call();
          final checkout = body['operation'] == 'check_out';
          final response = Response<Object>(
            requestOptions: options,
            statusCode: status,
            data: status == 200
                ? <String, Object?>{
                    'idempotency_key': invalidReceipt
                        ? 'wrong'
                        : body['idempotency_key'],
                    'client_attendance_id': localId,
                    'operation': body['operation'],
                    'server_attendance_id': server,
                    'server_event_id': id(checkout ? 10 : 9),
                    'sequence': checkout ? 3 : 1,
                    'payload_sha256': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
                    'accepted_version': checkout ? 3 : 1,
                    'accepted_at': checkout
                        ? '2026-12-04T13:01:00Z'
                        : '2026-12-04T05:01:00Z',
                    'replayed': replayed,
                  }
                : <String, Object?>{'code': 'attendance_conflict'},
          );
          if (status == 200) {
            handler.resolve(response);
          } else {
            handler.reject(
              DioException(
                requestOptions: options,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          }
        },
      ),
    );
    await db
        .into(db.businessMembershipCacheRecords)
        .insert(
          BusinessMembershipCacheRecordsCompanion.insert(
            ownerUserId: owner,
            businessMembershipId: member,
            userId: id(7),
            businessId: business,
            status: 'active',
            roleCodesJson: '["staff"]',
            joinedAt: inTime,
            cacheExpiresAt: outTime.add(const Duration(days: 1)),
            lastSyncedAt: inTime,
          ),
        );
    await local.persistValidatedCheckIn(
      lease: fence.capture(),
      id: localId,
      membershipId: member,
      locationId: location,
      timezone: 'Asia/Aden',
      workDate: '2026-12-04',
      reportedAt: inTime,
    );
  });
  tearDown(() async {
    client.client.dio.close(force: true);
    await db.close();
  });
  Future<AttendanceSyncCycleResult> run({
    int limit = 25,
    bool refresh = false,
  }) => coordinator.run(
    lease: fence.capture(),
    businessId: business,
    fromWorkDate: '2026-12-04',
    toWorkDate: '2026-12-04',
    limit: limit,
    refreshSnapshot: refresh,
  );
  Future<AttendanceRecord> row() => db.select(db.attendanceRecords).getSingle();
  Future<List<SyncOperation>> queue() => db.select(db.syncOperations).get();
  Future<void> checkout() async {
    await local.persistValidatedCheckOut(
      lease: fence.capture(),
      id: localId,
      reportedAt: outTime,
    );
  }

  test('history receipt settles lost response before another push', () async {
    lostReceipt = true;
    final result = await run();
    expect(result.reconciled, 1);
    expect(result.sent, 0);
    expect(requests, isEmpty);
    expect(await queue(), isEmpty);
    expect((await row()).serverAttendanceId, server);
  });
  test('cycle sends check-in then newly eligible checkout', () async {
    await checkout();
    final result = await run();
    expect(result.sent, 2);
    expect(result.failure, isNull);
    expect(requests.map((r) => r['idempotency_key']).toList(), [inKey, outKey]);
    expect(await queue(), isEmpty);
    expect(reads, 2);
    expect((await row()).checkInAt?.toUtc(), inTime);
  });
  test(
    'bounded cycle stops before checkout and resumes on next cycle',
    () async {
      await checkout();
      final first = await run(limit: 1);
      expect(first.sent, 1);
      expect(first.batchLimitReached, true);
      expect((await queue()).single.id, outKey);
      expect((await run()).sent, 1);
      expect(await queue(), isEmpty);
    },
  );
  test('empty queue pulls history without sending', () async {
    await run();
    requests.clear();
    reads = 0;
    final result = await run();
    expect(result.sent, 0);
    expect(reads, 1);
    expect(requests, isEmpty);
  });
  test(
    'temporary failure persists deadline and avoids immediate retry',
    () async {
      status = 503;
      final result = await run();
      expect(result.failure?.reason, 'server_unavailable');
      expect((await queue()).single.attempts, 1);
      expect(requests.length, 1);
      status = 200;
      expect((await run()).sent, 0);
      expect(requests.length, 1);
      now = now.add(const Duration(seconds: 11));
      expect((await run()).sent, 1);
      expect(requests[0], requests[1]);
    },
  );
  test('conflict holds event and stops HTTP batch', () async {
    await checkout();
    status = 409;
    final result = await run(refresh: true);
    expect(result.failure?.reason, 'attendance_conflict');
    expect((await queue()).length, 2);
    expect(requests.length, 1);
    expect(reads, 1);
    expect(snapshots, 0);
  });
  test('bad history fails before dispatch and preserves queue', () async {
    final pending = await queue();
    badHistory = true;
    await expectLater(run(), throwsStateError);
    expect(await queue(), pending);
    expect(requests, isEmpty);
  });
  test('session switch stops cycle without mutating queued event', () async {
    final pending = await queue();
    duringRequest = () => session = makeSession(id(9));
    await expectLater(run(), throwsStateError);
    expect(await queue(), pending);
  });
  test('auth revision switch stops cycle without recording failure', () async {
    final pending = await queue();
    duringRequest = () => client.setAccessToken('replacement');
    await expectLater(run(), throwsStateError);
    expect(await queue(), pending);
  });
  test('overlapping cycles on same instance are denied', () async {
    gate = Completer<void>();
    started = Completer<void>();
    final first = run();
    await started!.future;
    try {
      await expectLater(run(), throwsStateError);
    } finally {
      gate!.complete();
      await first;
    }
    expect(requests.length, 1);
  });
  test('snapshot refresh happens after successful push', () async {
    final result = await run(refresh: true);
    expect(result.sent, 1);
    expect(snapshots, 1);
    expect(
      (await db.select(db.businessMembershipCacheRecords).get()).length,
      2,
    );
    expect(await queue(), isEmpty);
  });
  test('invalid batch limit does not send or read', () async {
    await expectLater(run(limit: 0), throwsArgumentError);
    expect(reads, 0);
    expect(requests, isEmpty);
  });
  test('invalid receipt is held without losing original evidence', () async {
    invalidReceipt = true;
    final before = await row();
    final result = await run();
    expect(result.failure?.reason, 'unverified_success_receipt');
    expect(await row(), before);
    expect((await queue()).single.id, inKey);
  });
}
