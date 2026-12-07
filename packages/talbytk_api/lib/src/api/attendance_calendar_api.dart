//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:talbytk_api/src/api_util.dart';
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create403_response.dart';
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create409_response.dart';
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create422_response.dart';
import 'package:talbytk_api/src/model/attendance_calendar_schedule_create503_response.dart';
import 'package:talbytk_api/src/model/attendance_leave_cancel_request.dart';
import 'package:talbytk_api/src/model/attendance_leave_create_request.dart';
import 'package:talbytk_api/src/model/attendance_schedule_create_request.dart';
import 'package:talbytk_api/src/model/attendance_schedule_revise_request.dart';
import 'package:talbytk_api/src/model/attendance_schedule_revision.dart';
import 'package:talbytk_api/src/model/attendance_versioned_id.dart';
import 'package:talbytk_api/src/model/auth_login403_response.dart';

class AttendanceCalendarApi {

  final Dio _dio;

  final Serializers _serializers;

  const AttendanceCalendarApi(this._dio, this._serializers);

  /// attendanceCalendarLeaveCancel
  /// 
  ///
  /// Parameters:
  /// * [business] 
  /// * [membership] 
  /// * [leave] 
  /// * [attendanceLeaveCancelRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceVersionedId] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceVersionedId>> attendanceCalendarLeaveCancel({ 
    required String business,
    required String membership,
    required String leave,
    required AttendanceLeaveCancelRequest attendanceLeaveCancelRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/memberships/{membership}/leaves/{leave}/cancel'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString()).replaceAll('{' r'membership' '}', encodeQueryParameter(_serializers, membership, const FullType(String)).toString()).replaceAll('{' r'leave' '}', encodeQueryParameter(_serializers, leave, const FullType(String)).toString());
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
      const _type = FullType(AttendanceLeaveCancelRequest);
      _bodyData = _serializers.serialize(attendanceLeaveCancelRequest, specifiedType: _type);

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

    AttendanceVersionedId? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceVersionedId),
      ) as AttendanceVersionedId;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceVersionedId>(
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

  /// attendanceCalendarLeaveCreate
  /// 
  ///
  /// Parameters:
  /// * [business] 
  /// * [membership] 
  /// * [attendanceLeaveCreateRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceVersionedId] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceVersionedId>> attendanceCalendarLeaveCreate({ 
    required String business,
    required String membership,
    required AttendanceLeaveCreateRequest attendanceLeaveCreateRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/memberships/{membership}/leaves'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString()).replaceAll('{' r'membership' '}', encodeQueryParameter(_serializers, membership, const FullType(String)).toString());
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
      const _type = FullType(AttendanceLeaveCreateRequest);
      _bodyData = _serializers.serialize(attendanceLeaveCreateRequest, specifiedType: _type);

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

    AttendanceVersionedId? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceVersionedId),
      ) as AttendanceVersionedId;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceVersionedId>(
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

  /// attendanceCalendarScheduleCreate
  /// Rest day requires null times and offset zero. Working shift requires both times.
  ///
  /// Parameters:
  /// * [business] 
  /// * [membership] 
  /// * [attendanceScheduleCreateRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceVersionedId] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceVersionedId>> attendanceCalendarScheduleCreate({ 
    required String business,
    required String membership,
    required AttendanceScheduleCreateRequest attendanceScheduleCreateRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/memberships/{membership}/schedules'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString()).replaceAll('{' r'membership' '}', encodeQueryParameter(_serializers, membership, const FullType(String)).toString());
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
      const _type = FullType(AttendanceScheduleCreateRequest);
      _bodyData = _serializers.serialize(attendanceScheduleCreateRequest, specifiedType: _type);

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

    AttendanceVersionedId? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceVersionedId),
      ) as AttendanceVersionedId;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceVersionedId>(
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

  /// attendanceCalendarScheduleRevise
  /// Creates a new dated schedule and closes the previous version.
  ///
  /// Parameters:
  /// * [business] 
  /// * [membership] 
  /// * [schedule] 
  /// * [attendanceScheduleReviseRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AttendanceScheduleRevision] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AttendanceScheduleRevision>> attendanceCalendarScheduleRevise({ 
    required String business,
    required String membership,
    required String schedule,
    required AttendanceScheduleReviseRequest attendanceScheduleReviseRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/businesses/{business}/attendance/memberships/{membership}/schedules/{schedule}/revise'.replaceAll('{' r'business' '}', encodeQueryParameter(_serializers, business, const FullType(String)).toString()).replaceAll('{' r'membership' '}', encodeQueryParameter(_serializers, membership, const FullType(String)).toString()).replaceAll('{' r'schedule' '}', encodeQueryParameter(_serializers, schedule, const FullType(String)).toString());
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
      const _type = FullType(AttendanceScheduleReviseRequest);
      _bodyData = _serializers.serialize(attendanceScheduleReviseRequest, specifiedType: _type);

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

    AttendanceScheduleRevision? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AttendanceScheduleRevision),
      ) as AttendanceScheduleRevision;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AttendanceScheduleRevision>(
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
