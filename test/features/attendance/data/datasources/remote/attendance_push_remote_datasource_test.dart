import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_push_remote_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk_api/talbytk_api.dart' as api;

import '../local/attendance_local_datasource_test.dart' show makeSession;

void main() {
  const owner = '11111111-1111-4111-8111-111111111111';
  const business = '22222222-2222-4222-8222-222222222222';
  const member = '33333333-3333-4333-8333-333333333333';
  const location = '44444444-4444-4444-8444-444444444444';
  const id = '55555555-5555-4555-8555-555555555555';
  const server = '66666666-6666-4666-8666-666666666666';
  late GeneratedApiClient client;
  late AttendancePushRemoteDataSource remote;
  late AccountSessionFence fence;
  late AuthSessionEntity? session;
  late Map<String, Object?> event;
  late Map<String, Object?> receipt;
  late RequestOptions captured;
  late int hits;
  late int status;
  void Function()? duringRequest;

  setUp(() {
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(
      baseUrl: 'https://attendance.invalid/api/v1',
    );
    client.setAccessToken('fictional-test-token');
    remote = AttendancePushRemoteDataSource(client);
    event = {
      'schema_version': 1,
      'idempotency_key': 'attendance:check_in:$id',
      'client_attendance_id': id,
      'business_membership_id': member,
      'business_location_id': location,
      'timezone_at_event': 'Asia/Aden',
      'work_date': '2026-12-04',
      'operation': 'check_in',
      'reported_at': '2026-12-04T05:00:00.000Z',
      'source': 'kiosk',
    };
    receipt = {
      'idempotency_key': 'attendance:check_in:$id',
      'client_attendance_id': id,
      'operation': 'check_in',
      'server_attendance_id': server,
      'server_event_id': '77777777-7777-4777-8777-777777777777',
      'sequence': 1,
      'payload_sha256':
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      'accepted_version': 1,
      'accepted_at': '2026-12-04T05:01:00Z',
      'replayed': false,
    };
    hits = 0;
    status = 200;
    duringRequest = null;
    client.client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          hits++;
          captured = options;
          duringRequest?.call();
          final response = Response<Object>(
            requestOptions: options,
            statusCode: status,
            data: receipt,
          );
          if (status != 200) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
  });
  tearDown(() => client.client.dio.close(force: true));

  Future<Object> send({String? expected}) => remote.sendEvent(
    lease: fence.capture(),
    businessId: business,
    payload: event,
    expectedServerAttendanceId: expected,
  );
  void checkout() {
    event['operation'] = 'check_out';
    event['idempotency_key'] = 'attendance:check_out:$id';
    receipt['operation'] = 'check_out';
    receipt['idempotency_key'] = 'attendance:check_out:$id';
    receipt['accepted_version'] = 4;
    receipt['sequence'] = 2;
  }

  final invalidReceipt = isA<AttendancePushFailure>().having(
    (e) => e.code,
    'code',
    'invalid_receipt',
  );

  test('check-in sends exact original envelope with shared auth', () async {
    final result = await remote.sendEvent(
      lease: fence.capture(),
      businessId: business,
      payload: event,
    );
    expect(result.serverAttendanceId, server);
    expect(result.acceptedVersion, 1);
    expect(captured.path, '/businesses/$business/attendance/events');
    expect(captured.method, 'POST');
    expect(captured.headers['Authorization'], 'Bearer fictional-test-token');
    expect(captured.queryParameters, isEmpty);
    expect(captured.data, event);
  });
  test('checkout supports server version above two', () async {
    checkout();
    final result = await remote.sendEvent(
      lease: fence.capture(),
      businessId: business,
      payload: event,
      expectedServerAttendanceId: server,
    );
    expect(result.acceptedVersion, 4);
    expect(captured.data, event);
  });
  test('replayed receipt preserves idempotency key and server id', () async {
    receipt['replayed'] = true;
    final result = await remote.sendEvent(
      lease: fence.capture(),
      businessId: business,
      payload: event,
    );
    expect(result.replayed, isTrue);
    expect(result.idempotencyKey, event['idempotency_key']);
  });
  test(
    'event receipt accepts an unprojected check-in and device clock skew',
    () async {
      receipt['server_attendance_id'] = null;
      receipt['accepted_at'] = '2026-12-04T04:59:00Z';
      final result = await remote.sendEvent(
        lease: fence.capture(),
        businessId: business,
        payload: event,
      );
      expect(result.serverAttendanceId, isNull);
    },
  );
  test(
    'event receipt accepts an unlinked checkout without a record id',
    () async {
      checkout();
      receipt['server_attendance_id'] = null;

      final result = await remote.sendEvent(
        lease: fence.capture(),
        businessId: business,
        payload: event,
      );

      expect(
        result.operation,
        api.AttendanceEventReceiptOperationEnum.checkOut,
      );
      expect(result.serverAttendanceId, isNull);
    },
  );
  test('unknown field including PIN rejected before dispatch', () async {
    event['pin'] = '0123';
    await expectLater(send(), throwsArgumentError);
    expect(hits, 0);
  });
  test('legacy review field and noninteger schema rejected', () async {
    event['requires_review'] = true;
    await expectLater(send(), throwsArgumentError);
    event.remove('requires_review');
    event['schema_version'] = 1.0;
    await expectLater(send(), throwsArgumentError);
    expect(hits, 0);
  });
  test('bad key and operation rejected', () async {
    event['idempotency_key'] = 'bad';
    await expectLater(send(), throwsArgumentError);
    expect(hits, 0);
  });
  test('invalid date and subsecond evidence rejected', () async {
    event['work_date'] = '2026-11-31';
    await expectLater(send(), throwsArgumentError);
    event['work_date'] = '2026-12-04';
    event['reported_at'] = '2026-12-04T05:00:00.001Z';
    await expectLater(send(), throwsArgumentError);
    expect(hits, 0);
  });
  test('invalid business identifier rejected', () async {
    await expectLater(
      remote.sendEvent(
        lease: fence.capture(),
        businessId: '../wrong',
        payload: event,
      ),
      throwsArgumentError,
    );
    expect(hits, 0);
  });
  test('missing token rejected before dispatch', () async {
    client.clearAccessToken();
    await expectLater(send(), throwsStateError);
    expect(hits, 0);
  });
  test('stale lease rejected before dispatch', () async {
    final lease = fence.capture();
    session = makeSession(owner);
    await expectLater(
      remote.sendEvent(lease: lease, businessId: business, payload: event),
      throwsStateError,
    );
    expect(hits, 0);
  });
  test('session changed during request rejects receipt', () async {
    duringRequest = () => session = makeSession(owner);
    await expectLater(send(), throwsStateError);
  });
  test('auth revision changed during request rejects receipt', () async {
    duringRequest = () => client.setAccessToken('replacement');
    await expectLater(send(), throwsStateError);
  });
  test('wrong receipt key rejected', () async {
    receipt['idempotency_key'] = 'wrong';
    await expectLater(send(), throwsA(invalidReceipt));
  });
  test('wrong client id and operation rejected', () async {
    receipt['client_attendance_id'] = member;
    await expectLater(send(), throwsA(invalidReceipt));
    receipt['client_attendance_id'] = id;
    receipt['operation'] = 'check_out';
    await expectLater(send(), throwsA(invalidReceipt));
  });
  test('wrong linked server id rejected', () async {
    checkout();
    await expectLater(send(expected: member), throwsA(invalidReceipt));
  });
  test('unlinked checkout cannot replace an expected linked record', () async {
    checkout();
    receipt['server_attendance_id'] = null;
    await expectLater(send(expected: server), throwsA(invalidReceipt));
  });
  test('invalid accepted version and time rejected', () async {
    receipt['accepted_version'] = 0;
    await expectLater(send(), throwsA(invalidReceipt));
    receipt['accepted_version'] = 1;
    receipt['accepted_at'] = 'invalid';
    await expectLater(send(), throwsA(invalidReceipt));
  });
  test('malformed DTO is sanitized', () async {
    receipt = {'unexpected': 'secret-test-data'};
    await expectLater(
      send(),
      throwsA(
        isA<AttendancePushFailure>().having(
          (e) => e.toString(),
          'message',
          isNot(contains('secret-test-data')),
        ),
      ),
    );
  });
  test('conflict preserves only recognized code', () async {
    status = 409;
    receipt = {
      'code': 'check_in_dependency_required',
      'message': 'private-test-body',
    };
    await expectLater(
      send(),
      throwsA(
        isA<AttendancePushFailure>()
            .having((e) => e.statusCode, 'status', 409)
            .having((e) => e.code, 'code', 'check_in_dependency_required')
            .having(
              (e) => e.toString(),
              'message',
              isNot(contains('private-test-body')),
            ),
      ),
    );
  });
  test('429 and 503 never accepted and unknown code discarded', () async {
    for (final value in [429, 503]) {
      status = value;
      receipt = {'code': 'unknown-private-value'};
      await expectLater(
        send(),
        throwsA(
          isA<AttendancePushFailure>()
              .having((e) => e.statusCode, 'status', value)
              .having((e) => e.code, 'code', isNull),
        ),
      );
    }
  });
}
