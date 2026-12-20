import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/usecase/story/add_story_usecase.dart';

import '../../../helpers/test_helper.mocks.dart';

void main() {
  late AddStoryUsecase usecase;
  late MockStoryRepository mockStoryRepository;

  setUp(() {
    mockStoryRepository = MockStoryRepository();
    usecase = AddStoryUsecase(mockStoryRepository);
  });

  const description = 'Belajar Flutter di Dicoding';
  const photoBytes = [1, 2, 3];
  const fileName = 'photo.jpg';

  test('should return success message after uploading', () async {
    when(
      mockStoryRepository.addStory(
        description: description,
        photoBytes: photoBytes,
        fileName: fileName,
        lat: -6.9,
        lon: 107.6,
      ),
    ).thenAnswer((_) async => const Right('success'));

    final result = await usecase.execute(
      description: description,
      photoBytes: photoBytes,
      fileName: fileName,
      lat: -6.9,
      lon: 107.6,
    );

    expect(result, const Right('success'));
  });

  test('should return failure when the photo is rejected', () async {
    when(
      mockStoryRepository.addStory(
        description: description,
        photoBytes: photoBytes,
        fileName: fileName,
      ),
    ).thenAnswer(
      (_) async => const Left(ServerFailure('Payload content length')),
    );

    final result = await usecase.execute(
      description: description,
      photoBytes: photoBytes,
      fileName: fileName,
    );

    expect(result, const Left(ServerFailure('Payload content length')));
  });
}
