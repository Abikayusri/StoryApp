import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/domain/usecase/story/get_story_detail_by_id_usecase.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/test_helper.mocks.dart';

void main() {
  late GetStoryDetailByIdUsecase usecase;
  late MockStoryRepository mockStoryRepository;

  setUp(() {
    mockStoryRepository = MockStoryRepository();
    usecase = GetStoryDetailByIdUsecase(mockStoryRepository);
  });

  test('should return story detail for the given id', () async {
    when(mockStoryRepository.getStoryDetail(testStory.id))
        .thenAnswer((_) async => Right(testStory));

    final result = await usecase.execute(testStory.id);

    expect(result, Right(testStory));
  });
}
