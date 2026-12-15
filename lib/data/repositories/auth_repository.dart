import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({AuthService? authService})
      : _authService = authService ?? AuthService();

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentFirebaseUser => _authService.currentUser;

  Future<UserModel?> getCurrentUserData() => _authService.getCurrentUserData();

  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
  }) {
    return _authService.register(
      email: email,
      password: password,
      fullName: fullName,
    );
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) {
    return _authService.login(email: email, password: password);
  }

  Future<void> logout() => _authService.logout();

  Future<bool> isEmailRegistered(String email) =>
      _authService.isEmailRegistered(email);

  Future<void> updatePasswordByEmail({
    required String email,
    required String newPassword,
  }) =>
      _authService.updatePasswordByEmail(
        email: email,
        newPassword: newPassword,
      );

  Future<void> resetPassword(String email) => _authService.resetPassword(email);

  Future<void> updateUserData(UserModel user) => _authService.updateUserData(user);
}
