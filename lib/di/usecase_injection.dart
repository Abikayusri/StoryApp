import 'package:story_app/di/injection.dart';
import 'package:story_app/domain/usecase/auth/get_session_usecase.dart';
import 'package:story_app/domain/usecase/auth/login_usecase.dart';
import 'package:story_app/domain/usecase/auth/logout_usecase.dart';
import 'package:story_app/domain/usecase/auth/register_usecase.dart';
import 'package:story_app/domain/usecase/location/get_address_usecase.dart';
import 'package:story_app/domain/usecase/story/add_story_usecase.dart';
import 'package:story_app/domain/usecase/story/get_stories_usecase.dart';
import 'package:story_app/domain/usecase/story/get_story_detail_by_id_usecase.dart';

void initUsecaseInjection() {
  locator.registerLazySingleton(() => GetSessionUsecase(locator()));
  locator.registerLazySingleton(() => LoginUsecase(locator()));
  locator.registerLazySingleton(() => LogoutUsecase(locator()));
  locator.registerLazySingleton(() => RegisterUsecase(locator()));
  locator.registerLazySingleton(() => AddStoryUsecase(locator()));
  locator.registerLazySingleton(() => GetStoriesUsecase(locator()));
  locator.registerLazySingleton(() => GetStoryDetailByIdUsecase(locator()));
  locator.registerLazySingleton(() => GetAddressUsecase(locator()));
}
