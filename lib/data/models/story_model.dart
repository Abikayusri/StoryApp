import 'package:equatable/equatable.dart';
import 'package:story_app/domain/entities/story.dart';

class StoryModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String photoUrl;
  final DateTime createdAt;
  final double? lat;
  final double? lon;

  const StoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.photoUrl,
    required this.createdAt,
    this.lat,
    this.lon,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) => StoryModel(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    photoUrl: json['photoUrl'],
    createdAt: DateTime.parse(json['createdAt']),
    lat: (json['lat'] as num?)?.toDouble(),
    lon: (json['lon'] as num?)?.toDouble(),
  );

  Story toEntity() => Story(
    id: id,
    name: name,
    description: description,
    photoUrl: photoUrl,
    createdAt: createdAt,
    lat: lat,
    lon: lon,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    photoUrl,
    createdAt,
    lat,
    lon,
  ];
}
