import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/di/injection.dart';
import 'package:story_app/presentation/page/add_story_page.dart';
import 'package:story_app/presentation/page/login_page.dart';
import 'package:story_app/presentation/page/logout_dialog_page.dart';
import 'package:story_app/presentation/page/pick_location_page.dart';
import 'package:story_app/presentation/page/register_page.dart';
import 'package:story_app/presentation/page/splash_page.dart';
import 'package:story_app/presentation/page/story_detail_page.dart';
import 'package:story_app/presentation/page/story_list_page.dart';
import 'package:story_app/presentation/provider/add_story_provider.dart';
import 'package:story_app/presentation/provider/address_provider.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

class AppRouterDelegate extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  final AuthProvider authProvider;
  final StoryListProvider storyListProvider;
  final bool canPickLocation;

  AppRouterDelegate({
    required this.authProvider,
    required this.storyListProvider,
    required this.canPickLocation,
  }) : _isLoggedIn = authProvider.isLoggedIn {
    authProvider.addListener(_onAuthChanged);
  }

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool? _isLoggedIn;
  bool _isRegister = false;
  String? _selectedStoryId;
  bool _isAddingStory = false;
  bool _isPickingLocation = false;
  LatLng? _pickedLocation;
  bool _isConfirmingLogout = false;

  void _onAuthChanged() {
    // AuthProvider also notifies for isLoading; only a login state change resets the stack.
    if (authProvider.isLoggedIn == _isLoggedIn) return;
    _isLoggedIn = authProvider.isLoggedIn;
    _isRegister = false;
    _selectedStoryId = null;
    _closeAddStory();
    _isConfirmingLogout = false;
    notifyListeners();
  }

  @override
  void dispose() {
    authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = switch (_isLoggedIn) {
      null => [
        const MaterialPage(key: ValueKey('splash'), child: SplashPage()),
      ],
      false => _loggedOutStack,
      true => _loggedInStack,
    };

    return Navigator(
      key: navigatorKey,
      pages: pages,
      onDidRemovePage: _onDidRemovePage,
    );
  }

  List<Page> get _loggedOutStack => [
    MaterialPage(
      key: const ValueKey('login'),
      child: LoginPage(
        onRegister: () {
          _isRegister = true;
          notifyListeners();
        },
      ),
    ),
    if (_isRegister)
      MaterialPage(
        key: const ValueKey('register'),
        child: RegisterPage(
          onRegistered: _closeRegister,
          onLogin: _closeRegister,
        ),
      ),
  ];

  List<Page> get _loggedInStack => [
    MaterialPage(
      key: const ValueKey('stories'),
      child: StoryListPage(
        onTapStory: (id) {
          _selectedStoryId = id;
          notifyListeners();
        },
        onAddStory: () {
          _isAddingStory = true;
          notifyListeners();
        },
        onLogout: () {
          _isConfirmingLogout = true;
          notifyListeners();
        },
      ),
    ),
    if (_selectedStoryId case final id?)
      MaterialPage(
        key: ValueKey('story-$id'),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => locator<StoryDetailProvider>()..fetchStory(id),
            ),
            ChangeNotifierProvider(create: (_) => locator<AddressProvider>()),
          ],
          child: StoryDetailPage(storyId: id),
        ),
      ),
    if (_isAddingStory)
      MaterialPage(
        key: const ValueKey('add-story'),
        child: ChangeNotifierProvider(
          create: (_) => locator<AddStoryProvider>(),
          child: AddStoryPage(
            location: _pickedLocation,
            onPickLocation: canPickLocation ? _openLocationPicker : null,
            onRemoveLocation: () {
              _pickedLocation = null;
              notifyListeners();
            },
            onUploaded: () {
              _closeAddStory();
              notifyListeners();
              storyListProvider.fetchStories();
            },
          ),
        ),
      ),
    if (_isPickingLocation)
      MaterialPage(
        key: const ValueKey('pick-location'),
        child: ChangeNotifierProvider(
          create: (_) => locator<AddressProvider>(),
          child: PickLocationPage(
            initialLocation: _pickedLocation,
            onPicked: (location) {
              _pickedLocation = location;
              _isPickingLocation = false;
              notifyListeners();
            },
          ),
        ),
      ),
    if (_isConfirmingLogout)
      LogoutDialogPage(
        key: const ValueKey('logout'),
        onCancel: () {
          _isConfirmingLogout = false;
          notifyListeners();
        },
        onConfirm: authProvider.signOut,
      ),
  ];

  void _closeRegister() {
    _isRegister = false;
    notifyListeners();
  }

  void _openLocationPicker() {
    _isPickingLocation = true;
    notifyListeners();
  }

  void _closeAddStory() {
    _isAddingStory = false;
    _isPickingLocation = false;
    _pickedLocation = null;
  }

  // Runs for back gestures and for pages dropped by a rebuild; only the first changes state.
  void _onDidRemovePage(Page<Object?> page) {
    final key = page.key;
    if (key == const ValueKey('register') && _isRegister) {
      _isRegister = false;
    } else if (key == const ValueKey('pick-location') && _isPickingLocation) {
      _isPickingLocation = false;
    } else if (key == const ValueKey('add-story') && _isAddingStory) {
      _closeAddStory();
    } else if (key == const ValueKey('logout') && _isConfirmingLogout) {
      _isConfirmingLogout = false;
    } else if (key == ValueKey('story-$_selectedStoryId')) {
      _selectedStoryId = null;
    } else {
      return;
    }
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}
