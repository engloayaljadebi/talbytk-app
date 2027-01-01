/*
|--------------------------------------------------------------------------
| Auth Controller
|--------------------------------------------------------------------------
|
| محتويات الملف:
| - إدارة حالة المصادقة داخل واجهة التطبيق.
| - استعادة الجلسة عند تشغيل التطبيق.
| - تنفيذ تسجيل الدخول.
| - تنفيذ تسجيل الخروج.
| - تحويل نجاح أو فشل العمليات إلى AuthState مناسب للواجهة.
|
| قواعد التصميم:
| - Controller لا يعرف Dio أو Laravel أو Secure Storage.
| - يتعامل فقط مع AuthUseCase.
| - Access Token لا يصل إلى Presentation.
|
*/

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/registration_validation_exception.dart';
import '../../domain/usecases/auth_usecase.dart';
import '../states/auth_state.dart';

/// يدير حالة المصادقة التي تعتمد عليها واجهة التطبيق.
final class AuthController extends ChangeNotifier {
  AuthController(
    this._useCase, {
    bool autoRestore = true,
    void Function(String message)? restoreFailureLogger,
    Future<AuthSessionEntity?> Function()? readCachedSession,
    Future<void> Function(String userId)? onClearUserCache,
  }) {
    _restoreFailureLogger = restoreFailureLogger;
    _readCachedSession = readCachedSession;
    _onClearUserCache = onClearUserCache;
    if (autoRestore) {
      restoreSession();
    }
  }

  final AuthUseCase _useCase;
  late final void Function(String message)? _restoreFailureLogger;
  late final Future<AuthSessionEntity?> Function()? _readCachedSession;
  late final Future<void> Function(String userId)? _onClearUserCache;
  Future<void>? _expiredSessionCleanup;
  int _sessionEpoch = 0;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _sessionEpoch++;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void handleSessionExpired(Future<void> Function() clearSavedSession) {
    if (!state.isAuthenticated || state.isRegistering) {
      return;
    }

    _sessionEpoch++;
    _expiredSessionCleanup = _clearExpiredSession(clearSavedSession);
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      clearSession: true,
      errorMessage: 'انتهت جلستك. سجّل الدخول للمتابعة.',
    );
    _safeNotifyListeners();
  }

  Future<void> _clearExpiredSession(
    Future<void> Function() clearSavedSession,
  ) async {
    try {
      await clearSavedSession();
    } catch (_) {
      debugPrint('Failed to clear the expired session from secure storage.');
    }
  }

  /// الحالة الحالية للمصادقة.
  AuthState state = const AuthState();

  /// يحاول استعادة الجلسة المحفوظة عند تشغيل التطبيق.
  ///
  /// عندما تتوفر جلسة موثقة محليًا و[allowOptimisticCache] مفعّل،
  /// يدخل المستخدم فورًا ثم يُعيد التحقق من الخادم في الخلفية.
  Future<void> restoreSession({bool allowOptimisticCache = true}) async {
    final epoch = ++_sessionEpoch;
    state = state.copyWith(
      status: AuthStatus.restoring,
      clearErrorMessage: true,
    );
    _safeNotifyListeners();

    try {
      final cleanup = _expiredSessionCleanup;
      if (cleanup != null) {
        await cleanup;
      }

      if (_disposed || epoch != _sessionEpoch) {
        return;
      }

      if (allowOptimisticCache) {
        final cachedSession = await _tryReadCachedSession();
        if (_disposed || epoch != _sessionEpoch) {
          return;
        }
        if (cachedSession != null) {
          state = state.copyWith(
            status: AuthStatus.authenticated,
            session: cachedSession,
            clearErrorMessage: true,
          );
          _safeNotifyListeners();
          unawaited(_revalidateSessionInBackground(epoch));
          return;
        }
      }

      final session = await _useCase.restoreSession();

      if (_disposed || epoch != _sessionEpoch) {
        return;
      }

      if (session == null) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearSession: true,
          clearErrorMessage: true,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          clearErrorMessage: true,
        );
      }
    } catch (error, stackTrace) {
      if (_disposed || epoch != _sessionEpoch) {
        return;
      }
      _logRestoreFailure(error, stackTrace);

      /*
       * لا نحول خطأ استعادة الجلسة مباشرة إلى unauthenticated.
       *
       * قد يكون Access Token ما زال صالحًا، لكن الجهاز بلا إنترنت.
       * لذلك نحافظ على حالة failure حتى تستطيع الواجهة عرض إعادة المحاولة.
       */
      state = state.copyWith(
        status: AuthStatus.failure,
        clearSession: true,
        errorMessage: 'تعذر التحقق من جلسة المستخدم. حاول مرة أخرى.',
      );
    }

    _safeNotifyListeners();
  }

  Future<AuthSessionEntity?> _tryReadCachedSession() async {
    final readCachedSession = _readCachedSession;
    if (readCachedSession == null) {
      return null;
    }

    try {
      return await readCachedSession();
    } catch (error, stackTrace) {
      _logRestoreFailure(error, stackTrace);
      return null;
    }
  }

  Future<void> _revalidateSessionInBackground(int epoch) async {
    try {
      final session = await _useCase.restoreSession();

      if (_disposed || epoch != _sessionEpoch || !state.isAuthenticated) {
        return;
      }

      if (session == null) {
        // Invalid/expired token confirmed by server (401).
        _sessionEpoch++;
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearSession: true,
          errorMessage: 'انتهت جلستك. سجّل الدخول للمتابعة.',
        );
        _safeNotifyListeners();
        return;
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        session: session,
        clearErrorMessage: true,
      );
      _safeNotifyListeners();
    } catch (error, stackTrace) {
      if (_disposed || epoch != _sessionEpoch || !state.isAuthenticated) {
        return;
      }
      _logRestoreFailure(error, stackTrace);

      // Permanent server rejection (e.g. 403 inactive account) where
      // repository already dropped the verified snapshot and rethrew.
      _sessionEpoch++;
      state = state.copyWith(
        status: AuthStatus.failure,
        clearSession: true,
        errorMessage: 'تعذر التحقق من جلسة المستخدم. حاول مرة أخرى.',
      );
      _safeNotifyListeners();
    }
  }

  void _logRestoreFailure(Object error, StackTrace stackTrace) {
    final logger = _restoreFailureLogger ?? _debugPrintRestoreFailure;
    logger(
      'Auth session restore failed in controller: '
      'exceptionType=${error.runtimeType}.',
    );
    if (kDebugMode) {
      debugPrint('Auth session restore stack trace:\n$stackTrace');
    }
  }

  void _debugPrintRestoreFailure(String message) {
    debugPrint(message);
  }

  /// يسجل دخول المستخدم.
  Future<bool> login({
    required String login,
    required String password,
    required String deviceName,
  }) async {
    final epoch = ++_sessionEpoch;
    state = state.copyWith(
      status: AuthStatus.authenticating,
      clearSession: true,
      clearErrorMessage: true,
    );
    _safeNotifyListeners();

    try {
      final cleanup = _expiredSessionCleanup;
      if (cleanup != null) {
        await cleanup;
      }
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }
      final session = await _useCase.login(
        login: login,
        password: password,
        deviceName: deviceName,
      );
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        session: session,
        clearErrorMessage: true,
      );

      _safeNotifyListeners();

      return true;
    } catch (_) {
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }
      state = state.copyWith(
        status: AuthStatus.failure,
        clearSession: true,
        errorMessage: 'تعذر تسجيل الدخول. تحقق من البيانات وحاول مرة أخرى.',
      );

      _safeNotifyListeners();

      return false;
    }
  }

  /// يسجل خروج المستخدم من الجهاز الحالي.
  Future<List<({String id, String name})>> fetchRegistrationCategories() {
    return _useCase.fetchRegistrationCategories();
  }

  Future<bool> registerFromMobile(Map<String, Object?> payload) async {
    if (state.isRegistering) {
      return false;
    }

    final epoch = ++_sessionEpoch;
    state = state.copyWith(
      isRegistering: true,
      clearRegistrationErrorMessage: true,
      clearRegistrationFieldErrors: true,
      clearErrorMessage: true,
    );
    _safeNotifyListeners();

    try {
      final cleanup = _expiredSessionCleanup;
      if (cleanup != null) {
        await cleanup;
      }
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }
      final session = await _useCase.registerFromMobile(payload);
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        session: session,
        isRegistering: false,
        clearRegistrationErrorMessage: true,
        clearRegistrationFieldErrors: true,
        clearErrorMessage: true,
      );

      _safeNotifyListeners();
      return true;
    } on RegistrationValidationException catch (error) {
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }
      state = state.copyWith(
        isRegistering: false,
        registrationFieldErrors: error.fieldErrors,
        registrationErrorMessage:
            'يرجى مراجعة البيانات وتصحيح الحقول التي تحتوي على أخطاء.',
      );

      _safeNotifyListeners();
      return false;
    } catch (_) {
      if (_disposed || epoch != _sessionEpoch) {
        return false;
      }
      state = state.copyWith(
        isRegistering: false,
        clearRegistrationFieldErrors: true,
        registrationErrorMessage:
            'تعذر إنشاء الحساب. تحقق من البيانات وحاول مرة أخرى.',
      );

      _safeNotifyListeners();
      return false;
    }
  }

  Future<void> refreshCurrentUser() async {
    if (!state.isAuthenticated) {
      return;
    }

    final epoch = _sessionEpoch;

    try {
      final user = await _useCase.getCurrentUser();

      if (_disposed || epoch != _sessionEpoch || !state.isAuthenticated) {
        return;
      }

      state = state.copyWith(
        session: AuthSessionEntity(user: user),
        clearErrorMessage: true,
      );

      _safeNotifyListeners();
    } catch (error, stackTrace) {
      if (_disposed || epoch != _sessionEpoch) {
        return;
      }
      debugPrint('Auth profile refresh failed: $error\n$stackTrace');
    }
  }

  Future<void> logout() async {
    final epoch = ++_sessionEpoch;
    final previousUserId = state.session?.user.id;
    state = state.copyWith(
      status: AuthStatus.signingOut,
      clearErrorMessage: true,
    );
    _safeNotifyListeners();

    var remoteFailed = false;
    try {
      await _useCase.logout();
    } catch (_) {
      remoteFailed = true;
    }

    if (previousUserId != null && previousUserId.trim().isNotEmpty) {
      await _clearUserCacheSafely(previousUserId);
    }

    if (_disposed || epoch != _sessionEpoch) {
      return;
    }

    if (remoteFailed) {
      /*
       * Repository يحذف الجلسة المحلية حتى لو فشل الاتصال بالخادم.
       * لذلك المستخدم يعتبر مسجل الخروج من هذا الجهاز.
       */
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSession: true,
        errorMessage:
            'تم تسجيل الخروج من الجهاز، لكن تعذر إنهاء الجلسة على الخادم.',
      );
    } else {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSession: true,
        clearErrorMessage: true,
      );
    }

    _safeNotifyListeners();
  }

  Future<void> _clearUserCacheSafely(String userId) async {
    final cleaner = _onClearUserCache;
    if (cleaner == null) {
      return;
    }

    try {
      await cleaner(userId);
    } catch (error) {
      debugPrint(
        'Failed to clear local user cache: exceptionType=${error.runtimeType}.',
      );
    }
  }

  /// يعيد محاولة التحقق من الجلسة الحالية.
  Future<void> retryRestoreSession() {
    return restoreSession(allowOptimisticCache: false);
  }
}
