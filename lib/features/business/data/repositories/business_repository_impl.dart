import 'package:dio/dio.dart';

import '../../domain/entities/business_creation_validation_exception.dart';
import '../../domain/entities/business_entity.dart';
import '../../domain/entities/create_business_params.dart';
import '../../domain/repositories/business_repository.dart';
import '../datasources/remote/business_remote_datasource.dart';
import '../mappers/business_mapper.dart';

final class BusinessRepositoryImpl implements BusinessRepository {
  const BusinessRepositoryImpl(this._remoteDataSource);

  final BusinessRemoteDataSource _remoteDataSource;

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async {
    final resources = await _remoteDataSource.index();

    return List<BusinessEntity>.unmodifiable(
      resources.map(BusinessMapper.toEntity),
    );
  }

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) async {
    try {
      final resource = await _remoteDataSource.storeFromPayload(
        payload: params.toJson(),
      );

      return BusinessMapper.toEntity(resource);
    } on DioException catch (error) {
      if (error.response?.statusCode != 422) {
        rethrow;
      }

      final body = error.response?.data;
      if (body is! Map) {
        rethrow;
      }

      final errors = body['errors'];
      if (errors is! Map) {
        rethrow;
      }

      final fieldErrors = <String, String>{};
      for (final entry in errors.entries) {
        if (entry.key is! String) continue;
        final key = entry.key as String;
        final value = entry.value;
        if (value is String && value.trim().isNotEmpty) {
          fieldErrors[key] = value;
        } else if (value is List) {
          for (final item in value) {
            if (item is String && item.trim().isNotEmpty) {
              fieldErrors[key] = item;
              break;
            }
          }
        }
      }

      if (fieldErrors.isEmpty) {
        rethrow;
      }

      throw BusinessCreationValidationException(fieldErrors);
    }
  }
}
