import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/di/injection.dart';
import 'package:story_app/domain/entities/session.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/page/add_story_page.dart';
import 'package:story_app/presentation/page/login_page.dart';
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
import 'package:story_app/presentation/router/app_router_delegate.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

// pumpAndSettle never returns here: the network photo placeholder spins forever in tests.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  late MockGetSessionUsecase getSessionUsecase;
  late MockLoginUsecase loginUsecase;
  late MockLogoutUsecase logoutUsecase;
  late MockGetStoriesUsecase getStoriesUsecase;
  late MockGetStoryDetailByIdUsecase getStoryDetailUsecase;
  late MockAddStoryUsecase addStoryUsecase;
  late MockGetAddressUsecase getAddressUsecase;
  late AuthProvider authProvider;
  late AppRouterDelegate delegate;

  AppRouterDelegate createDelegate({bool canPickLocation = true}) =>
      AppRouterDelegate(
        authProvider: authProvider,
        storyListProvider: StoryListProvider(
          getStoriesUsecase: getStoriesUsecase,
        ),
        canPickLocation: canPickLocation,
      );

  setUp(() {
    getSessionUsecase = MockGetSessionUsecase();
    loginUsecase = MockLoginUsecase();
    logoutUsecase = MockLogoutUsecase();
    getStoriesUsecase = MockGetStoriesUsecase();
    getStoryDetailUsecase = MockGetStoryDetailByIdUsecase();
    addStoryUsecase = MockAddStoryUsecase();
    getAddressUsecase = MockGetAddressUsecase();

    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStoryList));
    when(getStoryDetailUsecase.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));
    when(logoutUsecase.execute()).thenAnswer((_) async {});

    locator.registerFactory(
      () =>
          StoryDetailProvider(getStoryDetailByIdUsecase: getStoryDetailUsecase),
    );
    locator.registerFactory(
      () => AddStoryProvider(addStoryUsecase: addStoryUsecase),
    );
    locator.registerFactory(
      () => AddressProvider(getAddressUsecase: getAddressUsecase),
    );

    authProvider = AuthProvider(
      loginUsecase: loginUsecase,
      registerUsecase: MockRegisterUsecase(),
      getSessionUsecase: getSessionUsecase,
      logoutUsecase: logoutUsecase,
    );
    delegate = createDelegate();
  });

  tearDown(() async {
    delegate.dispose();
    await locator.reset();
  });

  Future<void> pumpApp(WidgetTester tester, {Session? session}) async {
    usePhoneViewport(tester);
    when(getSessionUsecase.execute()).thenAnswer((_) async => session);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: delegate.storyListProvider),
        ],
        child: MaterialApp.router(
          locale: const Locale('id'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerDelegate: delegate,
        ),
      ),
    );
    expect(find.byType(SplashPage), findsOneWidget);
    await authProvider.checkSession();
    await settle(tester);
  }

  Future<bool> pressBack(WidgetTester tester) async {
    final handled = await delegate.popRoute();
    await settle(tester);
    return handled;
  }

  testWidgets('should show login when there is no saved session', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('should open register and go back to login', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await settle(tester);
    expect(find.byType(RegisterPage), findsOneWidget);

    expect(await pressBack(tester), isTrue);
    expect(find.byType(RegisterPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('should not return to login when back is pressed after login', (
    tester,
  ) async {
    when(loginUsecase.execute(email: 'user@mail.com', password: 'password123'))
        .thenAnswer((_) async => const Right(testSession));
    await pumpApp(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'user@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.byType(FilledButton));
    await settle(tester);

    expect(find.byType(StoryListPage), findsOneWidget);
    expect(await pressBack(tester), isFalse);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('should open the detail and go back to the list', (tester) async {
    await pumpApp(tester, session: testSession);

    await tester.tap(find.text('Dimas'));
    await settle(tester);
    expect(find.byType(StoryDetailPage), findsOneWidget);
    expect(find.text('Lorem Ipsum'), findsOneWidget);

    expect(await pressBack(tester), isTrue);
    expect(find.byType(StoryDetailPage), findsNothing);
    expect(find.byType(StoryListPage), findsOneWidget);
  });

  testWidgets(
    'should leave the upload page and refresh the list after upload',
    (tester) async {
      final photo = File('${Directory.systemTemp.path}/router_test.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      addTearDown(() => photo.existsSync() ? photo.deleteSync() : null);
      when(
        addStoryUsecase.execute(
          description: 'Halo',
          photoBytes: anyNamed('photoBytes'),
          fileName: anyNamed('fileName'),
        ),
      ).thenAnswer((_) async => const Right('Story created successfully'));
      await pumpApp(tester, session: testSession);

      await tester.tap(find.byType(FloatingActionButton));
      await settle(tester);
      expect(find.byType(AddStoryPage), findsOneWidget);

      tester
          .element(find.byType(AddStoryPage))
          .read<AddStoryProvider>()
          .setImage(XFile(photo.path));
      await tester.enterText(find.byType(TextFormField), 'Halo');
      await tester.runAsync(() async {
        await tester.tap(find.byType(FilledButton));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await settle(tester);

      expect(find.byType(AddStoryPage), findsNothing);
      expect(find.byType(StoryListPage), findsOneWidget);
      verify(getStoriesUsecase.execute(page: 1, size: 10)).called(2);
      expect(await pressBack(tester), isFalse);
    },
  );

  testWidgets('should bring the picked location back to the upload page', (
    tester,
  ) async {
    when(getAddressUsecase.execute(-6.9, 107.6))
        .thenAnswer((_) async => const Right('Bandung'));
    await pumpApp(tester, session: testSession);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField), 'Halo');

    Future<void> openPicker(String label) async {
      await tester.tap(find.text(label));
      await settle(tester);
      expect(find.byType(PickLocationPage), findsOneWidget);
    }

    await openPicker('Tambah lokasi (opsional)');
    tester.widget<GoogleMap>(find.byType(GoogleMap)).onTap!(
      const LatLng(-6.9, 107.6),
    );
    await settle(tester);
    await tester.tap(find.text('Pakai lokasi ini'));
    await settle(tester);

    expect(find.byType(PickLocationPage), findsNothing);
    expect(find.text('-6.90000, 107.60000'), findsOneWidget);
    expect(find.text('Halo'), findsOneWidget);

    await openPicker('Lokasi ditambahkan');
    expect(await pressBack(tester), isTrue);
    expect(find.byType(PickLocationPage), findsNothing);
    expect(find.text('-6.90000, 107.60000'), findsOneWidget);

    expect(await pressBack(tester), isTrue);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    expect(find.text('Tambah lokasi (opsional)'), findsOneWidget);
  });

  testWidgets('should not offer a location in the free version', (
    tester,
  ) async {
    delegate.dispose();
    delegate = createDelegate(canPickLocation: false);
    await pumpApp(tester, session: testSession);

    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);

    expect(find.byType(AddStoryPage), findsOneWidget);
    expect(find.text('Tambah lokasi (opsional)'), findsNothing);
  });

  testWidgets(
    'should not return to the list when back is pressed after logout',
    (tester) async {
      await pumpApp(tester, session: testSession);

      await tester.tap(find.text('Dimas'));
      await settle(tester);
      await pressBack(tester);

      await tester.tap(find.byTooltip('Keluar'));
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await settle(tester);

      expect(find.byType(LoginPage), findsOneWidget);
      expect(await pressBack(tester), isFalse);
      expect(find.byType(StoryListPage), findsNothing);
    },
  );

  testWidgets('should stay logged in when the logout dialog is dismissed', (
    tester,
  ) async {
    await pumpApp(tester, session: testSession);

    Future<void> openDialog() async {
      await tester.tap(find.byTooltip('Keluar'));
      await settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
    }

    await openDialog();
    await tester.tap(find.text('Batal'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);

    await openDialog();
    expect(await pressBack(tester), isTrue);
    expect(find.byType(AlertDialog), findsNothing);

    await openDialog();
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);

    expect(find.byType(StoryListPage), findsOneWidget);
    verifyNever(logoutUsecase.execute());
  });

  test('should not navigate imperatively anywhere in lib', () {
    final imperative = RegExp(
      r'Navigator\.(of|push|pop|maybePop|canPop)|MaterialPageRoute|showDialog',
    );
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => imperative.hasMatch(file.readAsStringSync()))
        .map((file) => file.path);

    expect(offenders, isEmpty);
  });
}
