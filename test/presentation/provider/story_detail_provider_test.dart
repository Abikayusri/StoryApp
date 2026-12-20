import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late StoryDetailProvider provider;
  late MockGetStoryDetailByIdUsecase mockGetDetail;
  late List<Type> states;

  setUp(() {
    mockGetDetail = MockGetStoryDetailByIdUsecase();
    provider = StoryDetailProvider(getStoryDetailByIdUsecase: mockGetDetail);
    states = [];
    provider.addListener(() => states.add(provider.state.runtimeType));
  });

  test('should go loading then loaded with the story', () async {
    when(mockGetDetail.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));

    await provider.fetchStory(testStory.id);

    expect(states, [ResultLoading<Story>, ResultLoaded<Story>]);
    expect((provider.state as ResultLoaded<Story>).data, testStory);
  });

  test('should go loading then error with the message', () async {
    when(mockGetDetail.execute(testStory.id))
        .thenAnswer((_) async => const Left(ServerFailure('Story not found')));

    await provider.fetchStory(testStory.id);

    expect(states, [ResultLoading<Story>, ResultError<Story>]);
    expect((provider.state as ResultError<Story>).message, 'Story not found');
  });

  test('should ignore the answer when the page was closed', () async {
    when(mockGetDetail.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));

    final future = provider.fetchStory(testStory.id);
    provider.dispose();

    await expectLater(future, completes);
    expect(states, [ResultLoading<Story>]);
  });
}
