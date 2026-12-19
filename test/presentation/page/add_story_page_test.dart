import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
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
  late File photo;

  setUp(() {
    usecase = MockAddStoryUsecase();
    provider = AddStoryProvider(addStoryUsecase: usecase);
    uploadedCalls = 0;
    photo = File('${Directory.systemTemp.path}/add_story_page_test.jpg')
      ..writeAsBytesSync([1, 2, 3]);
  });

  tearDown(() {
    if (photo.existsSync()) photo.deleteSync();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: testApp(AddStoryPage(onUploaded: () => uploadedCalls++)),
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

  testWidgets('should upload and call onUploaded', (tester) async {
    when(
      usecase.execute(
        description: 'Halo',
        photoBytes: anyNamed('photoBytes'),
        fileName: 'add_story_page_test.jpg',
      ),
    ).thenAnswer((_) async => const Right('Story created successfully'));
    provider.setImage(XFile(photo.path));
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField), 'Halo');
    await tester.runAsync(() async {
      await tester.tap(find.byType(FilledButton));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(uploadedCalls, 1);
    expect(find.text('Cerita berhasil diunggah'), findsOneWidget);
  });
}
