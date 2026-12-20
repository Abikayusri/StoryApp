import 'package:story_app/data/models/session_model.dart';
import 'package:story_app/data/models/story_model.dart';
import 'package:story_app/domain/entities/session.dart';
import 'package:story_app/domain/entities/story.dart';

const testSession = Session(
  userId: 'user-yj5pc_LARC_AgK61',
  name: 'Arif Faizin',
  token: 'token-123',
);

final testStory = Story(
  id: 'story-FvU4u0Vp2S3PMsFg',
  name: 'Dimas',
  description: 'Lorem Ipsum',
  photoUrl: 'https://story-api.dicoding.dev/images/stories/photos-1641623658595_dummy-pic.png',
  createdAt: DateTime.utc(2022, 1, 8, 6, 34, 18, 598),
  lat: -10.212,
  lon: -16.002,
);

final testStoryList = [testStory];

const testSessionModel = SessionModel(
  userId: 'user-yj5pc_LARC_AgK61',
  name: 'Arif Faizin',
  token: 'token-123',
);

final testStoryModel = StoryModel(
  id: 'story-FvU4u0Vp2S3PMsFg',
  name: 'Dimas',
  description: 'Lorem Ipsum',
  photoUrl: 'https://story-api.dicoding.dev/images/stories/photos-1641623658595_dummy-pic.png',
  createdAt: DateTime.utc(2022, 1, 8, 6, 34, 18, 598),
  lat: -10.212,
  lon: -16.002,
);

List<Story> testStories(int from, int count) => [
  for (var i = from; i < from + count; i++)
    testStory.copyWith(id: 'story-$i', name: 'User $i'),
];
