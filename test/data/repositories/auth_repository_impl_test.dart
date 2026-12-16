import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/data/repositories/auth_repository_impl.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemote;
  late MockAuthLocalDataSource mockLocal;

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockLocal = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
    );
  });

  const email = 'arif@mail.com';
  const password = 'password123';

  group('register', () {
    Future<Either<Failure, String>> register() =>
        repository.register(name: 'Arif', email: email, password: password);

    test('should return message on success', () async {
      when(mockRemote.register(name: 'Arif', email: email, password: password))
          .thenAnswer((_) async => 'User Created');

      expect(await register(), const Right('User Created'));
    });

    test('should return ServerFailure with the API message', () async {
      when(mockRemote.register(name: 'Arif', email: email, password: password))
          .thenThrow(ServerException('Email is already taken'));

      expect(
        await register(),
        const Left(ServerFailure('Email is already taken')),
      );
    });

    test('should return ConnectionFailure when offline', () async {
      when(mockRemote.register(name: 'Arif', email: email, password: password))
          .thenThrow(const SocketException('offline'));

      expect(
        await register(),
        const Left(ConnectionFailure('Failed to connect to the network')),
      );
    });
  });

  group('login', () {
    test('should save the session and return it', () async {
      when(mockRemote.login(email: email, password: password))
          .thenAnswer((_) async => testSessionModel);
      when(mockLocal.saveSession(testSessionModel)).thenAnswer((_) async {});

      final result = await repository.login(email: email, password: password);

      expect(result, const Right(testSession));
      verify(mockLocal.saveSession(testSessionModel));
    });

    test('should not save anything when login fails', () async {
      when(mockRemote.login(email: email, password: password))
          .thenThrow(ServerException('Invalid password'));

      final result = await repository.login(email: email, password: password);

      expect(result, const Left(ServerFailure('Invalid password')));
      verifyNever(mockLocal.saveSession(any));
    });
  });

  test('getSession should map the saved session to an entity', () async {
    when(mockLocal.getSession()).thenAnswer((_) async => testSessionModel);

    expect(await repository.getSession(), testSession);
  });

  test('getSession should return null when not logged in', () async {
    when(mockLocal.getSession()).thenAnswer((_) async => null);

    expect(await repository.getSession(), isNull);
  });

  test('logout should clear the saved session', () async {
    when(mockLocal.clearSession()).thenAnswer((_) async {});

    await repository.logout();

    verify(mockLocal.clearSession());
  });
}
