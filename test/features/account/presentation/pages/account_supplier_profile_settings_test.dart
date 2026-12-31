import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:talbytk/features/account/presentation/pages/account_page.dart';
import 'package:talbytk/features/account/presentation/providers/account_business_approvals_provider.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/auth/presentation/states/auth_state.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/domain/entities/create_business_params.dart';
import 'package:talbytk/features/business/domain/repositories/business_repository.dart';
import 'package:talbytk/features/business/domain/usecases/business_usecase.dart';
import 'package:talbytk/features/business/presentation/controllers/business_controller.dart';
import 'package:talbytk/features/business/presentation/pages/business_profile_edit_page.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/business/presentation/state/business_state.dart';
import 'package:talbytk/features/products/domain/entities/products_entity.dart';
import 'package:talbytk/features/products/presentation/providers/products_provider.dart';
import 'package:talbytk/features/received_orders/domain/entities/received_order_entity.dart';
import 'package:talbytk/features/received_orders/domain/repositories/received_orders_repository.dart';
import 'package:talbytk/features/received_orders/domain/usecases/received_orders_usecase.dart';
import 'package:talbytk/features/received_orders/presentation/controllers/received_orders_controller.dart';
import 'package:talbytk/features/received_orders/presentation/providers/received_orders_provider.dart';

void main() {
  testWidgets('supplier settings opens the selected business profile editor', (
    tester,
  ) async {
    const business = BusinessEntity(
      id: 'business-1',
      name: 'ظ…طھط¬ط± ط·ظ„ط¨ظٹطھظƒ',
      legalName: 'ط´ط±ظƒط© ط·ظ„ط¨ظٹطھظƒ',
      description: 'ظˆطµظپ ط§ظ„ظ†ط´ط§ط·',
    );

    final businessController = BusinessController(
      BusinessUseCase(_FakeBusinessRepository()),
    )..state = BusinessState.loaded(<BusinessEntity>[business]);

    final authController =
        AuthController(AuthUseCase(_FakeAuthRepository()), autoRestore: false)
          ..state = const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSessionEntity(
              user: AuthUserEntity(
                id: 'test-approval-user',
                username: 'testaccount',
                displayName: 'Test Account',
                status: 'active',
                lastLoginAt: null,
                contacts: <AuthContactEntity>[],
              ),
            ),
          );

    final ordersController = ReceivedOrdersController(
      business.id,
      ReceivedOrdersUseCase(_FakeReceivedOrdersRepository()),
      autoLoad: false,
    );

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var requests = 0;
    final refresh = Completer<Map<String, AccountBusinessApproval>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountBusinessApprovalsProvider.overrideWith((ref, userId) async {
            requests++;
            if (requests == 2) return refresh.future;
            return <String, AccountBusinessApproval>{
              'business-1': AccountBusinessApproval(
                businessId: 'business-1',
                shopStatus: 'pending',
                supplierStatus: requests == 1 ? 'pending' : 'approved',
                supplierEnabled: true,
              ),
            };
          }),
          generatedApiClientProvider.overrideWithValue(
            GeneratedApiClient.create(baseUrl: 'http://127.0.0.1:8000/api/v1'),
          ),
          authProvider.overrideWith((ref) => authController),
          businessControllerProvider.overrideWith((ref) => businessController),
          supplierManagedProductsProvider.overrideWith(
            (ref, businessId) async => const <ProductEntity>[],
          ),
          receivedOrdersControllerProvider.overrideWith(
            (ref, businessId) => ordersController,
          ),
        ],
        child: const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: AccountPage(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final pencil = find.byTooltip('تعديل الملف الشخصي');
    expect(find.text('تعديل الملف الشخصي'), findsNothing);
    expect(find.bySemanticsLabel('تعديل الملف الشخصي'), findsOneWidget);
    expect(tester.getSize(pencil), const Size(48, 48));
    await tester.tap(pencil);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BusinessProfileEditPage>(find.byType(BusinessProfileEditPage))
          .business
          .id,
      business.id,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    final refreshButton = find.byTooltip('تحديث حالة المراجعة');
    expect(find.bySemanticsLabel('تحديث حالة المراجعة'), findsOneWidget);
    expect(tester.getSize(refreshButton), const Size(48, 48));
    expect(find.textContaining('العميل: قيد المراجعة'), findsOneWidget);
    await tester.tap(refreshButton);
    await tester.tap(refreshButton);
    await tester.pump();
    expect(requests, 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('account-review-refresh-loading')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    refresh.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذر تحديث حالة المراجعة'), findsOneWidget);
    await tester.tap(refreshButton);
    await tester.pumpAndSettle();
    expect(requests, 3);
    final supplierSettings = find.byTooltip('تعديل الملف الشخصي');

    expect(supplierSettings, findsOneWidget);

    await tester.tap(supplierSettings);
    await tester.pumpAndSettle();

    expect(find.byType(BusinessProfileEditPage), findsOneWidget);

    final editPage = tester.widget<BusinessProfileEditPage>(
      find.byType(BusinessProfileEditPage),
    );

    expect(editPage.business.id, business.id);
    expect(editPage.business.name, business.name);
  });
}

final class _FakeBusinessRepository implements BusinessRepository {
  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async =>
      const <BusinessEntity>[];

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError('createBusiness not used here.');
  }
}

final class _FakeAuthRepository implements AuthRepository {
  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() async {
    throw UnimplementedError('Registration categories not used here.');
  }

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async {
    throw UnimplementedError('Registration not used here.');
  }

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthSessionEntity?> restoreSession() async => null;

  @override
  Future<AuthUserEntity> getCurrentUser() async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

final class _FakeReceivedOrdersRepository implements ReceivedOrdersRepository {
  @override
  Future<ReceivedOrderEntity> getReceivedOrderDetail({
    required String businessId,
    required String recipientId,
  }) async {
    throw StateError('Received order not found');
  }

  @override
  Future<List<ReceivedOrderEntity>> getReceivedOrders({
    required String businessId,
  }) async => const <ReceivedOrderEntity>[];

  @override
  Future<ReceivedOrderResponseEntity> submitResponse({
    required String businessId,
    required String recipientId,
    required String idempotencyKey,
    required List<SubmitReceivedOrderItemResponse> items,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ReceivedOrderEntity> updateFulfillment({
    required String businessId,
    required String recipientId,
    required int expectedVersion,
    required ReceivedOrderFulfillmentStatus status,
  }) async {
    throw UnimplementedError();
  }
}
