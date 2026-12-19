import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_outbox_local_datasource.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_push_remote_datasource.dart';
import 'package:talbytk/features/attendance/data/sync/attendance_push_dispatcher.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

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
  late AttendancePushDispatcher dispatcher;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;
  late List<Map<String, Object?>> requests;
  late int status;
  late bool invalidReceipt, replayed;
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
    dispatcher = AttendancePushDispatcher(
      outbox: AttendanceOutboxLocalDataSource(db),
      client: client,
    );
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
                    'server_event_id': id(checkout ? 8 : 7),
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
  Future<api.AttendanceEventReceipt> send({
    String? key,
    String? scope,
    AccountSessionLease? lease,
  }) => dispatcher.dispatch(
    lease: lease ?? fence.capture(),
    businessId: scope ?? business,
    operationId: key ?? inKey,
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

  test('dispatch commits receipt before returning success', () async {
    final result = await send();
    final saved = await row();
    expect(result.serverAttendanceId, server);
    expect(saved.serverAttendanceId, server);
    expect(saved.checkInReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 5, 1));
    expect(saved.checkInAt?.toUtc(), inTime);
    expect(saved.checkInApprovalStatus, 'approved');
    expect(saved.checkInTimeTrusted, true);
    expect(saved.requiresReview, false);
    expect(await queue(), isEmpty);
    expect(requests.single['idempotency_key'], inKey);
    expect(requests.single.containsKey('pin'), false);
  });
  test('check-in and checkout sent in order with original evidence', () async {
    await checkout();
    await send();
    expect((await queue()).single.id, outKey);
    await send(key: outKey);
    final saved = await row();
    expect(requests.map((r) => r['idempotency_key']).toList(), [inKey, outKey]);
    expect(saved.checkOutReceivedAt?.toUtc(), DateTime.utc(2026, 12, 4, 13, 1));
    expect(saved.version, 1);
    expect(saved.checkOutAt?.toUtc(), outTime);
    expect(saved.checkOutApprovalStatus, 'approved');
    expect(saved.checkOutTimeTrusted, true);
    expect(await queue(), isEmpty);
  });
  test('checkout dependency prevents network dispatch', () async {
    await checkout();
    await expectLater(send(key: outKey), throwsStateError);
    expect(requests, isEmpty);
    expect((await queue()).length, 2);
  });
  test('conflict retains unchanged queue and record', () async {
    final before = await row();
    final pending = await queue();
    status = 409;
    await expectLater(
      send(),
      throwsA(
        isA<AttendancePushFailure>().having((e) => e.statusCode, 'status', 409),
      ),
    );
    expect(await row(), before);
    expect(await queue(), pending);
  });
  test('service unavailable preserves envelope for later replay', () async {
    final pending = await queue();
    status = 503;
    await expectLater(send(), throwsA(isA<AttendancePushFailure>()));
    expect(await queue(), pending);
    status = 200;
    await send();
    expect(requests[0], requests[1]);
    expect(await queue(), isEmpty);
  });
  test('invalid receipt cannot consume pending event', () async {
    final before = await row();
    invalidReceipt = true;
    await expectLater(send(), throwsA(isA<AttendancePushFailure>()));
    expect(await row(), before);
    expect((await queue()).single.id, inKey);
  });
  test('session switch during HTTP keeps original event', () async {
    final before = await row();
    duringRequest = () => session = makeSession(id(9));
    await expectLater(send(), throwsStateError);
    expect(await row(), before);
    expect((await queue()).single.id, inKey);
  });
  test('auth revision switch during HTTP keeps original event', () async {
    final before = await row();
    duringRequest = () => client.setAccessToken('other-fictional-token');
    await expectLater(send(), throwsStateError);
    expect(await row(), before);
    expect((await queue()).single.id, inKey);
  });
  test('local rollback after server acceptance permits exact replay', () async {
    final before = await row();
    final pending = await queue();
    await db.customStatement(
      "CREATE TRIGGER deny_dispatch_ack BEFORE DELETE ON sync_operations WHEN OLD.entity_type = 'attendance' BEGIN SELECT RAISE(ABORT, 'test rollback'); END;",
    );
    await expectLater(send(), throwsA(anything));
    expect(await row(), before);
    expect(await queue(), pending);
    await db.customStatement('DROP TRIGGER deny_dispatch_ack');
    replayed = true;
    final result = await send();
    expect(result.replayed, true);
    expect(requests[0], requests[1]);
    expect(await queue(), isEmpty);
  });
  test('one dispatcher rejects overlapping dispatches', () async {
    gate = Completer<void>();
    started = Completer<void>();
    final first = send();
    await started!.future;
    try {
      await expectLater(send(), throwsStateError);
      expect(requests.length, 1);
    } finally {
      gate!.complete();
      await first;
    }
    expect(await queue(), isEmpty);
  });
  test('wrong business rejected before HTTP', () async {
    await expectLater(send(scope: id(9)), throwsStateError);
    expect(requests, isEmpty);
    expect((await queue()).length, 1);
  });
  test('already consumed event cannot be dispatched again', () async {
    await send();
    await expectLater(send(), throwsStateError);
    expect(requests.length, 1);
    expect(await queue(), isEmpty);
  });
}
