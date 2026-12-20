import 'package:story_app/di/injection.dart';
import 'package:story_app/presentation/provider/add_story_provider.dart';
import 'package:story_app/presentation/provider/address_provider.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';
import 'package:story_app/presentation/provider/locale_provider.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

void initProviderInjection() {
  locator.registerFactory(
    () => AuthProvider(
      loginUsecase: locator(),
      registerUsecase: locator(),
      getSessionUsecase: locator(),
      logoutUsecase: locator(),
    ),
  );
  locator.registerFactory(
    () => StoryListProvider(getStoriesUsecase: locator()),
  );
  locator.registerFactory(
    () => StoryDetailProvider(getStoryDetailByIdUsecase: locator()),
  );
  locator.registerFactory(() => AddStoryProvider(addStoryUsecase: locator()));
  locator.registerFactory(() => AddressProvider(getAddressUsecase: locator()));
  locator.registerFactory(() => LocaleProvider(preferences: locator()));
}
