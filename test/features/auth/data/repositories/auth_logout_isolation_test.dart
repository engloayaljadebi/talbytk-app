import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_session_storage.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/data/datasources/remote/auth_remote_datasource.dart';
import 'package:talbytk/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';

class _InMemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<bool> containsKey({required String key}) async =>
      _values.containsKey(key);

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }
}

class _LogoutCaptureAdapter implements HttpClientAdapter {
  _LogoutCaptureAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);
}

void main() {
  test('logout clears local session immediately and revokes only captured token A even if B signs in', () async {
    final store = _InMemorySecureStore();
    final tokenStorage = AuthTokenStorageImpl(store);
    final sessionStorage = VerifiedAuthSessionStorageImpl(store);

    await tokenStorage.saveAccessToken('token-a');
    await sessionStorage.saveVerifiedSession(
      const AuthSessionEntity(
        user: AuthUserEntity(
          id: 'user-a',
          username: 'usera',
          displayName: 'User A',
          status: 'active',
          lastLoginAt: null,
          contacts: <AuthContactEntity>[],
        ),
      ),
    );

    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));
    apiClient.setAccessToken('token-a');

    final requestStarted = Completer<void>();
    final logoutGate = Completer<void>();
    String? sentAuthHeader;
    String? storedTokenDuringLogoutRequest;
    String? storedSessionDuringLogoutRequest;

    apiClient.client.dio.httpClientAdapter = _LogoutCaptureAdapter((options) async {
      sentAuthHeader = options.headers['Authorization'] as String?;
      storedTokenDuringLogoutRequest = await tokenStorage.readAccessToken();
      storedSessionDuringLogoutRequest = await store.read(
        key: 'talbytk.auth.verified_session',
      );
      if (!requestStarted.isCompleted) {
        requestStarted.complete();
      }
      await logoutGate.future;
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'message': 'ok'}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    });

    final repo = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSourceImpl(apiClient),
      tokenStorage: tokenStorage,
      verifiedSessionStorage: sessionStorage,
    );

    final logoutFuture = repo.logout();
    await requestStarted.future;

    // Local session MUST already be cleared before remote /auth/logout returns!
    expect(storedTokenDuringLogoutRequest, isNull);
    expect(storedSessionDuringLogoutRequest, isNull);
    expect(sentAuthHeader, 'Bearer token-a');

    // Simulate Account B signing in while Account A's logout is still in flight.
    apiClient.setAccessToken('token-b');
    await tokenStorage.saveAccessToken('token-b');

    logoutGate.complete();
    await logoutFuture;

    // Account B's token must remain completely untouched.
    expect(await tokenStorage.readAccessToken(), 'token-b');
    expect(sentAuthHeader, 'Bearer token-a');
  });
}
