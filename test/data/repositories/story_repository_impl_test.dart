import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/data/repositories/story_repository_impl.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late StoryRepositoryImpl repository;
  late MockStoryRemoteDataSource mockRemote;
  late MockAuthLocalDataSource mockLocal;

  const token = 'token-123';

  setUp(() {
    mockRemote = MockStoryRemoteDataSource();
    mockLocal = MockAuthLocalDataSource();
    repository = StoryRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
    );
    when(mockLocal.getSession()).thenAnswer((_) async => testSessionModel);
  });

  group('getStories', () {
    test('should return stories using the saved token', () async {
      when(mockRemote.getStories(token, page: 2, size: 10))
          .thenAnswer((_) async => [testStoryModel]);

      final result = await repository.getStories(page: 2, size: 10);

      expect(result.getOrElse(() => []), [testStory]);
    });

    test('should fail without calling the API when not logged in', () async {
      when(mockLocal.getSession()).thenAnswer((_) async => null);

      final result = await repository.getStories(page: 2, size: 10);

      expect(
        result,
        const Left(ServerFailure('Session expired, please log in again')),
      );
      verifyZeroInteractions(mockRemote);
    });

    test('should return ServerFailure with the API message', () async {
      when(mockRemote.getStories(token, page: 2, size: 10))
          .thenThrow(ServerException('Missing authentication'));

      expect(
        await repository.getStories(page: 2, size: 10),
        const Left(ServerFailure('Missing authentication')),
      );
    });

    test('should return ConnectionFailure when offline', () async {
      when(mockRemote.getStories(token, page: 2, size: 10))
          .thenThrow(const SocketException('offline'));

      expect(
        await repository.getStories(page: 2, size: 10),
        const Left(ConnectionFailure('Failed to connect to the network')),
      );
    });

    test('should return ConnectionFailure when the connection drops', () async {
      when(mockRemote.getStories(token, page: 2, size: 10))
          .thenThrow(http.ClientException('Connection closed'));

      expect(
        await repository.getStories(page: 2, size: 10),
        const Left(ConnectionFailure('Failed to connect to the network')),
      );
    });
  });

  test('getStoryDetail should return the story', () async {
    when(mockRemote.getStoryDetail(token, testStory.id))
        .thenAnswer((_) async => testStoryModel);

    expect(await repository.getStoryDetail(testStory.id), Right(testStory));
  });

  test('addStory should upload with the saved token and location', () async {
    when(
      mockRemote.addStory(
        token: token,
        description: 'Belajar Flutter',
        photoBytes: [1, 2, 3],
        fileName: 'photo.jpg',
        lat: -6.9,
        lon: 107.6,
      ),
    ).thenAnswer((_) async => 'success');

    final result = await repository.addStory(
      description: 'Belajar Flutter',
      photoBytes: [1, 2, 3],
      fileName: 'photo.jpg',
      lat: -6.9,
      lon: 107.6,
    );

    expect(result, const Right('success'));
  });
}
