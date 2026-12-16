import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:story_app/common/exception.dart';

Map<String, dynamic> decodeResponse(http.Response response) {
  final body = json.decode(response.body) as Map<String, dynamic>;

  if (response.statusCode >= 200 &&
      response.statusCode < 300 &&
      body['error'] != true) {
    return body;
  }
  throw ServerException(body['message'] ?? 'Unknown error');
}
