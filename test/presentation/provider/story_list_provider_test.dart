import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late StoryListProvider provider;
  late MockGetStoriesUsecase mockGetStories;
  late List<Type> states;

  setUp(() {
    mockGetStories = MockGetStoriesUsecase();
    provider = StoryListProvider(getStoriesUsecase: mockGetStories);
    states = [];
    provider.addListener(() => states.add(provider.state.runtimeType));
  });

  test('initial state should be ResultInitial', () {
    expect(provider.state, isA<ResultInitial>());
  });

  test('should go loading then loaded with the stories', () async {
    when(mockGetStories.execute())
        .thenAnswer((_) async => Right(testStoryList));

    await provider.fetchStories();

    expect(states, [ResultLoading<List<Story>>, ResultLoaded<List<Story>>]);
    expect((provider.state as ResultLoaded).data, testStoryList);
  });

  test('should go loading then error with the message', () async {
    when(mockGetStories.execute())
        .thenAnswer((_) async => const Left(ConnectionFailure('No internet')));

    await provider.fetchStories();

    expect(states, [ResultLoading<List<Story>>, ResultError<List<Story>>]);
    expect((provider.state as ResultError).message, 'No internet');
  });

  test('should keep an empty list as loaded', () async {
    when(mockGetStories.execute()).thenAnswer((_) async => const Right([]));

    await provider.fetchStories();

    expect((provider.state as ResultLoaded).data, isEmpty);
  });
}
