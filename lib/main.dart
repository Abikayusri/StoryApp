import 'package:flutter/services.dart' show appFlavor;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/di/injection.dart' as di;
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';
import 'package:story_app/presentation/provider/locale_provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';
import 'package:story_app/presentation/router/app_router_delegate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const StoryApp());
}

class StoryApp extends StatefulWidget {
  const StoryApp({super.key});

  @override
  State<StoryApp> createState() => _StoryAppState();
}

class _StoryAppState extends State<StoryApp> {
  late final AuthProvider _authProvider;
  late final StoryListProvider _storyListProvider;
  late final AppRouterDelegate _routerDelegate;

  @override
  void initState() {
    super.initState();
    _authProvider = di.locator<AuthProvider>()..checkSession();
    _storyListProvider = di.locator<StoryListProvider>();
    _routerDelegate = AppRouterDelegate(
      authProvider: _authProvider,
      storyListProvider: _storyListProvider,
      canPickLocation: appFlavor != 'free',
    );
  }

  @override
  void dispose() {
    _routerDelegate.dispose();
    _authProvider.dispose();
    _storyListProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _storyListProvider),
        ChangeNotifierProvider(create: (_) => di.locator<LocaleProvider>()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (_, localeProvider, _) => MaterialApp.router(
          locale: localeProvider.locale,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          ),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerDelegate: _routerDelegate,
        ),
      ),
    );
  }
}
