import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/page/register_page.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockRegisterUsecase registerUsecase;
  late int registeredCalls;

  setUp(() {
    registerUsecase = MockRegisterUsecase();
    registeredCalls = 0;
  });

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(
        loginUsecase: MockLoginUsecase(),
        registerUsecase: registerUsecase,
        getSessionUsecase: MockGetSessionUsecase(),
        logoutUsecase: MockLogoutUsecase(),
      ),
      child: testApp(
        RegisterPage(onRegistered: () => registeredCalls++, onLogin: () {}),
      ),
    ),
  );

  Future<void> fillForm(
    WidgetTester tester, {
    String password = 'password123',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Dimas');
    await tester.enterText(fields.at(1), 'user@mail.com');
    await tester.enterText(fields.at(2), password);
  }

  void stubRegister(Either<Failure, String> result) => when(
    registerUsecase.execute(
      name: 'Dimas',
      email: 'user@mail.com',
      password: 'password123',
    ),
  ).thenAnswer((_) async => result);

  testWidgets('should reject a password shorter than 8 characters', (
    tester,
  ) async {
    await pumpPage(tester);

    await fillForm(tester, password: 'short');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Kata sandi minimal 8 karakter'), findsOneWidget);
    verifyZeroInteractions(registerUsecase);
  });

  testWidgets('should reject an invalid email', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Masukkan email yang valid'), findsOneWidget);
  });

  testWidgets('should call onRegistered when registration succeeds', (
    tester,
  ) async {
    stubRegister(const Right('User created'));
    await pumpPage(tester);

    await fillForm(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(registeredCalls, 1);
    expect(find.text('Akun berhasil dibuat, silakan masuk'), findsOneWidget);
  });

  testWidgets('should show the error when registration fails', (tester) async {
    stubRegister(const Left(ServerFailure('Email is already taken')));
    await pumpPage(tester);

    await fillForm(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(registeredCalls, 0);
    expect(find.text('Email is already taken'), findsOneWidget);
  });
}
