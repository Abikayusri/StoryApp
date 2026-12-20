import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:story_app/domain/entities/session.dart';

part 'session_model.freezed.dart';
part 'session_model.g.dart';

@freezed
abstract class SessionModel with _$SessionModel {
  const SessionModel._();

  const factory SessionModel({
    required String userId,
    required String name,
    required String token,
  }) = _SessionModel;

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);

  Session toEntity() => Session(userId: userId, name: name, token: token);
}
