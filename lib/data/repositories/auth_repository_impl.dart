import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/data/data_source/auth_local_data_source.dart';
import 'package:story_app/data/data_source/auth_remote_data_source.dart';
import 'package:story_app/domain/entities/session.dart';
import 'package:story_app/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, String>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final message = await remoteDataSource.register(
        name: name,
        email: email,
        password: password,
      );
      return Right(message);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on SocketException {
      return const Left(ConnectionFailure('Failed to connect to the network'));
    }
  }

  @override
  Future<Either<Failure, Session>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await remoteDataSource.login(
        email: email,
        password: password,
      );
      await localDataSource.saveSession(session);
      return Right(session.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on SocketException {
      return const Left(ConnectionFailure('Failed to connect to the network'));
    }
  }

  @override
  Future<Session?> getSession() async {
    final session = await localDataSource.getSession();
    return session?.toEntity();
  }

  @override
  Future<void> logout() => localDataSource.clearSession();
}
