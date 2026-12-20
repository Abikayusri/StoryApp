import 'package:freezed_annotation/freezed_annotation.dart';

part 'result_state.freezed.dart';

@freezed
sealed class ResultState<T> with _$ResultState<T> {
  const factory ResultState.initial() = ResultInitial<T>;

  const factory ResultState.loading() = ResultLoading<T>;

  const factory ResultState.loaded(T data) = ResultLoaded<T>;

  const factory ResultState.error(String message) = ResultError<T>;
}
