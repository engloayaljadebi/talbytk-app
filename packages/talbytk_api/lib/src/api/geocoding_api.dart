//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:talbytk_api/src/api_util.dart';
import 'package:talbytk_api/src/model/geocoding_reverse200_response.dart';
import 'package:talbytk_api/src/model/geocoding_reverse429_response.dart';
import 'package:talbytk_api/src/model/geocoding_reverse503_response.dart';
import 'package:talbytk_api/src/model/inline_object.dart';

class GeocodingApi {

  final Dio _dio;

  final Serializers _serializers;

  const GeocodingApi(this._dio, this._serializers);

  /// استخراج العنوان من الإحداثيات (Reverse Geocoding)
  /// مسار عام بحد طلبات لكل IP، يستخدم Nominatim من الخادم مع حد طلب واحد في الثانية للتطبيق كله وتخزين مؤقت للنتائج.
  ///
  /// Parameters:
  /// * [lat] 
  /// * [lng] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GeocodingReverse200Response] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GeocodingReverse200Response>> geocodingReverse({ 
    required num lat,
    required num lng,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/geocoding/reverse';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'lat': encodeQueryParameter(_serializers, lat, const FullType(num)),
      r'lng': encodeQueryParameter(_serializers, lng, const FullType(num)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    GeocodingReverse200Response? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(GeocodingReverse200Response),
      ) as GeocodingReverse200Response;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GeocodingReverse200Response>(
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
