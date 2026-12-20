import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/entities/story.dart';

abstract class StoryRepository {
  Future<Either<Failure, List<Story>>> getStories({
    required int page,
    required int size,
  });

  Future<Either<Failure, Story>> getStoryDetail(String id);

  Future<Either<Failure, String>> addStory({
    required String description,
    required List<int> photoBytes,
    required String fileName,
    double? lat,
    double? lon,
  });
}
