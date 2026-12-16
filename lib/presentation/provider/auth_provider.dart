import 'package:flutter/foundation.dart';
import 'package:story_app/domain/entities/session.dart';
import 'package:story_app/domain/usecase/auth/get_session_usecase.dart';
import 'package:story_app/domain/usecase/auth/login_usecase.dart';
import 'package:story_app/domain/usecase/auth/logout_usecase.dart';
import 'package:story_app/domain/usecase/auth/register_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final GetSessionUsecase getSessionUsecase;
  final LogoutUsecase logoutUsecase;

  AuthProvider({
    required this.loginUsecase,
    required this.registerUsecase,
    required this.getSessionUsecase,
    required this.logoutUsecase,
  });

  // Null until the saved session has been read, so the app can show a splash.
  bool? _isLoggedIn;
  bool? get isLoggedIn => _isLoggedIn;

  Session? _session;
  Session? get session => _session;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> checkSession() async {
    _session = await getSessionUsecase.execute();
    _isLoggedIn = _session != null;
    notifyListeners();
  }

  /// Returns the error message, or null when login succeeds.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await loginUsecase.execute(email: email, password: password);

    return result.fold(
      (failure) {
        _setLoading(false);
        return failure.message;
      },
      (session) {
        _session = session;
        _isLoggedIn = true;
        _setLoading(false);
        return null;
      },
    );
  }

  /// Returns the error message, or null when registration succeeds.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await registerUsecase.execute(
      name: name,
      email: email,
      password: password,
    );
    _setLoading(false);

    return result.fold((failure) => failure.message, (_) => null);
  }

  Future<void> signOut() async {
    await logoutUsecase.execute();
    _session = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
