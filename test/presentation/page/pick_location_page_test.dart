import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/presentation/page/pick_location_page.dart';
import 'package:story_app/presentation/provider/address_provider.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  const bandung = LatLng(-6.9, 107.6);
  late MockGetAddressUsecase usecase;
  late List<LatLng> picked;

  setUp(() {
    usecase = MockGetAddressUsecase();
    picked = [];
    when(usecase.execute(bandung.latitude, bandung.longitude))
        .thenAnswer((_) async => const Right('Bandung, Indonesia'));
  });

  Future<void> pumpPage(WidgetTester tester, {LatLng? initial}) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AddressProvider(getAddressUsecase: usecase),
        child: testApp(
          PickLocationPage(initialLocation: initial, onPicked: picked.add),
        ),
      ),
    );
  }

  GoogleMap map(WidgetTester tester) => tester.widget(find.byType(GoogleMap));

  testWidgets('should not confirm before a location is picked', (tester) async {
    await pumpPage(tester);

    expect(map(tester).markers, isEmpty);
    expect(find.text('Tekan peta untuk memilih lokasi'), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(picked, isEmpty);
  });

  testWidgets('should mark the tapped place and return it', (tester) async {
    await pumpPage(tester);

    map(tester).onTap!(bandung);
    await tester.pump();
    await tester.pump();

    expect(map(tester).markers.single.position, bandung);
    expect(find.text('Bandung, Indonesia'), findsOneWidget);

    await tester.tap(find.text('Pakai lokasi ini'));
    expect(picked, [bandung]);
  });

  testWidgets('should start from the location picked before', (tester) async {
    await pumpPage(tester, initial: bandung);

    expect(map(tester).initialCameraPosition.target, bandung);
    expect(map(tester).markers.single.position, bandung);

    map(tester).markers.single.onTap!();
    await tester.pump();
    await tester.pump();
    expect(find.text('Bandung, Indonesia'), findsOneWidget);
  });
}
