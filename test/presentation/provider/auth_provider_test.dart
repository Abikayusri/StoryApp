import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late AuthProvider provider;
  late MockLoginUsecase mockLogin;
  late MockRegisterUsecase mockRegister;
  late MockGetSessionUsecase mockGetSession;
  late MockLogoutUsecase mockLogout;
  late int listenerCount;

  const email = 'arif@mail.com';
  const password = 'password123';

  setUp(() {
    mockLogin = MockLoginUsecase();
    mockRegister = MockRegisterUsecase();
    mockGetSession = MockGetSessionUsecase();
    mockLogout = MockLogoutUsecase();
    listenerCount = 0;
    provider = AuthProvider(
      loginUsecase: mockLogin,
      registerUsecase: mockRegister,
      getSessionUsecase: mockGetSession,
      logoutUsecase: mockLogout,
    )..addListener(() => listenerCount++);
  });

  test('isLoggedIn should be null before the session is checked', () {
    expect(provider.isLoggedIn, isNull);
  });

  group('checkSession', () {
    test('should mark logged in when a session is saved', () async {
      when(mockGetSession.execute()).thenAnswer((_) async => testSession);

      await provider.checkSession();

      expect(provider.isLoggedIn, true);
      expect(provider.session, testSession);
    });

    test('should mark logged out when no session is saved', () async {
      when(mockGetSession.execute()).thenAnswer((_) async => null);

      await provider.checkSession();

      expect(provider.isLoggedIn, false);
      expect(provider.session, isNull);
    });
  });

  group('signIn', () {
    test('should log in and return null on success', () async {
      when(mockLogin.execute(email: email, password: password))
          .thenAnswer((_) async => const Right(testSession));

      final error = await provider.signIn(email: email, password: password);

      expect(error, isNull);
      expect(provider.isLoggedIn, true);
      expect(provider.session, testSession);
      expect(provider.isLoading, false);
    });

    test('should show loading while the request runs', () async {
      when(mockLogin.execute(email: email, password: password))
          .thenAnswer((_) async => const Right(testSession));

      final future = provider.signIn(email: email, password: password);
      expect(provider.isLoading, true);
      await future;
      expect(provider.isLoading, false);
    });

    test('should return the message and stay logged out on failure', () async {
      when(
        mockLogin.execute(email: email, password: password),
      ).thenAnswer((_) async => const Left(ServerFailure('Invalid password')));

      final error = await provider.signIn(email: email, password: password);

      expect(error, 'Invalid password');
      expect(provider.isLoggedIn, isNot(true));
      expect(provider.isLoading, false);
    });
  });

  group('signUp', () {
    test('should return null on success without logging in', () async {
      when(mockRegister.execute(name: 'Arif', email: email, password: password))
          .thenAnswer((_) async => const Right('User Created'));

      final error = await provider.signUp(
        name: 'Arif',
        email: email,
        password: password,
      );

      expect(error, isNull);
      expect(provider.isLoggedIn, isNull);
    });

    test('should return the message on failure', () async {
      when(mockRegister.execute(name: 'Arif', email: email, password: password))
          .thenAnswer(
            (_) async => const Left(ServerFailure('Email is already taken')),
          );

      final error = await provider.signUp(
        name: 'Arif',
        email: email,
        password: password,
      );

      expect(error, 'Email is already taken');
    });
  });

  test('signOut should clear the session and notify', () async {
    when(mockGetSession.execute()).thenAnswer((_) async => testSession);
    when(mockLogout.execute()).thenAnswer((_) async {});
    await provider.checkSession();
    listenerCount = 0;

    await provider.signOut();

    verify(mockLogout.execute());
    expect(provider.isLoggedIn, false);
    expect(provider.session, isNull);
    expect(listenerCount, 1);
  });
}
