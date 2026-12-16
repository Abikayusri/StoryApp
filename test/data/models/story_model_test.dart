import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:story_app/data/models/story_model.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../json_reader.dart';

void main() {
  test('should parse story from API json', () {
    final json = jsonDecode(readJson('dummy_data/story_detail.json'));

    final result = StoryModel.fromJson(json['story']);

    expect(result, testStoryModel);
  });

  test('should accept whole numbers and missing coordinates', () {
    final json =
        Map<String, dynamic>.from(
            jsonDecode(readJson('dummy_data/story_detail.json'))['story'],
          )
          ..['lat'] = 10
          ..remove('lon');

    final result = StoryModel.fromJson(json);

    expect(result.lat, 10.0);
    expect(result.lon, isNull);
  });

  test('should convert to entity', () {
    expect(testStoryModel.toEntity(), testStory);
  });
}
