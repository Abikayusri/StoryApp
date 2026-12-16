import 'package:story_app/data/data_source/auth_local_data_source.dart';
import 'package:story_app/data/data_source/auth_remote_data_source.dart';
import 'package:story_app/data/data_source/story_remote_data_source.dart';
import 'package:story_app/di/injection.dart';

void initDataSourceInjection() {
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: locator()),
  );
  locator.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(preferences: locator()),
  );
  locator.registerLazySingleton<StoryRemoteDataSource>(
    () => StoryRemoteDataSourceImpl(client: locator()),
  );
}
