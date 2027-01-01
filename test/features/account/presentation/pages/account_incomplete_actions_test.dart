import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/account/presentation/pages/account_page.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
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
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/business/presentation/state/business_state.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBusinessRepository implements BusinessRepository {
  @override
  Future<List<BusinessEntity>> getAccessibleBusinesses() async => const [];

  @override
  Future<BusinessEntity> createBusiness(CreateBusinessParams params) {
    throw UnimplementedError();
  }
}

Widget _wrapAccountPage(AccountPage page) {
  final authController = AuthController(
    AuthUseCase(_FakeAuthRepository()),
    autoRestore: false,
  )..state = const AuthState(
    status: AuthStatus.authenticated,
    session: AuthSessionEntity(
      user: AuthUserEntity(
        id: 'user-m09',
        username: 'm09tester',
        displayName: 'مختبر الحساب',
        status: 'active',
        lastLoginAt: null,
        contacts: <AuthContactEntity>[],
      ),
    ),
  );

  final businessController = BusinessController(
    BusinessUseCase(_FakeBusinessRepository()),
  )..state = BusinessState.loaded(const <BusinessEntity>[]);

  return ProviderScope(
    overrides: [
      authProvider.overrideWith((ref) => authController),
      businessControllerProvider.overrideWith((ref) => businessController),
      cachedKioskBusinessIdProvider.overrideWith(
        (ref, ownerUserId) async => null,
      ),
      cachedAttendanceManagerBusinessIdProvider.overrideWith(
        (ref, key) async => null,
      ),
      cachedAttendanceIsStaffOnlyProvider.overrideWith(
        (ref, key) async => false,
      ),
    ],
    child: MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: page),
    ),
  );
}

void main() {
  group('AccountPage incomplete actions (M-09)', () {
    testWidgets('hides coming-soon actions when callbacks are not provided', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapAccountPage(
          AccountPage(onOpenNotifications: () {}, onLogout: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إعدادات التطبيق'), findsNothing);
      expect(find.text('الأمان والحماية'), findsNothing);
      expect(find.text('البيانات الشخصية'), findsNothing);
      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsOneWidget);

      // Verify popup menu also hides "إعدادات التطبيق" when callback is null.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      expect(find.text('إعدادات التطبيق'), findsNothing);
      expect(find.text('تسجيل الخروج'), findsWidgets);
    });

    testWidgets(
      'shows settings and edit profile when real callbacks are provided',
      (tester) async {
        var settingsTapped = false;
        var editTapped = false;

        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapAccountPage(
            AccountPage(
              onOpenNotifications: () {},
              onLogout: () {},
              onOpenSettings: () => settingsTapped = true,
              onEditProfile: () => editTapped = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('الأمان والحماية'), findsNothing);
        expect(find.text('إعدادات التطبيق'), findsOneWidget);
        expect(find.text('البيانات الشخصية'), findsOneWidget);

        await tester.ensureVisible(find.text('البيانات الشخصية'));
        await tester.tap(find.text('البيانات الشخصية'));
        await tester.pump();
        expect(editTapped, isTrue);

        await tester.ensureVisible(find.text('إعدادات التطبيق'));
        await tester.tap(find.text('إعدادات التطبيق'));
        await tester.pump();
        expect(settingsTapped, isTrue);
      },
    );
  });
}
