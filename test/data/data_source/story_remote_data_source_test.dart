import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:story_app/common/constant.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/data/data_source/story_remote_data_source.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';
import '../../json_reader.dart';

void main() {
  late StoryRemoteDataSourceImpl dataSource;
  late MockHttpClient mockHttpClient;

  const token = 'token-123';
  const authHeader = {'Authorization': 'Bearer $token'};

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = StoryRemoteDataSourceImpl(client: mockHttpClient);
  });

  group('getStories', () {
    final url = Uri.parse('$baseUrl/stories?page=2&size=10');

    test('should return the requested page with the bearer token', () async {
      when(mockHttpClient.get(url, headers: authHeader)).thenAnswer(
        (_) async => http.Response(readJson('dummy_data/stories.json'), 200),
      );

      final result = await dataSource.getStories(token, page: 2, size: 10);

      expect(result, [testStoryModel]);
    });

    test('should throw ServerException when token is invalid', () async {
      when(mockHttpClient.get(url, headers: authHeader)).thenAnswer(
        (_) async => http.Response(
          '{"error":true,"message":"Missing authentication"}',
          401,
        ),
      );

      expect(
        () => dataSource.getStories(token, page: 2, size: 10),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('getStoryDetail', () {
    test('should return story for the given id', () async {
      when(
        mockHttpClient.get(
          Uri.parse('$baseUrl/stories/${testStoryModel.id}'),
          headers: authHeader,
        ),
      ).thenAnswer(
        (_) async =>
            http.Response(readJson('dummy_data/story_detail.json'), 200),
      );

      final result = await dataSource.getStoryDetail(token, testStoryModel.id);

      expect(result, testStoryModel);
    });
  });

  group('addStory', () {
    http.StreamedResponse streamed(String body, int status) =>
        http.StreamedResponse(Stream.value(utf8.encode(body)), status);

    test(
      'should send a multipart request with token, text and photo',
      () async {
        when(mockHttpClient.send(any)).thenAnswer(
          (_) async => streamed('{"error":false,"message":"success"}', 201),
        );

        final result = await dataSource.addStory(
          token: token,
          description: 'Belajar Flutter',
          photoBytes: [1, 2, 3],
          fileName: 'photo.jpg',
        );

        expect(result, 'success');
        final request =
            verify(mockHttpClient.send(captureAny)).captured.single
                as http.MultipartRequest;
        expect(request.url, Uri.parse('$baseUrl/stories'));
        expect(request.headers['Authorization'], 'Bearer $token');
        expect(request.fields['description'], 'Belajar Flutter');
        expect(request.fields.keys, isNot(contains('lat')));
        expect(request.files.single.field, 'photo');
        expect(request.files.single.filename, 'photo.jpg');
      },
    );

    test('should send the location when it is picked', () async {
      when(mockHttpClient.send(any)).thenAnswer(
        (_) async => streamed('{"error":false,"message":"success"}', 201),
      );

      await dataSource.addStory(
        token: token,
        description: 'Belajar Flutter',
        photoBytes: [1, 2, 3],
        fileName: 'photo.jpg',
        lat: -6.9,
        lon: 107.6,
      );

      final request =
          verify(mockHttpClient.send(captureAny)).captured.single
              as http.MultipartRequest;
      expect(request.fields['lat'], '-6.9');
      expect(request.fields['lon'], '107.6');
    });

    test('should throw ServerException when the photo is too large', () async {
      when(mockHttpClient.send(any)).thenAnswer(
        (_) async => streamed(
          '{"error":true,"message":"Payload content length greater than maximum allowed: 1000000"}',
          413,
        ),
      );

      expect(
        () => dataSource.addStory(
          token: token,
          description: 'Belajar Flutter',
          photoBytes: [1, 2, 3],
          fileName: 'photo.jpg',
        ),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
