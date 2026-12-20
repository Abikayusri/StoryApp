import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/usecase/story/get_stories_usecase.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/test_helper.mocks.dart';

void main() {
  late GetStoriesUsecase usecase;
  late MockStoryRepository mockStoryRepository;

  setUp(() {
    mockStoryRepository = MockStoryRepository();
    usecase = GetStoriesUsecase(mockStoryRepository);
  });

  test('should return story list from the repository', () async {
    when(mockStoryRepository.getStories(page: 2, size: 10))
        .thenAnswer((_) async => Right(testStoryList));

    final result = await usecase.execute(page: 2, size: 10);

    expect(result, Right(testStoryList));
  });

  test('should return failure from the repository', () async {
    when(mockStoryRepository.getStories(page: 2, size: 10))
        .thenAnswer((_) async => const Left(ConnectionFailure('No internet')));

    final result = await usecase.execute(page: 2, size: 10);

    expect(result, const Left(ConnectionFailure('No internet')));
  });
}
