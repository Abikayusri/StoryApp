import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/repositories/story_repository.dart';

class GetStoryDetailByIdUsecase {
  final StoryRepository repository;

  GetStoryDetailByIdUsecase(this.repository);

  Future<Either<Failure, Story>> execute(String id) {
    return repository.getStoryDetail(id);
  }
}
