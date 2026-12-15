import 'package:flutter/foundation.dart';

abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  bool get isDisposed => _isDisposed;

  @protected
  void setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    safeNotifyListeners();
  }

  @protected
  void setError(String? message) {
    _errorMessage = message;
    safeNotifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    safeNotifyListeners();
  }

  @protected
  Future<T?> runBusyFuture<T>(
    Future<T> Function() task, {
    String? fallbackError,
    bool rethrowError = false,
  }) async {
    setLoading(true);
    _errorMessage = null;
    try {
      final result = await task();
      return result;
    } catch (e) {
      _errorMessage = fallbackError ?? e.toString();
      debugPrint('$runtimeType error: $e');
      if (rethrowError) rethrow;
      return null;
    } finally {
      setLoading(false);
    }
  }

  @protected
  void safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
