import 'package:geocoding/geocoding.dart';
import 'package:story_app/data/repositories/auth_repository_impl.dart';
import 'package:story_app/data/repositories/location_repository_impl.dart';
import 'package:story_app/data/repositories/story_repository_impl.dart';
import 'package:story_app/di/injection.dart';
import 'package:story_app/domain/repositories/auth_repository.dart';
import 'package:story_app/domain/repositories/location_repository.dart';
import 'package:story_app/domain/repositories/story_repository.dart';

void initRepositoryInjection() {
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );
  locator.registerLazySingleton<StoryRepository>(
    () => StoryRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );
  locator.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(geocoding: Geocoding()),
  );
}
