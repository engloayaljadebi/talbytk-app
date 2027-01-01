import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/entities/registration_validation_exception.dart';
import 'package:talbytk/features/auth/domain/repositories/auth_repository.dart';
import 'package:talbytk/features/auth/domain/usecases/auth_usecase.dart';
import 'package:talbytk/features/auth/presentation/controllers/auth_controller.dart';
import 'package:talbytk/features/auth/presentation/pages/register_page.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/auth/presentation/states/auth_state.dart';

void main() {
  late _RegistrationWidgetRepository repository;
  late AuthController controller;

  setUp(() {
    repository = _RegistrationWidgetRepository();
    controller = AuthController(AuthUseCase(repository), autoRestore: false);
  });

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((ref) => controller)],
        child: const MaterialApp(home: RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String field, String text) async {
    final finder = find.byKey(ValueKey('register-$field'));
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.enterText(finder, text);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('register-submit'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('Simplified RegisterPage', () {
    testWidgets('shows only name, phone, password, and confirmation fields', (
      tester,
    ) async {
      await mount(tester);
      expect(find.byKey(const ValueKey('register-display_name')), findsOneWidget);
      expect(find.byKey(const ValueKey('register-contact_value')), findsOneWidget);
      expect(find.byKey(const ValueKey('register-password')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('register-password-confirmation')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('register-username')), findsNothing);
      expect(find.text('متجر'), findsNothing);
      expect(find.text('مورد'), findsNothing);
    });

    testWidgets('blocks submission when required fields are invalid', (
      tester,
    ) async {
      await mount(tester);
      await submit(tester);
      expect(repository.submissions, isEmpty);
      expect(controller.state.isAuthenticated, isFalse);
    });

    testWidgets('submits simplified payload without account_type or username', (
      tester,
    ) async {
      await mount(tester);
      await enter(tester, 'display_name', 'أحمد علي');
      await enter(tester, 'contact_value', '777123456');
      await enter(tester, 'password', 'ValidPassword123');
      await enter(tester, 'password-confirmation', 'ValidPassword123');
      await submit(tester);

      expect(repository.submissions, hasLength(1));
      final submitted = repository.submissions.single;
      expect(submitted['display_name'], 'أحمد علي');
      expect(submitted['contact_type'], 'phone');
      expect(submitted['contact_value'], '777123456');
      expect(submitted['password'], 'ValidPassword123');
      expect(submitted['password_confirmation'], 'ValidPassword123');
      expect(submitted.containsKey('account_type'), isFalse);
      expect(submitted.containsKey('username'), isFalse);
      expect(controller.state.status, AuthStatus.authenticated);
    });

    testWidgets('shows 422 duplicate phone error and clears it on edit', (
      tester,
    ) async {
      repository.failure = RegistrationValidationException({
        'contact_value': 'رقم الهاتف مستخدم مسبقًا.',
      });
      await mount(tester);
      await enter(tester, 'display_name', 'أحمد علي');
      await enter(tester, 'contact_value', '777123456');
      await enter(tester, 'password', 'ValidPassword123');
      await enter(tester, 'password-confirmation', 'ValidPassword123');
      await submit(tester);

      expect(find.text('رقم الهاتف مستخدم مسبقًا.'), findsOneWidget);
      await enter(tester, 'contact_value', '777654321');
      expect(find.text('رقم الهاتف مستخدم مسبقًا.'), findsNothing);
    });
  });
}

final class _RegistrationWidgetRepository implements AuthRepository {
  Object? failure;
  final List<Map<String, Object?>> submissions = [];

  static const _user = AuthUserEntity(
    id: '33333333-3333-4333-8333-333333333333',
    username: 'uabc12345678',
    displayName: 'أحمد علي',
    status: 'active',
    lastLoginAt: null,
    contacts: <AuthContactEntity>[],
  );
  static const _session = AuthSessionEntity(user: _user);

  @override
  Future<List<({String id, String name})>> fetchRegistrationCategories() async =>
      const [];

  @override
  Future<AuthSessionEntity> registerFromMobile(
    Map<String, Object?> payload,
  ) async {
    submissions.add(Map<String, Object?>.of(payload));
    final error = failure;
    if (error != null) {
      throw error;
    }
    return _session;
  }

  @override
  Future<AuthSessionEntity> login({
    required String login,
    required String password,
    required String deviceName,
  }) async => _session;

  @override
  Future<AuthSessionEntity?> restoreSession() async => null;

  @override
  Future<AuthUserEntity> getCurrentUser() async => _user;

  @override
  Future<AuthUserEntity> updateProfile({
    String? username,
    String? displayName,
  }) async => _user;

  @override
  Future<void> logout() async {}
}
