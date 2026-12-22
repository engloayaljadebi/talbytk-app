import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';

import '../../../domain/entities/geocoding_failure.dart';
import '../../../domain/entities/selected_location.dart';

abstract interface class GeocodingRemoteDataSource {
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

final class GeocodingRemoteDataSourceImpl implements GeocodingRemoteDataSource {
  const GeocodingRemoteDataSourceImpl(this._apiClient);

  final GeneratedApiClient _apiClient;

  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _apiClient.geocoding.geocodingReverse(
        lat: latitude,
        lng: longitude,
      );
      final data = response.data?.data;
      return SelectedLocation(
        latitude: latitude,
        longitude: longitude,
        countryCode: data?.countryCode,
        administrativeArea: data?.administrativeArea,
        locality: data?.locality,
        district: data?.district,
        streetAddress: data?.streetAddress,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (_) {
      throw const GeocodingException(
        message: 'تعذر استخراج العنوان حالياً. يمكنك إعادة المحاولة أو إدخال العنوان من القائمة.',
        kind: GeocodingFailureKind.unknown,
      );
    }
  }

  GeocodingException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = _extractMessage(error.response?.data);

    if (statusCode == 429) {
      return GeocodingException(
        message: serverMessage ??
            'خدمة تحديد العنوان مشغولة حالياً. حاول مرة أخرى بعد لحظات أو أدخل العنوان من القائمة.',
        kind: GeocodingFailureKind.busy,
        statusCode: 429,
      );
    }

    if (statusCode == 503) {
      return GeocodingException(
        message: serverMessage ??
            'خدمة تحديد العنوان غير متاحة حالياً. يمكنك إعادة المحاولة أو إدخال العنوان من القائمة.',
        kind: GeocodingFailureKind.unavailable,
        statusCode: 503,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const GeocodingException(
        message: 'تعذر الاتصال بخدمة تحديد العنوان. تحقق من الإنترنت وحاول مرة أخرى.',
        kind: GeocodingFailureKind.network,
      );
    }

    return GeocodingException(
      message: serverMessage ??
          'تعذر استخراج العنوان حالياً. يمكنك إعادة المحاولة أو إدخال العنوان من القائمة.',
      kind: GeocodingFailureKind.unknown,
      statusCode: statusCode,
    );
  }

  String? _extractMessage(Object? body) {
    if (body is Map<String, dynamic>) {
      final message = body['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }
}
