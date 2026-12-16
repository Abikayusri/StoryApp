import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_app/data/models/session_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSession(SessionModel session);

  Future<SessionModel?> getSession();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const sessionKey = 'session';

  final SharedPreferences preferences;

  AuthLocalDataSourceImpl({required this.preferences});

  @override
  Future<void> saveSession(SessionModel session) async {
    await preferences.setString(sessionKey, json.encode(session.toJson()));
  }

  @override
  Future<SessionModel?> getSession() async {
    final value = preferences.getString(sessionKey);
    if (value == null) return null;

    return SessionModel.fromJson(json.decode(value));
  }

  @override
  Future<void> clearSession() async {
    await preferences.remove(sessionKey);
  }
}
