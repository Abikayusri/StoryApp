import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/repositories/story_repository.dart';

class GetStoriesUsecase {
  final StoryRepository repository;

  GetStoriesUsecase(this.repository);

  Future<Either<Failure, List<Story>>> execute({
    required int page,
    required int size,
  }) {
    return repository.getStories(page: page, size: size);
  }
}
