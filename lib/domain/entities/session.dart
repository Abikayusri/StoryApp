import 'package:equatable/equatable.dart';

class Session extends Equatable {
  final String userId;
  final String name;
  final String token;

  const Session({
    required this.userId,
    required this.name,
    required this.token,
  });

  @override
  List<Object?> get props => [userId, name, token];
}
