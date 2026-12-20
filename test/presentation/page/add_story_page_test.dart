import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:story_app/presentation/page/add_story_page.dart';
import 'package:story_app/presentation/provider/add_story_provider.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockAddStoryUsecase usecase;
  late AddStoryProvider provider;
  late int uploadedCalls;
  late int pickCalls;
  late int removeCalls;
  late File photo;

  setUp(() {
    usecase = MockAddStoryUsecase();
    provider = AddStoryProvider(addStoryUsecase: usecase);
    uploadedCalls = 0;
    pickCalls = 0;
    removeCalls = 0;
    photo = File('${Directory.systemTemp.path}/add_story_page_test.jpg')
      ..writeAsBytesSync([1, 2, 3]);
  });

  tearDown(() {
    if (photo.existsSync()) photo.deleteSync();
  });

  Future<void> pumpPage(WidgetTester tester, {LatLng? location}) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: testApp(
          AddStoryPage(
            location: location,
            onPickLocation: () => pickCalls++,
            onRemoveLocation: () => removeCalls++,
            onUploaded: () => uploadedCalls++,
          ),
        ),
      ),
    );
  }

  testWidgets('should ask for a photo before uploading', (tester) async {
    await pumpPage(tester);

    expect(find.text('Belum ada foto'), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Pilih foto dulu'), findsOneWidget);
    verifyZeroInteractions(usecase);
  });

  testWidgets('should require a description', (tester) async {
    provider.setImage(XFile(photo.path));
    await pumpPage(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Wajib diisi'), findsOneWidget);
    verifyZeroInteractions(usecase);
  });

  testWidgets('should upload with the location and call onUploaded', (
    tester,
  ) async {
    when(
      usecase.execute(
        description: 'Halo',
        photoBytes: anyNamed('photoBytes'),
        fileName: 'add_story_page_test.jpg',
        lat: -6.9,
        lon: 107.6,
      ),
    ).thenAnswer((_) async => const Right('Story created successfully'));
    provider.setImage(XFile(photo.path));
    await pumpPage(tester, location: const LatLng(-6.9, 107.6));

    await tester.enterText(find.byType(TextFormField), 'Halo');
    await tester.runAsync(() async {
      await tester.tap(find.byType(FilledButton));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(uploadedCalls, 1);
    expect(find.text('Cerita berhasil diunggah'), findsOneWidget);
  });

  testWidgets('should open the location picker', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Tambah lokasi (opsional)'));

    expect(pickCalls, 1);
  });

  testWidgets('should show the picked location and remove it', (tester) async {
    await pumpPage(tester, location: const LatLng(-6.9, 107.6));
    expect(find.text('-6.90000, 107.60000'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus lokasi'));

    expect(removeCalls, 1);
    expect(pickCalls, 0);
  });
}
