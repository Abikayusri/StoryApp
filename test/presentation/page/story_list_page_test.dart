import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/animation/fade_slide_in.dart';
import 'package:story_app/presentation/animation/load_more_footer.dart';
import 'package:story_app/presentation/page/story_list_page.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetStoriesUsecase getStoriesUsecase;
  late List<String> tappedIds;
  late int addCalls;
  late int logoutCalls;

  setUp(() {
    getStoriesUsecase = MockGetStoriesUsecase();
    tappedIds = [];
    addCalls = 0;
    logoutCalls = 0;
  });

  Future<void> pumpPage(WidgetTester tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StoryListProvider(getStoriesUsecase: getStoriesUsecase),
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
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStoryList));
    await pumpPage(tester);

    expect(find.text('Dimas'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Dimas'));
    expect(tappedIds, [testStory.id]);
  });

  testWidgets('should show the empty message when there are no stories', (
    tester,
  ) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Right([]));
    await pumpPage(tester);

    expect(find.text('Belum ada cerita'), findsOneWidget);
  });

  testWidgets('should refetch when retry is tapped after an error', (
    tester,
  ) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Left(ConnectionFailure('No internet')));
    await pumpPage(tester);

    expect(find.text('No internet'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    verify(getStoriesUsecase.execute(page: 1, size: 10)).called(2);
  });

  testWidgets('should call onAddStory when the FAB is tapped', (tester) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Right([]));
    await pumpPage(tester);

    await tester.tap(find.byType(FloatingActionButton));

    expect(addCalls, 1);
  });

  testWidgets('should call onLogout when the logout icon is tapped', (
    tester,
  ) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => const Right([]));
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Keluar'));

    expect(logoutCalls, 1);
  });

  testWidgets('should load the next page when scrolled to the end', (
    tester,
  ) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStories(1, 10)));
    when(getStoriesUsecase.execute(page: 2, size: 10))
        .thenAnswer((_) async => Right(testStories(11, 3)));
    await pumpPage(tester);
    verifyNever(getStoriesUsecase.execute(page: 2, size: 10));

    await tester.scrollUntilVisible(find.text('User 13'), 400);

    verify(getStoriesUsecase.execute(page: 2, size: 10)).called(1);
    expect(find.byType(LoadMoreFooter), findsNothing);
  });

  testWidgets('should offer a retry when the next page fails', (tester) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStories(1, 10)));
    when(getStoriesUsecase.execute(page: 2, size: 10))
        .thenAnswer((_) async => const Left(ConnectionFailure('No internet')));
    await pumpPage(tester);

    await tester.scrollUntilVisible(find.text('Coba lagi'), 400);
    expect(find.text('No internet'), findsOneWidget);
    verify(getStoriesUsecase.execute(page: 2, size: 10)).called(1);

    when(getStoriesUsecase.execute(page: 2, size: 10))
        .thenAnswer((_) async => Right(testStories(11, 3)));
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('User 13'), 400);
    expect(find.text('No internet'), findsNothing);
  });

  testWidgets('should fade a story card in', (tester) async {
    when(getStoriesUsecase.execute(page: 1, size: 10))
        .thenAnswer((_) async => Right(testStoryList));
    await pumpPage(tester);

    double opacity() => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byType(FadeSlideIn),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    expect(opacity(), lessThan(1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(), 1);
  });
}
