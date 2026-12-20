import 'dart:async';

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
    when(mockGetStories.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStoryList));

    await provider.fetchStories();

    expect(states, [ResultLoading<List<Story>>, ResultLoaded<List<Story>>]);
    expect((provider.state as ResultLoaded).data, testStoryList);
  });

  test('should go loading then error with the message', () async {
    when(mockGetStories.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Left(ConnectionFailure('No internet')));

    await provider.fetchStories();

    expect(states, [ResultLoading<List<Story>>, ResultError<List<Story>>]);
    expect((provider.state as ResultError).message, 'No internet');
  });

  test('should keep an empty list as loaded', () async {
    when(mockGetStories.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Right([]));

    await provider.fetchStories();

    expect((provider.state as ResultLoaded).data, isEmpty);
  });

  group('fetchNextPage', () {
    void whenPage(int page, List<Story> stories) =>
        when(mockGetStories.execute(page: page, size: 10))
            .thenAnswer((_) async => Right(stories));

    List<String> loadedIds() => [
      for (final story in (provider.state as ResultLoaded<List<Story>>).data)
        story.id,
    ];

    List<String> ids(int count) => [
      for (var i = 1; i <= count; i++) 'story-$i',
    ];

    test('should append pages until a short page arrives', () async {
      whenPage(1, testStories(1, 10));
      whenPage(2, testStories(11, 10));
      whenPage(3, testStories(21, 4));

      await provider.fetchStories();
      await provider.fetchNextPage();
      expect(loadedIds(), ids(20));
      expect(provider.hasMore, isTrue);

      await provider.fetchNextPage();
      expect(loadedIds(), ids(24));
      expect(provider.hasMore, isFalse);

      await provider.fetchNextPage();
      verifyNever(mockGetStories.execute(page: 4, size: 10));
    });

    test('should send one request while a page is loading', () async {
      whenPage(1, testStories(1, 10));
      whenPage(2, testStories(11, 10));
      await provider.fetchStories();

      await Future.wait([provider.fetchNextPage(), provider.fetchNextPage()]);

      verify(mockGetStories.execute(page: 2, size: 10)).called(1);
      expect(loadedIds(), ids(20));
    });

    test('should skip stories that are already in the list', () async {
      whenPage(1, testStories(1, 10));
      whenPage(2, testStories(9, 10));
      await provider.fetchStories();

      await provider.fetchNextPage();

      expect(loadedIds(), ids(18));
      expect(provider.hasMore, isTrue);
    });

    test('should keep the list on error and retry the same page', () async {
      whenPage(1, testStories(1, 10));
      when(
        mockGetStories.execute(page: 2, size: 10),
      ).thenAnswer((_) async => const Left(ConnectionFailure('No internet')));
      await provider.fetchStories();

      await provider.fetchNextPage();
      expect(loadedIds(), ids(10));
      expect(provider.loadMoreError, 'No internet');

      whenPage(2, testStories(11, 3));
      await provider.fetchNextPage();
      expect(loadedIds(), ids(13));
      expect(provider.loadMoreError, isNull);
    });

    test('should ignore a page that arrives after a refresh', () async {
      final slowPage = Completer<Either<Failure, List<Story>>>();
      whenPage(1, testStories(1, 10));
      when(mockGetStories.execute(page: 2, size: 10))
          .thenAnswer((_) => slowPage.future);
      await provider.fetchStories();

      final nextPage = provider.fetchNextPage();
      await provider.fetchStories();
      slowPage.complete(Right(testStories(11, 10)));
      await nextPage;

      expect(loadedIds(), ids(10));

      whenPage(2, testStories(11, 10));
      await provider.fetchNextPage();
      expect(loadedIds(), ids(20));
    });
  });
}
