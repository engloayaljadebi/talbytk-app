/*
|--------------------------------------------------------------------------
| Generated API Client
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - إنشاء TalbytkApi المولد من OpenAPI.
| - تمرير Base URL الخاص بالبيئة الحالية.
| - تفعيل وإزالة Sanctum Bearer Token.
| - توفير نقاط الوصول للـ APIs المولدة.
| - دعم طلبات JSON الخام الموثقة للحالات التي لا يستطيع
|   Generated DTO تمثيلها بدقة، مثل PATCH tri-state.
|
| قواعد الأمان:
| - التوكن لا يخرج خارج هذه الطبقة.
| - أي Raw authenticated request يفشل مغلقًا إذا لم توجد جلسة.
| - لا يتم تعديل الملفات المولدة داخل packages/talbytk_api.
|
*/

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:talbytk_api/talbytk_api.dart';

import 'api_environment.dart';

final class GeneratedApiClient {
  GeneratedApiClient._(this.client) {
    // The generated Bearer interceptor runs before this guard.
    // Reject an order whose auth generation changed while queued.
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (!options.extra.containsKey(_orderAuthRevisionExtraKey)) {
            handler.next(options);
            return;
          }

          final expected = options.extra[_orderAuthRevisionExtraKey];
          final token = _accessToken;

          if (expected is! int ||
              expected != _authRevision ||
              token == null ||
              token.isEmpty) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.cancel,
                error: StateError(
                  'Order authentication changed before dispatch.',
                ),
              ),
            );
            return;
          }

          // Bind the currently verified credential to this request.
          options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (!_networkSuccessEvents.isClosed) {
            _networkSuccessEvents.add(null);
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401 && _accessToken != null) {
            final requestPath = error.requestOptions.path;
            final isPublicAuthPath = _isPublicAuthPath(requestPath);

            if (!isPublicAuthPath) {
              final hasRevisionKey = error.requestOptions.extra.containsKey(
                _orderAuthRevisionExtraKey,
              );
              final bool matchesCurrentSession;

              if (hasRevisionKey) {
                matchesCurrentSession =
                    error.requestOptions.extra[_orderAuthRevisionExtraKey] ==
                    _authRevision;
              } else {
                final sentAuthHeader =
                    error.requestOptions.headers['Authorization'] ??
                    error.requestOptions.headers['authorization'];
                matchesCurrentSession =
                    sentAuthHeader is String &&
                    sentAuthHeader == 'Bearer $_accessToken';
              }

              if (matchesCurrentSession) {
                clearAccessToken();
                onSessionExpired?.call();
              }
            }
          }

          handler.next(error);
        },
      ),
    );
  }

  static const String _bearerSecurityName = 'http';
  static const String _orderAuthRevisionExtraKey =
      '_talbytkOrderAuthRevision';

  final TalbytkApi client;

  String? _accessToken;
  int _authRevision = 0;

  final StreamController<void> _networkSuccessEvents =
      StreamController<void>.broadcast(sync: true);

  /// Emits whenever any HTTP response succeeds on the shared Dio instance.
  Stream<void> get onNetworkSuccess => _networkSuccessEvents.stream;

  void Function()? onSessionExpired;

  factory GeneratedApiClient.create({String? baseUrl}) {
    final client = TalbytkApi(
      basePathOverride: baseUrl ?? ApiEnvironment.baseUrl,
    );
    // Keep sensible timeouts for cryptographic PIN/snapshot calls on slower links;
    // generated TalbytkApi defaults to 3s receiveTimeout which aborts PBKDF2 provisioning.
    client.dio.options.connectTimeout = const Duration(seconds: 15);
    client.dio.options.sendTimeout = const Duration(seconds: 15);
    client.dio.options.receiveTimeout = ApiEnvironment.isInternalTest
        ? const Duration(seconds: 90)
        : const Duration(seconds: 30);
    return GeneratedApiClient._(client);
  }

  AuthApi get auth => client.getAuthApi();

  BusinessApi get businesses => client.getBusinessApi();

  BusinessLocationApi get businessLocations => client.getBusinessLocationApi();

  BusinessContactApi get businessContacts => client.getBusinessContactApi();

  GeocodingApi get geocoding => client.getGeocodingApi();

  ProductApi get products => client.getProductApi();

  NotificationApi get notifications => client.getNotificationApi();

  OrderApi get orders => client.getOrderApi();

  SupplierDiscoveryApi get supplierDiscovery =>
      client.getSupplierDiscoveryApi();

  SupplierFollowApi get supplierFollow => client.getSupplierFollowApi();

  SupplierOrderApi get supplierOrders => client.getSupplierOrderApi();

  SupplierOrderResponseApi get supplierOrderResponses =>
      client.getSupplierOrderResponseApi();

  SupplierOrderFulfillmentApi get supplierOrderFulfillment =>
      client.getSupplierOrderFulfillmentApi();

  OrderResponseComparisonApi get orderResponseComparisons =>
      client.getOrderResponseComparisonApi();

  void setAccessToken(String token) {
    final normalized = token.trim();

    if (normalized.isEmpty) {
      throw ArgumentError.value(
        token,
        'token',
        'Access token cannot be empty.',
      );
    }

    _accessToken = normalized;
    _authRevision++;

    client.setBearerAuth(_bearerSecurityName, normalized);
  }

  void clearAccessToken() {
    _accessToken = null;
    _authRevision++;

    client.removeBearerAuth(_bearerSecurityName);
  }

  /// Revokes a previously captured token with an explicit Authorization header
  /// and short timeout, without reading or mutating the live session token.
  Future<void> revokeToken(
    String token, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final normalized = token.trim();
    if (normalized.isEmpty) {
      return;
    }

    await client.dio.post<Object?>(
      '/auth/logout',
      options: Options(
        headers: <String, String>{
          'Authorization': 'Bearer $normalized',
          'Accept': 'application/json',
        },
        sendTimeout: timeout,
        receiveTimeout: timeout,
      ),
    );
  }

  static bool _isPublicAuthPath(String path) {
    final normalized = path.split('?').first.toLowerCase();
    return normalized.endsWith('/auth/login') ||
        normalized.endsWith('/auth/register') ||
        normalized.endsWith('/auth/registration-categories');
  }

  /// Captures the current authentication revision for a protected HTTP request.
  /// Contains no access token; an invalidated revision is rejected by Dio.
  Map<String, dynamic> captureProtectedRequestAuthExtra() =>
      captureOrderAuthExtra();

  /// Rejects results from an invalidated authentication revision.
  void ensureProtectedRequestAuthCurrent(Map<String, dynamic> captured) {
    final expectedRevision = captured[_orderAuthRevisionExtraKey];

    if (expectedRevision is! int ||
        expectedRevision != _authRevision ||
        _accessToken == null ||
        _accessToken!.isEmpty) {
      throw StateError('Authentication changed during the HTTP request.');
    }
  }

  Map<String, dynamic> captureOrderAuthExtra() {
    final token = _accessToken;
    if (token == null || token.isEmpty) {
      throw StateError('Authenticated order request requires a token.');
    }
    return <String, dynamic>{_orderAuthRevisionExtraKey: _authRevision};
  }

  /// يستخدم فقط عندما لا يستطيع DTO المولد تمثيل JSON المطلوب بدقة.
  ///
  /// مثال:
  /// PATCH يحتاج التفريق بين:
  /// - absent
  /// - explicit null
  /// - value
  ///
  /// لا نكشف access token خارج هذه الطبقة.
  /// Read-only JSON endpoint protected by the current Sanctum session.
  /// Uses the same auth-generation fence as other protected requests.
  Future<Response<Object?>> getJsonAuthenticated({required String path}) async {
    final authExtra = captureProtectedRequestAuthExtra();

    final response = await client.dio.get<Object?>(
      path,
      options: Options(
        headers: <String, String>{'Accept': 'application/json'},
        extra: authExtra,
      ),
    );

    ensureProtectedRequestAuthCurrent(authExtra);
    return response;
  }

  Future<Response<T>> patchJsonAuthenticated<T>({
    required String path,
    required Object? data,
  }) async {
    final token = _accessToken;

    if (token == null || token.isEmpty) {
      throw StateError('Authenticated PATCH requires an active access token.');
    }

    final authExtra = captureProtectedRequestAuthExtra();

    final response = await client.dio.patch<T>(
      path,
      data: data,
      options: Options(
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        contentType: Headers.jsonContentType,
        extra: authExtra,
      ),
    );

    ensureProtectedRequestAuthCurrent(authExtra);
    return response;
  }
}
