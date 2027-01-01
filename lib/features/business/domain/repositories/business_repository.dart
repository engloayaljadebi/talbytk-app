import '../entities/business_entity.dart';
import '../entities/create_business_params.dart';

abstract interface class BusinessRepository {
  Future<List<BusinessEntity>> getAccessibleBusinesses();

  Future<BusinessEntity> createBusiness(CreateBusinessParams params);
}
