import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:story_app/common/constant.dart';
import 'package:story_app/common/exception.dart';
import 'package:story_app/data/data_source/auth_remote_data_source.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';
import '../../json_reader.dart';

void main() {
  late AuthRemoteDataSourceImpl dataSource;
  late MockHttpClient mockHttpClient;

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = AuthRemoteDataSourceImpl(client: mockHttpClient);
  });

  group('register', () {
    final url = Uri.parse('$baseUrl/register');

    test('should return message when status is 201', () async {
      when(mockHttpClient.post(url, body: anyNamed('body'))).thenAnswer(
        (_) async =>
            http.Response('{"error":false,"message":"User Created"}', 201),
      );

      final result = await dataSource.register(
        name: 'Arif',
        email: 'arif@mail.com',
        password: 'password123',
      );

      expect(result, 'User Created');
      verify(
        mockHttpClient.post(
          url,
          body: {
            'name': 'Arif',
            'email': 'arif@mail.com',
            'password': 'password123',
          },
        ),
      );
    });

    test('should throw ServerException with the API message', () async {
      when(mockHttpClient.post(url, body: anyNamed('body'))).thenAnswer(
        (_) async => http.Response(
          '{"error":true,"message":"Email is already taken"}',
          400,
        ),
      );

      expect(
        () => dataSource.register(
          name: 'Arif',
          email: 'arif@mail.com',
          password: 'password123',
        ),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Email is already taken',
          ),
        ),
      );
    });
  });

  group('login', () {
    final url = Uri.parse('$baseUrl/login');

    test('should return session when status is 200', () async {
      when(mockHttpClient.post(url, body: anyNamed('body'))).thenAnswer(
        (_) async => http.Response(readJson('dummy_data/login.json'), 200),
      );

      final result = await dataSource.login(
        email: 'arif@mail.com',
        password: 'password123',
      );

      expect(result, testSessionModel);
    });

    test('should throw ServerException when password is wrong', () async {
      when(mockHttpClient.post(url, body: anyNamed('body'))).thenAnswer(
        (_) async =>
            http.Response('{"error":true,"message":"Invalid password"}', 401),
      );

      expect(
        () => dataSource.login(email: 'arif@mail.com', password: 'wrong'),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
