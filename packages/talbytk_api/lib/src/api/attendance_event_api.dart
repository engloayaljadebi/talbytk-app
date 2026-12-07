//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:talbytk_api/src/api_util.dart';
import 'package:talbytk_api/src/model/attendance_event_receipt.dart';
import 'package:talbytk_api/src/model/attendance_event_request.dart';
import 'package:talbytk_api/src/model/attendance_events_sync403_response.dart';
import 'package:talbytk_api/src/model/attendance_events_sync409_response.dart';
import 'package:talbytk_api/src/model/attendance_events_sync422_response.dart';
import 'package:talbytk_api/src/model/attendance_events_sync503_response.dart';
import 'package:talbytk_api/src/model/attendance_review_request.dart';
import 'package:talbytk_api/src/model/attendance_review_result.dart';
import 'package:talbytk_api/src/model/auth_login403_response.dart';

class AttendanceEventApi {

  final Dio _dio;

  final Serializers _serializers;

  const AttendanceEventApi(this._dio, this._serializers);

  /// attendanceEventsReview
  /// Reject and correct require reason. Only correction accepts official_at, in UTC with whole seconds.
  ///
  /// Parameters:
  /// * [business] 
  /// * [record] 
  /// * [attendanceReviewRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceReviewResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceReviewResult>> attendanceEventsReview({ 
    required String business,
    required String record,
    required AttendanceReviewRequest attendanceReviewRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/records/{record}/review'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString()).replaceAll('{' r'record' '}', encodeQueryParameter(_serializers, record, const FullType(String)).toString());
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'http',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AttendanceReviewRequest);
      _bodyData = _serializers.serialize(attendanceReviewRequest, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AttendanceReviewResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceReviewResult),
      ) as AttendanceReviewResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceReviewResult>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// attendanceEventsSync
  /// Key must match attendance:{operation}:{client_attendance_id}. Checkout requires accepted check-in. Offline time requires review.
  ///
  /// Parameters:
  /// * [business] 
  /// * [attendanceEventRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceEventReceipt] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceEventReceipt>> attendanceEventsSync({ 
    required String business,
    required AttendanceEventRequest attendanceEventRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/events'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString());
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'http',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AttendanceEventRequest);
      _bodyData = _serializers.serialize(attendanceEventRequest, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AttendanceEventReceipt? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceEventReceipt),
      ) as AttendanceEventReceipt;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceEventReceipt>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
