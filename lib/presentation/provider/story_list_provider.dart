import 'package:flutter/foundation.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/usecase/story/get_stories_usecase.dart';

class StoryListProvider extends ChangeNotifier {
  static const pageSize = 10;

  final GetStoriesUsecase getStoriesUsecase;

  StoryListProvider({required this.getStoriesUsecase});

  ResultState<List<Story>> _state = const ResultInitial();
  ResultState<List<Story>> get state => _state;

  bool _hasMore = false;
  bool get hasMore => _hasMore;

  String? _loadMoreError;
  String? get loadMoreError => _loadMoreError;

  int _page = 1;
  bool _isLoadingMore = false;

  // Changes on every refresh, so a slower response from before it is ignored.
  int _refreshId = 0;

  Future<void> fetchStories() async {
    final refreshId = ++_refreshId;
    _state = const ResultLoading();
    _isLoadingMore = false;
    _loadMoreError = null;
    notifyListeners();

    final result = await getStoriesUsecase.execute(page: 1, size: pageSize);
    if (refreshId != _refreshId) return;

    _state = result.fold((failure) => ResultError(failure.message), (stories) {
      _page = 1;
      _hasMore = stories.length == pageSize;
      return ResultLoaded(stories);
    });
    notifyListeners();
  }

  Future<void> fetchNextPage() async {
    final current = _state;
    if (current is! ResultLoaded<List<Story>> || !_hasMore || _isLoadingMore) {
      return;
    }

    final refreshId = _refreshId;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    final result = await getStoriesUsecase.execute(
      page: _page + 1,
      size: pageSize,
    );
    if (refreshId != _refreshId) return;

    _isLoadingMore = false;
    result.fold((failure) => _loadMoreError = failure.message, (stories) {
      _page++;
      _hasMore = stories.length == pageSize;
      // New uploads push older stories to the next page, so some can come twice.
      final loadedIds = {for (final story in current.data) story.id};
      _state = ResultLoaded([
        ...current.data,
        ...stories.where((story) => !loadedIds.contains(story.id)),
      ]);
    });
    notifyListeners();
  }
}
