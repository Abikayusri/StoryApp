import 'package:flutter/foundation.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/usecase/story/get_story_detail_by_id_usecase.dart';

class StoryDetailProvider extends ChangeNotifier {
  final GetStoryDetailByIdUsecase getStoryDetailByIdUsecase;

  StoryDetailProvider({required this.getStoryDetailByIdUsecase});

  ResultState<Story> _state = const ResultInitial();
  ResultState<Story> get state => _state;

  Future<void> fetchStory(String id) async {
    _state = const ResultLoading();
    notifyListeners();

    final result = await getStoryDetailByIdUsecase.execute(id);
    _state = result.fold(
      (failure) => ResultError(failure.message),
      (story) => ResultLoaded(story),
    );
    notifyListeners();
  }
}
