import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import 'package:talbytk/features/supplier_discovery/domain/repositories/supplier_discovery_repository.dart';
import 'package:talbytk/features/supplier_discovery/domain/usecases/supplier_discovery_usecase.dart';
import 'package:talbytk/features/supplier_discovery/presentation/controllers/supplier_discovery_controller.dart';

void main() {
  test('loadSuppliers exposes server candidates', () async {
    final repository = _FakeSupplierDiscoveryRepository(
      suppliers: const [
        SupplierCandidateEntity(id: 'supplier-a', name: 'Supplier A'),
        SupplierCandidateEntity(id: 'supplier-b', name: 'Supplier B'),
      ],
    );

    final controller = SupplierDiscoveryController(
      SupplierDiscoveryUseCase(repository),
    );

    final loaded = await controller.loadSuppliers();

    expect(loaded, isTrue);
    expect(controller.state.isLoading, isFalse);
    expect(controller.state.errorMessage, isNull);
    expect(controller.state.suppliers.map((supplier) => supplier.id), [
      'supplier-a',
      'supplier-b',
    ]);
  });

  test('loadSuppliers clears stale candidates on failure', () async {
    final repository = _FakeSupplierDiscoveryRepository(
      suppliers: const [
        SupplierCandidateEntity(id: 'supplier-a', name: 'Supplier A'),
      ],
    );

    final controller = SupplierDiscoveryController(
      SupplierDiscoveryUseCase(repository),
    );

    expect(await controller.loadSuppliers(), isTrue);

    repository.error = StateError('network failed');

    expect(await controller.loadSuppliers(), isFalse);
    expect(controller.state.suppliers, isEmpty);
    expect(controller.state.errorMessage, isNotNull);
    expect(controller.state.isLoading, isFalse);
  });

  test('loadSuppliers retains cached candidates while refreshing', () async {
    final cachedSupplier = const SupplierCandidateEntity(
      id: 'supplier-a',
      name: 'Supplier A',
      isFromCache: true,
    );
    final repository = _FakeSupplierDiscoveryRepository(
      suppliers: [cachedSupplier],
    );
    final controller = SupplierDiscoveryController(
      SupplierDiscoveryUseCase(repository),
    );

    expect(await controller.loadSuppliers(), isTrue);
    final response = Completer<List<SupplierCandidateEntity>>();
    repository.nextResponse = response;

    final refresh = controller.loadSuppliers();

    expect(controller.state.isLoading, isTrue);
    expect(controller.state.suppliers, [cachedSupplier]);
    expect(controller.state.isFromCache, isTrue);

    response.complete(const [
      SupplierCandidateEntity(id: 'supplier-a', name: 'Updated supplier'),
    ]);

    expect(await refresh, isTrue);
    expect(controller.state.isLoading, isFalse);
    expect(controller.state.suppliers.single.name, 'Updated supplier');
    expect(controller.state.isFromCache, isFalse);
  });
}

final class _FakeSupplierDiscoveryRepository
    implements SupplierDiscoveryRepository {
  _FakeSupplierDiscoveryRepository({required this.suppliers});

  final List<SupplierCandidateEntity> suppliers;
  Object? error;
  Completer<List<SupplierCandidateEntity>>? nextResponse;

  @override
  Future<List<SupplierCandidateEntity>> getSuppliers() async {
    final pendingResponse = nextResponse;
    nextResponse = null;
    if (pendingResponse != null) {
      return pendingResponse.future;
    }

    final currentError = error;

    if (currentError != null) {
      throw currentError;
    }

    return suppliers;
  }
}
