import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:story_app/data/models/session_model.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../json_reader.dart';

void main() {
  test('should parse loginResult from API json', () {
    final json = jsonDecode(readJson('dummy_data/login.json'));

    final result = SessionModel.fromJson(json['loginResult']);

    expect(result, testSessionModel);
  });

  test('should survive a json round trip without storing a password', () {
    final json = testSessionModel.toJson();

    expect(json.keys, unorderedEquals(['userId', 'name', 'token']));
    expect(SessionModel.fromJson(json), testSessionModel);
  });

  test('should convert to entity', () {
    expect(testSessionModel.toEntity(), testSession);
  });
}
