/*
|--------------------------------------------------------------------------
| Auth Repository Implementation
|--------------------------------------------------------------------------
|
| ينسق بين Laravel وToken Storage وVerified Session Storage.
| Domain يبقى معزولًا عن Dio/OpenAPI والتخزين المحلي.
|
| قواعد مهمة:
| - وجود Token محلي لا يكفي لإثبات صلاحية الجلسة.
| - نجاح /me يحدّث آخر Verified Session.
| - Offline fallback مسموح فقط للأخطاء المؤقتة المحددة.
| - 401 يلغي الجلسة المحلية، و403 يلغي الـVerified Session لمنع bypass Offline.
|
*/

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/registration_validation_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_session_storage.dart';
import '../datasources/local/auth_token_storage.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../mappers/auth_mapper.dart';

/// تنفيذ مستودع المصادقة وتنسيق مصادرها داخل Data Layer.
final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
    required this._verifiedSessionStorage,
    void Function(String message)? restoreFailureLogger,
  }) {
    _restoreFailureLogger = restoreFailureLogger;
  }

  final VerifiedAuthSessionStorage _verifiedSessionStorage;
  final AuthRemoteDataSource _remoteDataSource;
  final AuthTokenStorage _tokenStorage;
  late final void Function(String message)? _restoreFailureLogger;

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async {
    final remoteSession = await _remoteDataSource.login(
      login: login,
      password: password,
      deviceName: deviceName,
    );

    return _saveAuthenticatedSession(
      sessionFactory: () => remoteSession.toDomain(),
      accessToken: remoteSession.accessToken,
    );
  }

  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() {
    return _remoteDataSource.fetchRegistrationCategories();
  }

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async {
    try {
      final remoteSession = await _remoteDataSource.registerFromMobile(payload);

      return await _saveAuthenticatedSession(
        sessionFactory: () => remoteSession.toDomain(),
        accessToken: remoteSession.accessToken,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode != 422) {
        rethrow;
      }

      final responseBody = error.response?.data;

      if (responseBody is! Map) {
        rethrow;
      }

      final errors = responseBody['errors'];

      if (errors is! Map) {
        rethrow;
      }

      final fieldErrors = <String, String>{};

      for (final entry in errors.entries) {
        if (entry.key is! String) {
          continue;
        }

        final key = entry.key as String;
        final value = entry.value;

        if (value is String && value.trim().isNotEmpty) {
          fieldErrors[key] = value;
        } else if (value is List) {
          for (final message in value) {
            if (message is String && message.trim().isNotEmpty) {
              fieldErrors[key] = message;
              break;
            }
          }
        }
      }

      if (fieldErrors.isEmpty) {
        rethrow;
      }

      throw RegistrationValidationException(fieldErrors);
    }
  }

  /// Shared by login and registration. Keeps secure storage behavior identical.
  Future<AuthSessionEntity> _saveAuthenticatedSession({
    required AuthSessionEntity Function() sessionFactory,
    required String accessToken,
  }) async {
    try {
      final session = sessionFactory();

      await _tokenStorage.saveAccessToken(accessToken);
      await _verifiedSessionStorage.saveVerifiedSession(session);

      return session;
    } catch (error, stackTrace) {
      await _bestEffortCleanupAfterFailedLogin();
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// يقرأ الجلسة المحلية الموثقة مسبقًا ويطبق Access Token دون اتصال بالشبكة.
  ///
  /// يعيد null إذا لم يوجد Access Token أو لم توجد جلسة موثقة محفوظة.
  Future<AuthSessionEntity?> readCachedSession() async {
    final String? accessToken = await _tokenStorage.readAccessToken();
    if (accessToken == null) {
      return null;
    }

    final AuthSessionEntity? cachedSession = await _verifiedSessionStorage
        .readVerifiedSession();
    if (cachedSession == null) {
      return null;
    }

    _remoteDataSource.setAccessToken(accessToken);
    return cachedSession;
  }

  @override
  Future<AuthSessionEntity?> restoreSession() async {
    late final String? accessToken;
    try {
      accessToken = await _tokenStorage.readAccessToken();
    } catch (error) {
      _logRestoreFailure('token-read', error);
      rethrow;
    }

    if (accessToken == null) {
      return null;
    }

    try {
      _remoteDataSource.setAccessToken(accessToken);
    } catch (error) {
      _logRestoreFailure('auth-me-request', error);
      rethrow;
    }

    var failureStage = 'auth-me-request';
    try {
      final user = await _remoteDataSource.me();

      final AuthSessionEntity session = AuthSessionEntity(
        user: user.toDomain(),
      );

      failureStage = 'verified-session-save';
      await _verifiedSessionStorage.saveVerifiedSession(session);

      return session;
    } on DioException catch (error) {
      _logRestoreFailure(failureStage, error);

      if (error.response?.statusCode == 401) {
        // Invalid token is definitive: never fall back to a cached session.
        await _clearLocalSession();

        return null;
      }

      if (error.response?.statusCode == 403) {
        // /auth/me is protected by active.user. Drop the verified snapshot so
        // a later offline restart cannot reuse a session rejected by Laravel.
        // Keep the token so a future online retry can succeed after reactivation.
        await _verifiedSessionStorage.deleteVerifiedSession();

        rethrow;
      }

      if (_canRestoreFromVerifiedCache(error)) {
        final AuthSessionEntity? cachedSession = await _verifiedSessionStorage
            .readVerifiedSession();

        if (cachedSession != null) {
          return cachedSession;
        }
      }

      rethrow;
    } catch (error) {
      _logRestoreFailure(failureStage, error);
      rethrow;
    }
  }

  void _logRestoreFailure(String stage, Object error) {
    final logger = _restoreFailureLogger ?? _debugPrintRestoreFailure;

    if (error is DioException) {
      logger(
        'Auth session restore failed: stage=$stage '
        'exceptionType=${error.runtimeType} dioType=${error.type.name} '
        'httpStatus=${error.response?.statusCode ?? 'none'} '
        'apiCode=${_safeApiErrorCode(error)} '
        'message="${_safeApiErrorMessage(error)}".',
      );
      return;
    }

    logger(
      'Auth session restore failed: stage=$stage '
      'exceptionType=${error.runtimeType}.',
    );
  }

  String _safeApiErrorCode(DioException error) {
    final Object? responseData = error.response?.data;
    if (responseData is! Map) {
      return 'none';
    }

    final Object? code = responseData['code'];
    if (code is String && RegExp(r'^[A-Z][A-Z0-9_]{0,63}$').hasMatch(code)) {
      return code;
    }

    return code == null ? 'none' : 'omitted';
  }

  String _safeApiErrorMessage(DioException error) {
    final Object? responseData = error.response?.data;
    if (responseData is Map && responseData['message'] is String) {
      final String message = (responseData['message'] as String).trim();
      const safeApiMessages = <String>{
        'غير مصرح.',
        'هذا الحساب غير نشط.',
        'Unauthenticated.',
      };

      return safeApiMessages.contains(message)
          ? message
          : 'API message omitted';
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out',
      DioExceptionType.sendTimeout => 'Request send timed out',
      DioExceptionType.receiveTimeout => 'Response receive timed out',
      DioExceptionType.connectionError => 'Connection failed',
      DioExceptionType.badResponse => 'HTTP response rejected',
      DioExceptionType.cancel => 'Request cancelled',
      DioExceptionType.badCertificate => 'TLS certificate rejected',
      DioExceptionType.transformTimeout => 'Response transform timed out',
      DioExceptionType.unknown => 'Unclassified transport error',
    };
  }

  void _debugPrintRestoreFailure(String message) {
    debugPrint(message);
  }

  @override
  Future<AuthUserEntity> getCurrentUser() async {
    final user = await _remoteDataSource.me();

    final AuthUserEntity domainUser = user.toDomain();

    // A successful /me is a fresh server verification.
    await _verifiedSessionStorage.saveVerifiedSession(
      AuthSessionEntity(user: domainUser),
    );

    return domainUser;
  }

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async {
    final user = await _remoteDataSource.updateProfile(
      username: username,
      displayName: displayName,
    );

    final AuthUserEntity domainUser = user.toDomain();

    await _verifiedSessionStorage.saveVerifiedSession(
      AuthSessionEntity(user: domainUser),
    );

    return domainUser;
  }

  @override
  Future<void> logout() async {
    final remote = _remoteDataSource;
    if (remote is AuthRemoteDataSourceImpl) {
      String? tokenToRevoke;
      try {
        tokenToRevoke = await _tokenStorage.readAccessToken();
      } catch (_) {
        tokenToRevoke = null;
      }

      // Clear local session IMMEDIATELY so slow/offline networks never keep
      // the user authenticated or allow a new account's token to be revoked.
      await _clearLocalSession();

      if (tokenToRevoke != null && tokenToRevoke.trim().isNotEmpty) {
        await remote.revokeToken(tokenToRevoke);
      }

      return;
    }

    try {
      await remote.logout();
    } finally {
      // Local logout must complete even when the remote revoke fails.
      await _clearLocalSession();
    }
  }

  /// يسمح بالـoffline fallback فقط للأخطاء المؤقتة أو غير الحاسمة.
  bool _canRestoreFromVerifiedCache(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;

      case DioExceptionType.unknown:
        return error.error is SocketException;

      case DioExceptionType.badResponse:
        final int? statusCode = error.response?.statusCode;

        if (statusCode == null) {
          return false;
        }

        return statusCode == 408 ||
            statusCode == 429 ||
            (statusCode >= 500 && statusCode < 600);

      default:
        return false;
    }
  }

  Future<void> _clearLocalSession() async {
    _remoteDataSource.clearAccessToken();

    try {
      await _tokenStorage.deleteAccessToken();
    } finally {
      // Do not leave a verified snapshot if token cleanup partially fails.
      await _verifiedSessionStorage.deleteVerifiedSession();
    }
  }

  /// ينظف آثار Login المحلي والخادمي قدر الإمكان دون إخفاء الخطأ الأصلي.
  Future<void> _bestEffortCleanupAfterFailedLogin() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // Best effort: cleanup failures must not replace the original login error.
    } finally {
      _remoteDataSource.clearAccessToken();
    }

    try {
      await _tokenStorage.deleteAccessToken();
    } catch (_) {
      // Best effort.
    }

    try {
      await _verifiedSessionStorage.deleteVerifiedSession();
    } catch (_) {
      // Best effort.
    }
  }
}
