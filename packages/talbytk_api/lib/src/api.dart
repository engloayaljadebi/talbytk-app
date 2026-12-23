//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:built_value/serializer.dart';
import 'package:talbytk_api/src/serializers.dart';
import 'package:talbytk_api/src/auth/api_key_auth.dart';
import 'package:talbytk_api/src/auth/basic_auth.dart';
import 'package:talbytk_api/src/auth/bearer_auth.dart';
import 'package:talbytk_api/src/auth/oauth.dart';
import 'package:talbytk_api/src/api/attendance_calendar_api.dart';
import 'package:talbytk_api/src/api/attendance_event_api.dart';
import 'package:talbytk_api/src/api/attendance_pin_api.dart';
import 'package:talbytk_api/src/api/attendance_read_api.dart';
import 'package:talbytk_api/src/api/auth_api.dart';
import 'package:talbytk_api/src/api/business_api.dart';
import 'package:talbytk_api/src/api/business_contact_api.dart';
import 'package:talbytk_api/src/api/business_employee_api.dart';
import 'package:talbytk_api/src/api/business_location_api.dart';
import 'package:talbytk_api/src/api/catalog_schema_api.dart';
import 'package:talbytk_api/src/api/geocoding_api.dart';
import 'package:talbytk_api/src/api/notification_api.dart';
import 'package:talbytk_api/src/api/order_api.dart';
import 'package:talbytk_api/src/api/order_response_comparison_api.dart';
import 'package:talbytk_api/src/api/product_api.dart';
import 'package:talbytk_api/src/api/supplier_approval_admin_api.dart';
import 'package:talbytk_api/src/api/supplier_discovery_api.dart';
import 'package:talbytk_api/src/api/supplier_follow_api.dart';
import 'package:talbytk_api/src/api/supplier_order_api.dart';
import 'package:talbytk_api/src/api/supplier_order_fulfillment_api.dart';
import 'package:talbytk_api/src/api/supplier_order_response_api.dart';

class TalbytkApi {
  static const String basePath = r'http://127.0.0.1:8000/api/v1';

  final Dio dio;
  final Serializers serializers;

  TalbytkApi({
    Dio? dio,
    Serializers? serializers,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  })  : this.serializers = serializers ?? standardSerializers,
        this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the OAuth token associated with the given [name].
  ///
  /// If no [OAuthInterceptor] is registered or no token exists for the given
  /// [name], this method has no effect.
  void removeOAuthToken(String name) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens.remove(name);
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the bearer authentication token associated with the given [name].
  ///
  /// If no [BearerAuthInterceptor] is registered or no token exists for the
  /// given [name], this method has no effect.
  void removeBearerAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens.remove(name);
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  /// Removes the basic authentication credentials associated with the given [name].
  ///
  /// If no [BasicAuthInterceptor] is registered or no credentials exist for the
  /// given [name], this method has no effect.
  void removeBasicAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo.remove(name);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys[name] = apiKey;
    }
  }

  /// Removes the API key associated with the given [name].
  ///
  /// If no [ApiKeyAuthInterceptor] is registered or no API key exists for the
  /// given [name], this method has no effect.
  void removeApiKey(String name) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys.remove(name);
    }
  }

  /// Get AttendanceCalendarApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AttendanceCalendarApi getAttendanceCalendarApi() {
    return AttendanceCalendarApi(dio, serializers);
  }

  /// Get AttendanceEventApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AttendanceEventApi getAttendanceEventApi() {
    return AttendanceEventApi(dio, serializers);
  }

  /// Get AttendancePinApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AttendancePinApi getAttendancePinApi() {
    return AttendancePinApi(dio, serializers);
  }

  /// Get AttendanceReadApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AttendanceReadApi getAttendanceReadApi() {
    return AttendanceReadApi(dio, serializers);
  }

  /// Get AuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthApi getAuthApi() {
    return AuthApi(dio, serializers);
  }

  /// Get BusinessApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  BusinessApi getBusinessApi() {
    return BusinessApi(dio, serializers);
  }

  /// Get BusinessContactApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  BusinessContactApi getBusinessContactApi() {
    return BusinessContactApi(dio, serializers);
  }

  /// Get BusinessEmployeeApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  BusinessEmployeeApi getBusinessEmployeeApi() {
    return BusinessEmployeeApi(dio, serializers);
  }

  /// Get BusinessLocationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  BusinessLocationApi getBusinessLocationApi() {
    return BusinessLocationApi(dio, serializers);
  }

  /// Get CatalogSchemaApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CatalogSchemaApi getCatalogSchemaApi() {
    return CatalogSchemaApi(dio, serializers);
  }

  /// Get GeocodingApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  GeocodingApi getGeocodingApi() {
    return GeocodingApi(dio, serializers);
  }

  /// Get NotificationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  NotificationApi getNotificationApi() {
    return NotificationApi(dio, serializers);
  }

  /// Get OrderApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  OrderApi getOrderApi() {
    return OrderApi(dio, serializers);
  }

  /// Get OrderResponseComparisonApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  OrderResponseComparisonApi getOrderResponseComparisonApi() {
    return OrderResponseComparisonApi(dio, serializers);
  }

  /// Get ProductApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ProductApi getProductApi() {
    return ProductApi(dio, serializers);
  }

  /// Get SupplierApprovalAdminApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierApprovalAdminApi getSupplierApprovalAdminApi() {
    return SupplierApprovalAdminApi(dio, serializers);
  }

  /// Get SupplierDiscoveryApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierDiscoveryApi getSupplierDiscoveryApi() {
    return SupplierDiscoveryApi(dio, serializers);
  }

  /// Get SupplierFollowApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierFollowApi getSupplierFollowApi() {
    return SupplierFollowApi(dio, serializers);
  }

  /// Get SupplierOrderApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierOrderApi getSupplierOrderApi() {
    return SupplierOrderApi(dio, serializers);
  }

  /// Get SupplierOrderFulfillmentApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierOrderFulfillmentApi getSupplierOrderFulfillmentApi() {
    return SupplierOrderFulfillmentApi(dio, serializers);
  }

  /// Get SupplierOrderResponseApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SupplierOrderResponseApi getSupplierOrderResponseApi() {
    return SupplierOrderResponseApi(dio, serializers);
  }
}
