import 'package:http/http.dart' as http;
import 'package:story_app/common/constant.dart';
import 'package:story_app/data/data_source/api_response.dart';
import 'package:story_app/data/models/session_model.dart';

abstract class AuthRemoteDataSource {
  Future<String> register({
    required String name,
    required String email,
    required String password,
  });

  Future<SessionModel> login({required String email, required String password});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/register'),
      body: {'name': name, 'email': email, 'password': password},
    );

    return decodeResponse(response)['message'];
  }

  @override
  Future<SessionModel> login({
    required String email,
    required String password,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/login'),
      body: {'email': email, 'password': password},
    );

    return SessionModel.fromJson(decodeResponse(response)['loginResult']);
  }
}
