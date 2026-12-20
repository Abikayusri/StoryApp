import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/repositories/story_repository.dart';

class AddStoryUsecase {
  final StoryRepository repository;

  AddStoryUsecase(this.repository);

  Future<Either<Failure, String>> execute({
    required String description,
    required List<int> photoBytes,
    required String fileName,
    double? lat,
    double? lon,
  }) {
    return repository.addStory(
      description: description,
      photoBytes: photoBytes,
      fileName: fileName,
      lat: lat,
      lon: lon,
    );
  }
}
