import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/page/story_detail_page.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetStoryDetailByIdUsecase usecase;

  setUp(() => usecase = MockGetStoryDetailByIdUsecase());

  Future<void> pumpPage(WidgetTester tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            StoryDetailProvider(getStoryDetailByIdUsecase: usecase)
              ..fetchStory(testStory.id),
        child: testApp(StoryDetailPage(storyId: testStory.id)),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('should show the name, description and date', (tester) async {
    when(
      usecase.execute(testStory.id),
    ).thenAnswer((_) async => Right(testStory));
    await pumpPage(tester);

    expect(find.text('Dimas'), findsOneWidget);
    expect(find.text('Lorem Ipsum'), findsOneWidget);
    expect(find.textContaining('2022'), findsOneWidget);
  });

  testWidgets('should show the error with a retry button', (tester) async {
    when(
      usecase.execute(testStory.id),
    ).thenAnswer((_) async => const Left(ServerFailure('Story not found')));
    await pumpPage(tester);

    expect(find.text('Story not found'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    verify(usecase.execute(testStory.id)).called(2);
  });
}
