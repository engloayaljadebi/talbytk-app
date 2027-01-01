import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/controllers/business_controller.dart';
import 'package:talbytk/features/business/presentation/state/business_state.dart';

void main() {
  test('loadBusinesses exposes accessible businesses', () async {
    final repository = _FakeBusinessRepository(
      businesses: const [BusinessEntity(id: 'business-1', name: 'بيت الجوال')],
    );

    final controller = BusinessController(BusinessUseCase(repository));

    addTearDown(controller.dispose);

    await controller.loadBusinesses();

    expect(controller.state.status, BusinessLoadStatus.loaded);
    expect(controller.state.businesses, hasLength(1));
    expect(controller.state.businesses.single.id, 'business-1');
    expect(controller.state.businesses.single.name, 'بيت الجوال');
  });

  test('loadBusinesses exposes failure without stale businesses', () async {
    final repository = _FakeBusinessRepository(
      error: StateError('network failed'),
    );

    final controller = BusinessController(BusinessUseCase(repository));

    addTearDown(controller.dispose);

    await controller.loadBusinesses();

    expect(controller.state.status, BusinessLoadStatus.failure);
    expect(controller.state.businesses, isEmpty);
    expect(controller.state.errorMessage, isNotEmpty);
  });

  test('createBusiness prevents duplicate submission while in flight', () async {
    final completer = Completer<BusinessEntity>();
    final repository = _FakeBusinessRepository(createCompleter: completer);
    final controller = BusinessController(BusinessUseCase(repository));
    addTearDown(controller.dispose);

    const params = CreateBusinessParams(
      name: 'متجر الأمل',
      categoryId: '11111111-1111-4111-8111-111111111111',
      accountType: 'shop',
      locationName: 'الفرع الرئيسي',
      locationType: 'store',
      countryCode: 'YE',
      timezone: 'Asia/Aden',
      administrativeArea: 'صنعاء',
      locality: 'صنعاء',
    );

    final firstCall = controller.createBusiness(params);
    final secondCall = controller.createBusiness(params);

    expect(await secondCall, isNull);
    expect(repository.createCalls, 1);

    completer.complete(const BusinessEntity(id: 'business-new', name: 'متجر الأمل'));
    final created = await firstCall;

    expect(created?.id, 'business-new');
    expect(controller.state.businesses, hasLength(1));
    expect(controller.state.businesses.single.id, 'business-new');
  });
}

final class _FakeBusinessRepository implements BusinessRepository {
  _FakeBusinessRepository({
    this.businesses = const [],
    this.error,
    this.createCompleter,
  });

  final List<BusinessEntity> businesses;
  final Object? error;
  final Completer<BusinessEntity>? createCompleter;
  int createCalls = 0;

  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async {
    final failure = error;

    if (failure != null) {
      throw failure;
    }

    return businesses;
  }

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) async {
    createCalls++;
    final pending = createCompleter;
    if (pending != null) {
      return pending.future;
    }
    return BusinessEntity(id: 'created-$createCalls', name: params.name);
  }
}
