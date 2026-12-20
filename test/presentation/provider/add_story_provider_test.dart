import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/presentation/provider/add_story_provider.dart';

import '../../helpers/test_helper.mocks.dart';

void main() {
  late AddStoryProvider provider;
  late MockAddStoryUsecase mockAddStory;

  late Directory tempDir;
  late XFile image;

  setUp(() {
    // A real file, like image_picker returns; in-memory XFiles have no name.
    tempDir = Directory.systemTemp.createTempSync('add_story_test');
    final file = File('${tempDir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);
    image = XFile(file.path);
    mockAddStory = MockAddStoryUsecase();
    provider = AddStoryProvider(addStoryUsecase: mockAddStory);
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  void stubUpload(Future<Either<Failure, String>> Function() answer) {
    when(
      mockAddStory.execute(
        description: 'Belajar Flutter',
        photoBytes: [1, 2, 3],
        fileName: 'photo.jpg',
        lat: -6.9,
        lon: 107.6,
      ),
    ).thenAnswer((_) => answer());
  }

  test('setImage should store the picked photo', () {
    provider.setImage(image);

    expect(provider.image, image);
  });

  test('upload should do nothing when no photo is picked', () async {
    final error = await provider.upload('Belajar Flutter');

    expect(error, isNull);
    verifyZeroInteractions(mockAddStory);
  });

  test('upload should send the photo and clear it on success', () async {
    stubUpload(() async => const Right('success'));
    provider.setImage(image);

    final future = provider.upload('Belajar Flutter', lat: -6.9, lon: 107.6);
    expect(provider.isUploading, true);
    final error = await future;

    expect(error, isNull);
    expect(provider.image, isNull);
    expect(provider.isUploading, false);
  });

  test(
    'upload should keep the photo and return the message on failure',
    () async {
      stubUpload(() async => const Left(ConnectionFailure('No internet')));
      provider.setImage(image);

      final error = await provider.upload(
        'Belajar Flutter',
        lat: -6.9,
        lon: 107.6,
      );

      expect(error, 'No internet');
      expect(provider.image, image);
      expect(provider.isUploading, false);
    },
  );

  test('upload should finish quietly when the page was closed', () async {
    stubUpload(() async => const Right('success'));
    provider.setImage(image);

    final future = provider.upload('Belajar Flutter', lat: -6.9, lon: 107.6);
    provider.dispose();

    expect(await future, isNull);
  });
}
