import 'package:equatable/equatable.dart';
import 'package:story_app/domain/entities/session.dart';

class SessionModel extends Equatable {
  final String userId;
  final String name;
  final String token;

  const SessionModel({
    required this.userId,
    required this.name,
    required this.token,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
    userId: json['userId'],
    name: json['name'],
    token: json['token'],
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'token': token,
  };

  Session toEntity() => Session(userId: userId, name: name, token: token);

  @override
  List<Object> get props => [userId, name, token];
}
