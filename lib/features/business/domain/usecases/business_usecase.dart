import '../entities/business_entity.dart';
import '../entities/create_business_params.dart';
import '../repositories/business_repository.dart';

final class BusinessUseCase {
  const BusinessUseCase(this._repository);

  final BusinessRepository _repository;

  Future<List<BusinessEntity>> getAccessibleBusinesses() {
    return _repository.getAccessibleBusinesses();
  }

  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    if (!const {'shop', 'supplier'}.contains(params.accountType)) {
      throw ArgumentError('نوع النشاط غير صالح.');
    }

    return _repository.createBusiness(params);
  }
}
