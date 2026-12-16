import 'package:get_it/get_it.dart';
import 'package:story_app/di/data_source_injection.dart';
import 'package:story_app/di/provider_injection.dart';
import 'package:story_app/di/repository_injection.dart';
import 'package:story_app/di/shared_preferences_injection.dart';
import 'package:story_app/di/usecase_injection.dart';

final locator = GetIt.instance;

Future<void> init() async {
  initProviderInjection();
  initUsecaseInjection();
  initRepositoryInjection();
  initDataSourceInjection();
  await initSharedPreferencesInjection();
}
