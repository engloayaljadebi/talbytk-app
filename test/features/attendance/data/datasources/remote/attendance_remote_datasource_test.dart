import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/attendance/data/datasources/remote/attendance_remote_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import '../local/attendance_local_datasource_test.dart' show makeSession;

void main() {
  const owner = '11111111-1111-4111-8111-111111111111';
  const business = '22222222-2222-4222-8222-222222222222';
  const member = '33333333-3333-4333-8333-333333333333';
  const location = '44444444-4444-4444-8444-444444444444';
  late GeneratedApiClient client;
  late AttendanceRemoteDataSource remote;
  late AccountSessionFence fence;
  late AuthSessionEntity? session;
  late Map<String, dynamic> payload;
  late int hits;
  late int status;
  late RequestOptions captured;
  void Function()? duringRequest;

  Map<String, dynamic> snapshot() => {
    'schema_version': 1, 'complete': true, 'business_id': business,
    'owner_user_id': owner, 'actor_membership_id': member,
    'generated_at': '2026-12-04T05:00:00Z',
    'expires_at': '2026-12-05T05:00:00Z',
    'location': {'id': location, 'business_id': business, 'name': 'Test', 'timezone': 'Asia/Aden'},
    'memberships': [
      {'business_membership_id': member, 'user_id': owner, 'business_id': business,
       'status': 'active', 'joined_at': '2026-12-01T00:00:00Z',
       'attendance_pin_version': 0, 'pin_enrolled': false, 'role_codes': ['manager']},
    ],
    'schedules': [], 'leaves': [],
  };
  Map<String, dynamic> history() => {
    'schema_version': 1, 'complete': true, 'business_id': business,
    'owner_user_id': owner, 'generated_at': '2026-12-04T05:00:00Z',
    'record_count': 0, 'records': [],
    'from_work_date': '2026-12-01', 'to_work_date': '2026-12-04',
  };

  setUp(() {
    session = makeSession(owner);
    fence = AccountSessionFence(() => session);
    client = GeneratedApiClient.create(baseUrl: 'https://attendance.invalid/api/v1');
    client.setAccessToken('fictional-test-token');
    remote = AttendanceRemoteDataSource(client);
    payload = snapshot();
    hits = 0;
    status = 200;
    duringRequest = null;
    // Resolve in-memory after the existing auth revision interceptor. No network.
    client.client.dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        hits++;
        captured = options;
        duringRequest?.call();
        handler.resolve(Response<Object>(
          requestOptions: options, statusCode: status, data: payload,
        ));
      },
    ));
  });
  tearDown(() => client.client.dio.close(force: true));

  Future<Object> readSnapshot() => remote.fetchSnapshot(
    lease: fence.capture(), businessId: business,
  );
  Future<Object> readHistory({String from = '2026-12-01', String to = '2026-12-04'}) =>
      remote.fetchHistory(lease: fence.capture(), businessId: business,
        fromWorkDate: from, toWorkDate: to);

  test('snapshot uses shared authenticated generated client', () async {
    final value = await remote.fetchSnapshot(lease: fence.capture(), businessId: business);
    expect(value.ownerUserId, owner);
    expect(value.memberships.single.businessMembershipId, member);
    expect(captured.path, '/businesses/$business/attendance/snapshot');
    expect(captured.method, 'GET');
    expect(captured.headers['Authorization'], 'Bearer fictional-test-token');
    expect(captured.queryParameters, isEmpty);
  });
  test('history uses exact inclusive date query', () async {
    payload = history();
    final value = await remote.fetchHistory(lease: fence.capture(), businessId: business,
        fromWorkDate: '2026-12-01', toWorkDate: '2026-12-04');
    expect(value.records, isEmpty);
    expect(captured.path, '/businesses/$business/attendance/history');
    expect(captured.queryParameters, {'from_work_date': '2026-12-01', 'to_work_date': '2026-12-04'});
  });
  test('missing token fails before dispatch', () async {
    client.clearAccessToken();
    await expectLater(readSnapshot(), throwsStateError);
    expect(hits, 0);
  });
  test('stale lease fails before dispatch', () async {
    final lease = fence.capture();
    session = makeSession(owner);
    await expectLater(remote.fetchSnapshot(lease: lease, businessId: business), throwsStateError);
    expect(hits, 0);
  });
  test('session changes while response is in flight', () async {
    duringRequest = () => session = makeSession('another-owner');
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('auth revision changes while response is in flight', () async {
    duringRequest = () => client.setAccessToken('fictional-replacement');
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('wrong owner rejected', () async {
    payload['owner_user_id'] = member;
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('wrong business rejected', () async {
    payload['business_id'] = member;
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('incomplete snapshot rejected', () async {
    payload['complete'] = false;
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('missing actor rejected', () async {
    payload['memberships'] = [];
    await expectLater(readSnapshot(), throwsStateError);
  });
  test('invalid business rejected without dispatch', () async {
    await expectLater(remote.fetchSnapshot(lease: fence.capture(), businessId: '../wrong'), throwsArgumentError);
    expect(hits, 0);
  });
  test('invalid range and invalid calendar date rejected without dispatch', () async {
    await expectLater(readHistory(from: '2026-11-01'), throwsArgumentError);
    await expectLater(readHistory(from: '2026-11-31'), throwsArgumentError);
    await expectLater(readHistory(from: '2026-12-05'), throwsArgumentError);
    expect(hits, 0);
  });
  test('history count mismatch rejected', () async {
    payload = history()..['record_count'] = 1;
    await expectLater(readHistory(), throwsStateError);
  });
  test('history range mismatch rejected', () async {
    payload = history()..['from_work_date'] = '2026-12-02';
    await expectLater(readHistory(), throwsStateError);
  });
  test('incomplete history rejected', () async {
    payload = history()..['complete'] = false;
    await expectLater(readHistory(), throwsStateError);
  });
  test('malformed generated DTO response is sanitized', () async {
    payload = {'complete': true};
    await expectLater(readSnapshot(), throwsA(isA<AttendanceReadFailure>()));
  });
  test('non-200 response is not accepted', () async {
    status = 201;
    await expectLater(readSnapshot(), throwsA(isA<AttendanceReadFailure>()));
  });
}
