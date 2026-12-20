import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/page/story_detail_page.dart';
import 'package:story_app/presentation/provider/address_provider.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetStoryDetailByIdUsecase usecase;
  late MockGetAddressUsecase addressUsecase;

  setUp(() {
    usecase = MockGetStoryDetailByIdUsecase();
    addressUsecase = MockGetAddressUsecase();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                StoryDetailProvider(getStoryDetailByIdUsecase: usecase)
                  ..fetchStory(testStory.id),
          ),
          ChangeNotifierProvider(
            create: (_) => AddressProvider(getAddressUsecase: addressUsecase),
          ),
        ],
        child: testApp(StoryDetailPage(storyId: testStory.id)),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('should show the name, description and date', (tester) async {
    when(usecase.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));
    await pumpPage(tester);

    expect(find.text('Dimas'), findsOneWidget);
    expect(find.text('Lorem Ipsum'), findsOneWidget);
    expect(find.textContaining('2022'), findsOneWidget);
  });

  testWidgets('should show the error with a retry button', (tester) async {
    when(usecase.execute(testStory.id))
        .thenAnswer((_) async => const Left(ServerFailure('Story not found')));
    await pumpPage(tester);

    expect(find.text('Story not found'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    verify(usecase.execute(testStory.id)).called(2);
  });

  testWidgets('should show the address when the marker is tapped', (
    tester,
  ) async {
    when(usecase.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));
    when(addressUsecase.execute(testStory.lat, testStory.lon))
        .thenAnswer((_) async => const Right('Bandung, Indonesia'));
    await pumpPage(tester);

    final marker = tester
        .widget<GoogleMap>(find.byType(GoogleMap))
        .markers
        .single;
    expect(marker.position, LatLng(testStory.lat!, testStory.lon!));
    expect(find.text('Tekan marker untuk melihat alamat'), findsOneWidget);

    marker.onTap!();
    await tester.pump();
    await tester.pump();
    expect(find.text('Bandung, Indonesia'), findsOneWidget);
  });

  testWidgets('should say so when the address is not found', (tester) async {
    when(usecase.execute(testStory.id))
        .thenAnswer((_) async => Right(testStory));
    when(addressUsecase.execute(testStory.lat, testStory.lon))
        .thenAnswer((_) async => const Left(ServerFailure('IO_ERROR')));
    await pumpPage(tester);

    tester.widget<GoogleMap>(find.byType(GoogleMap)).markers.single.onTap!();
    await tester.pump();
    await tester.pump();
    expect(find.text('Alamat tidak ditemukan'), findsOneWidget);
  });

  testWidgets('should hide the map when the story has no location', (
    tester,
  ) async {
    when(
      usecase.execute(testStory.id),
    ).thenAnswer((_) async => Right(testStory.copyWith(lat: null, lon: null)));
    await pumpPage(tester);

    expect(find.text('Lorem Ipsum'), findsOneWidget);
    expect(find.byType(GoogleMap), findsNothing);
  });
}
