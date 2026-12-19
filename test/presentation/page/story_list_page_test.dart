import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/page/story_list_page.dart';
import 'package:story_app/presentation/provider/auth_provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetStoriesUsecase getStoriesUsecase;
  late MockLogoutUsecase logoutUsecase;
  late List<String> tappedIds;
  late int addCalls;
  late int logoutCalls;

  setUp(() {
    getStoriesUsecase = MockGetStoriesUsecase();
    logoutUsecase = MockLogoutUsecase();
    tappedIds = [];
    addCalls = 0;
    logoutCalls = 0;
  });

  Future<void> pumpPage(WidgetTester tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                StoryListProvider(getStoriesUsecase: getStoriesUsecase),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              loginUsecase: MockLoginUsecase(),
              registerUsecase: MockRegisterUsecase(),
              getSessionUsecase: MockGetSessionUsecase(),
              logoutUsecase: logoutUsecase,
            ),
          ),
        ],
        child: testApp(
          StoryListPage(
            onTapStory: tappedIds.add,
            onAddStory: () => addCalls++,
            onLogout: () => logoutCalls++,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('should show the stories and open the tapped one', (
    tester,
  ) async {
    when(
      getStoriesUsecase.execute(),
    ).thenAnswer((_) async => Right(testStoryList));
    await pumpPage(tester);

    expect(find.text('Dimas'), findsOneWidget);

    await tester.tap(find.text('Dimas'));
    expect(tappedIds, [testStory.id]);
  });

  testWidgets('should show the empty message when there are no stories', (
    tester,
  ) async {
    when(getStoriesUsecase.execute()).thenAnswer((_) async => const Right([]));
    await pumpPage(tester);

    expect(find.text('Belum ada cerita'), findsOneWidget);
  });

  testWidgets('should refetch when retry is tapped after an error', (
    tester,
  ) async {
    when(
      getStoriesUsecase.execute(),
    ).thenAnswer((_) async => const Left(ConnectionFailure('No internet')));
    await pumpPage(tester);

    expect(find.text('No internet'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    verify(getStoriesUsecase.execute()).called(2);
  });

  testWidgets('should call onAddStory when the FAB is tapped', (tester) async {
    when(getStoriesUsecase.execute()).thenAnswer((_) async => const Right([]));
    await pumpPage(tester);

    await tester.tap(find.byType(FloatingActionButton));

    expect(addCalls, 1);
  });

  testWidgets('should log out only after confirming', (tester) async {
    when(getStoriesUsecase.execute()).thenAnswer((_) async => const Right([]));
    when(logoutUsecase.execute()).thenAnswer((_) async {});
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(logoutCalls, 0);

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();

    verify(logoutUsecase.execute()).called(1);
    expect(logoutCalls, 1);
  });
}
