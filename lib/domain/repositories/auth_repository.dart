import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/entities/session.dart';

abstract class AuthRepository {
  Future<Either<Failure, String>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, Session>> login({
    required String email,
    required String password,
  });

  Future<Session?> getSession();

  Future<void> logout();
}
