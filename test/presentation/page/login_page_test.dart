import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/page/login_page.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockLoginUsecase loginUsecase;
  late int loginCalls;
  late int registerCalls;

  setUp(() {
    loginUsecase = MockLoginUsecase();
    loginCalls = 0;
    registerCalls = 0;
  });

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(
        loginUsecase: loginUsecase,
        registerUsecase: MockRegisterUsecase(),
        getSessionUsecase: MockGetSessionUsecase(),
        logoutUsecase: MockLogoutUsecase(),
      ),
      child: testApp(
        LoginPage(
          onLogin: () => loginCalls++,
          onRegister: () => registerCalls++,
        ),
      ),
    ),
  );

  Future<void> fillForm(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'user@mail.com');
    await tester.enterText(fields.at(1), 'password123');
  }

  testWidgets('should show required errors when the form is empty', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Wajib diisi'), findsNWidgets(2));
    verifyZeroInteractions(loginUsecase);
  });

  testWidgets('should obscure the password by default', (tester) async {
    await pumpPage(tester);

    final password = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password.obscureText, isTrue);
  });

  testWidgets('should call onLogin when login succeeds', (tester) async {
    when(
      loginUsecase.execute(email: 'user@mail.com', password: 'password123'),
    ).thenAnswer((_) async => const Right(testSession));
    await pumpPage(tester);

    await fillForm(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(loginCalls, 1);
  });

  testWidgets('should show the error and stay when login fails', (
    tester,
  ) async {
    when(
      loginUsecase.execute(email: 'user@mail.com', password: 'password123'),
    ).thenAnswer((_) async => const Left(ServerFailure('Invalid password')));
    await pumpPage(tester);

    await fillForm(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(find.text('Invalid password'), findsOneWidget);
    expect(loginCalls, 0);
  });

  testWidgets('should call onRegister when the register link is tapped', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byType(TextButton));

    expect(registerCalls, 1);
  });
}
