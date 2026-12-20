import 'package:http/http.dart' as http;
import 'package:story_app/common/constant.dart';
import 'package:story_app/data/data_source/api_response.dart';
import 'package:story_app/data/models/story_model.dart';

abstract class StoryRemoteDataSource {
  Future<List<StoryModel>> getStories(
    String token, {
    required int page,
    required int size,
  });

  Future<StoryModel> getStoryDetail(String token, String id);

  Future<String> addStory({
    required String token,
    required String description,
    required List<int> photoBytes,
    required String fileName,
    double? lat,
    double? lon,
  });
}

class StoryRemoteDataSourceImpl implements StoryRemoteDataSource {
  final http.Client client;

  StoryRemoteDataSourceImpl({required this.client});

  Map<String, String> _authHeader(String token) => {
    'Authorization': 'Bearer $token',
  };

  @override
  Future<List<StoryModel>> getStories(
    String token, {
    required int page,
    required int size,
  }) async {
    final response = await client.get(
      Uri.parse('$baseUrl/stories?page=$page&size=$size'),
      headers: _authHeader(token),
    );

    final listStory = decodeResponse(response)['listStory'] as List;
    return listStory.map((json) => StoryModel.fromJson(json)).toList();
  }

  @override
  Future<StoryModel> getStoryDetail(String token, String id) async {
    final response = await client.get(
      Uri.parse('$baseUrl/stories/$id'),
      headers: _authHeader(token),
    );

    return StoryModel.fromJson(decodeResponse(response)['story']);
  }

  @override
  Future<String> addStory({
    required String token,
    required String description,
    required List<int> photoBytes,
    required String fileName,
    double? lat,
    double? lon,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/stories'))
      ..headers.addAll(_authHeader(token))
      ..fields['description'] = description
      ..files.add(
        http.MultipartFile.fromBytes('photo', photoBytes, filename: fileName),
      );

    if (lat != null && lon != null) {
      request.fields['lat'] = '$lat';
      request.fields['lon'] = '$lon';
    }

    final response = await http.Response.fromStream(await client.send(request));

    return decodeResponse(response)['message'];
  }
}
