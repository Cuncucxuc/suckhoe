import 'dart:async';
import '../core/base/base_view_model.dart';
import '../data/repositories/auth_repository.dart';
import '../models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthViewModel extends BaseViewModel {
  final AuthRepository _repository;
  StreamSubscription? _authSubscription;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthViewModel({AuthRepository? repository, bool autoInit = true})
      : _repository = repository ?? AuthRepository() {
    if (autoInit) {
      _init();
    }
  }

  Future<void> _init() async {
    try {
      final localUser = await _repository.getCurrentUserData();
      if (localUser != null) {
        _user = localUser;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
      safeNotifyListeners();

      _authSubscription = _repository.authStateChanges.listen((firebaseUser) async {
        if (firebaseUser != null) {
          _user = await _repository.getCurrentUserData();
          _status = AuthStatus.authenticated;
          safeNotifyListeners();
        }
      }, onError: (_) {});
    } catch (_) {
      _status = AuthStatus.unauthenticated;
      safeNotifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _status = AuthStatus.loading;
    setLoading(true);
    clearError();
    try {
      _user = await _repository.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      _status = AuthStatus.authenticated;
      setLoading(false);
      return true;
    } catch (e) {
      _status = AuthStatus.error;
      setError(_parseAuthError(e.toString()));
      setLoading(false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    setLoading(true);
    clearError();
    try {
      _user = await _repository.login(email: email, password: password);
      _status = AuthStatus.authenticated;
      setLoading(false);
      return true;
    } catch (e) {
      _status = AuthStatus.error;
      setError(_parseAuthError(e.toString()));
      setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {}
    _user = null;
    _status = AuthStatus.unauthenticated;
    clearError();
    safeNotifyListeners();
  }

  Future<bool?> checkEmailRegistered(String email) async {
    setLoading(true);
    clearError();
    try {
      final exists = await _repository.isEmailRegistered(email);
      setLoading(false);
      return exists;
    } catch (e) {
      setError(_parseAuthError(e.toString()));
      setLoading(false);
      return null;
    }
  }

  Future<bool> updatePasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    setLoading(true);
    clearError();
    try {
      await _repository.updatePasswordByEmail(
        email: email,
        newPassword: newPassword,
      );
      setLoading(false);
      return true;
    } catch (e) {
      setError(_parseAuthError(e.toString()));
      setLoading(false);
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    setLoading(true);
    clearError();
    try {
      await _repository.resetPassword(email);
      setLoading(false);
      return true;
    } catch (e) {
      setError(_parseAuthError(e.toString()));
      setLoading(false);
      return false;
    }
  }

  String _parseAuthError(String error) {
    if (error.contains('user-not-found')) return 'Email không tồn tại trong hệ thống';
    if (error.contains('wrong-password') || error.contains('invalid-credential')) {
      return 'Mật khẩu không đúng';
    }
    if (error.contains('email-already-in-use')) {
      return 'Email này đã được đăng ký trước đó';
    }
    if (error.contains('weak-password')) {
      return 'Mật khẩu quá yếu (cần tối thiểu 6 ký tự)';
    }
    if (error.contains('network-request-failed')) return 'Lỗi kết nối mạng';
    return error.replaceAll('Exception:', '').replaceAll('[firebase_auth/', '[').trim();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
