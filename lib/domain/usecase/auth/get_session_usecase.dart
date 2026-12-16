import 'package:story_app/domain/entities/session.dart';
import 'package:story_app/domain/repositories/auth_repository.dart';

class GetSessionUsecase {
  final AuthRepository repository;

  GetSessionUsecase(this.repository);

  Future<Session?> execute() => repository.getSession();
}
