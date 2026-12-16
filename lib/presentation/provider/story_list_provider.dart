import 'package:flutter/foundation.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/usecase/story/get_stories_usecase.dart';

class StoryListProvider extends ChangeNotifier {
  final GetStoriesUsecase getStoriesUsecase;

  StoryListProvider({required this.getStoriesUsecase});

  ResultState<List<Story>> _state = const ResultInitial();
  ResultState<List<Story>> get state => _state;

  Future<void> fetchStories() async {
    _state = const ResultLoading();
    notifyListeners();

    final result = await getStoriesUsecase.execute();
    _state = result.fold(
      (failure) => ResultError(failure.message),
      (stories) => ResultLoaded(stories),
    );

    notifyListeners();
  }
}
