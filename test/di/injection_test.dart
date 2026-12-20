import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_app/di/injection.dart' as di;
import 'package:story_app/presentation/provider/add_story_provider.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';
import 'package:story_app/presentation/provider/locale_provider.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => di.locator.reset());

  test(
    'every provider should resolve with its whole dependency chain',
    () async {
      await di.init();

      expect(di.locator<AuthProvider>(), isA<AuthProvider>());
      expect(di.locator<StoryListProvider>(), isA<StoryListProvider>());
      expect(di.locator<StoryDetailProvider>(), isA<StoryDetailProvider>());
      expect(di.locator<AddStoryProvider>(), isA<AddStoryProvider>());
      expect(di.locator<LocaleProvider>(), isA<LocaleProvider>());
    },
  );
}
