import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/skeleton/skeleton_shimmer.dart';
import 'package:talbytk/features/stores/presentation/pages/stores_page.dart';
import 'package:talbytk/features/stores/presentation/widgets/store_card_skeleton.dart';
import 'package:talbytk/features/supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import 'package:talbytk/features/supplier_discovery/domain/repositories/supplier_discovery_repository.dart';
import 'package:talbytk/features/supplier_discovery/domain/usecases/supplier_discovery_usecase.dart';
import 'package:talbytk/features/supplier_discovery/presentation/controllers/supplier_discovery_controller.dart';
import 'package:talbytk/features/supplier_discovery/presentation/providers/supplier_discovery_provider.dart';

void main() {
  testWidgets(
    'initial load shows a single shimmer group and transitions to matching store cards',
    (tester) async {
      _setViewport(tester, const Size(390, 844));
      final repository = _FakeSupplierDiscoveryRepository();
      final response = Completer<List<SupplierCandidateEntity>>();
      repository.enqueue(() => response.future);
      final controller = SupplierDiscoveryController(
        SupplierDiscoveryUseCase(repository),
      );

      await tester.pumpWidget(_subject(controller));
      await tester.pump();

      expect(controller.state.isLoading, isTrue);
      expect(controller.state.suppliers, isEmpty);
      expect(find.byType(StoreCardsSkeleton), findsOneWidget);
      expect(find.byType(SkeletonShimmer), findsOneWidget);
      expect(find.byKey(const ValueKey('stores-search')), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('stores-list-skeleton'))),
        ),
        TextDirection.rtl,
      );

      final skeletonCardSize = tester.getSize(find.byType(AppCard).first);
      final skeletonCardTop = tester.getTopLeft(find.byType(AppCard).first).dy;

      response.complete([_store()]);
      await response.future;
      await tester.pumpAndSettle();

      expect(find.byType(StoreCardsSkeleton), findsNothing);
      expect(find.text('متجر تجريبي'), findsOneWidget);
      expect(find.text('عرض الملف التجاري والمنتجات'), findsOneWidget);
      expect(find.byKey(const ValueKey('store-store-1')), findsOneWidget);
      final loadedCardSize = tester.getSize(
        find.byKey(const ValueKey('store-store-1')),
      );
      expect(skeletonCardSize.height, closeTo(loadedCardSize.height, 1));
      expect(
        skeletonCardTop,
        closeTo(
          tester.getTopLeft(find.byKey(const ValueKey('store-store-1'))).dy,
          1,
        ),
      );
      expect(find.byKey(const ValueKey('stores-list')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(repository.calls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [320.0, 800.0]) {
    testWidgets(
      'store skeleton geometry matches loaded rows at ${width.toInt()}px',
      (tester) async {
        _setViewport(tester, Size(width, 900));
        final repository = _FakeSupplierDiscoveryRepository();
        final response = Completer<List<SupplierCandidateEntity>>();
        repository.enqueue(() => response.future);
        final controller = SupplierDiscoveryController(
          SupplierDiscoveryUseCase(repository),
        );

        await tester.pumpWidget(_subject(controller));
        await tester.pump();
        final skeletonHeight = tester
            .getSize(find.byType(AppCard).first)
            .height;

        response.complete([_store()]);
        await response.future;
        await tester.pumpAndSettle();

        final loadedHeight = tester
            .getSize(find.byKey(const ValueKey('store-store-1')))
            .height;
        expect(skeletonHeight, closeTo(loadedHeight, 1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('empty and API failure states remain distinct from skeletons', (
    tester,
  ) async {
    final emptyRepository = _FakeSupplierDiscoveryRepository()
      ..enqueue(() async => const []);
    await tester.pumpWidget(
      _subject(
        SupplierDiscoveryController(SupplierDiscoveryUseCase(emptyRepository)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا توجد متاجر متاحة حاليًا'), findsOneWidget);
    expect(find.byType(StoreCardsSkeleton), findsNothing);
    expect(find.byType(SkeletonShimmer), findsNothing);

    final failingRepository = _FakeSupplierDiscoveryRepository()
      ..enqueue(
        () =>
            Future<List<SupplierCandidateEntity>>.error(StateError('offline')),
      );
    await tester.pumpWidget(
      _subject(
        SupplierDiscoveryController(
          SupplierDiscoveryUseCase(failingRepository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('تعذر تحميل الموردين المتاحين. حاول مرة أخرى.'),
      findsOneWidget,
    );
    expect(find.text('لا توجد متاجر متاحة حاليًا'), findsNothing);
    expect(find.byType(StoreCardsSkeleton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pull-to-refresh keeps existing stores visible', (tester) async {
    _setViewport(tester, const Size(390, 844));
    final repository = _FakeSupplierDiscoveryRepository()
      ..enqueue(() async => [_store()]);
    final controller = SupplierDiscoveryController(
      SupplierDiscoveryUseCase(repository),
    );

    await tester.pumpWidget(_subject(controller));
    await tester.pumpAndSettle();
    expect(find.text('متجر تجريبي'), findsOneWidget);
    expect(repository.calls, 1);

    final refreshResponse = Completer<List<SupplierCandidateEntity>>();
    repository.enqueue(() => refreshResponse.future);

    await tester.drag(
      find.byKey(const ValueKey('stores-list')),
      const Offset(0, 360),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(controller.state.isLoading, isTrue);
    expect(controller.state.suppliers, hasLength(1));
    expect(find.text('متجر تجريبي'), findsOneWidget);
    expect(find.byType(StoreCardsSkeleton), findsNothing);
    expect(repository.calls, 2);

    refreshResponse.complete([
      const SupplierCandidateEntity(id: 'store-1', name: 'متجر محدث'),
    ]);
    await refreshResponse.future;
    await tester.pumpAndSettle();

    expect(find.text('متجر محدث'), findsOneWidget);
    expect(find.byType(StoreCardsSkeleton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _subject(SupplierDiscoveryController controller) {
  return ProviderScope(
    key: ObjectKey(controller),
    overrides: [
      supplierDiscoveryControllerProvider.overrideWith((ref) => controller),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: StoresPage()),
      ),
    ),
  );
}

SupplierCandidateEntity _store() {
  return const SupplierCandidateEntity(id: 'store-1', name: 'متجر تجريبي');
}

final class _FakeSupplierDiscoveryRepository
    implements SupplierDiscoveryRepository {
  final List<Future<List<SupplierCandidateEntity>> Function()> _responses = [];
  int calls = 0;

  void enqueue(Future<List<SupplierCandidateEntity>> Function() response) {
    _responses.add(response);
  }

  @override
  Future<List<SupplierCandidateEntity>> getSuppliers() {
    calls += 1;
    if (_responses.isEmpty) return Future.value(const []);
    return _responses.removeAt(0)();
  }
}
