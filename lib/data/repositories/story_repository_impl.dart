import 'dart:io';
import 'dart:isolate';

import 'package:dartz/dartz.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/common/image_compressor.dart';
import 'package:story_app/data/data_source/auth_local_data_source.dart';
import 'package:story_app/data/data_source/story_remote_data_source.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/domain/repositories/story_repository.dart';

class StoryRepositoryImpl implements StoryRepository {
  final StoryRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  StoryRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Story>>> getStories({
    required int page,
    required int size,
  }) {
    return _withToken((token) async {
      final stories = await remoteDataSource.getStories(
        token,
        page: page,
        size: size,
      );
      return stories.map((story) => story.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, Story>> getStoryDetail(String id) {
    return _withToken((token) async {
      final story = await remoteDataSource.getStoryDetail(token, id);
      return story.toEntity();
    });
  }

  @override
  Future<Either<Failure, String>> addStory({
    required String description,
    required List<int> photoBytes,
    required String fileName,
    double? lat,
    double? lon,
  }) {
    return _withToken((token) async {
      // Decoding a full-size photo is slow, so keep it off the UI thread.
      final compressed = await Isolate.run(() => compressImage(photoBytes));
      return remoteDataSource.addStory(
        token: token,
        description: description,
        photoBytes: compressed,
        fileName: fileName,
        lat: lat,
        lon: lon,
      );
    });
  }

  Future<Either<Failure, T>> _withToken<T>(
    Future<T> Function(String token) request,
  ) async {
    final session = await localDataSource.getSession();
    if (session == null) {
      return const Left(ServerFailure('Session expired, please log in again'));
    }

    try {
      return Right(await request(session.token));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on SocketException {
      return const Left(ConnectionFailure('Failed to connect to the network'));
    }
  }
}
