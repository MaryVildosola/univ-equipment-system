import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

enum AuthStatus { initial, authenticating, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ApiClient _apiClient = ApiClient();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated && _currentUser != null;
  bool get isBorrower => _currentUser?.isBorrower ?? false;
  bool get isCustodian => _currentUser?.isCustodian ?? false;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isCustodianOrAdmin => _currentUser?.isCustodianOrAdmin ?? false;

  /// Check persisted session on app launch
  Future<void> checkInitialAuth() async {
    _status = AuthStatus.authenticating;
    notifyListeners();

    await _apiClient.init();

    if (_apiClient.isAuthenticated) {
      final cachedUser = await _authService.getCachedUser();
      if (cachedUser != null) {
        if (cachedUser.isAdmin) {
          // Admin blocked on mobile
          await _authService.logout();
          _currentUser = null;
          _status = AuthStatus.unauthenticated;
          notifyListeners();
          return;
        }
        _currentUser = cachedUser;
        _status = AuthStatus.authenticated;
        notifyListeners();

        // Background profile refresh to verify token validity
        try {
          final refreshed = await _authService.getProfile();
          if (refreshed.isAdmin) {
            await logout();
            return;
          }
          _currentUser = refreshed;
          notifyListeners();
        } catch (_) {
          // If token has expired and cannot be refreshed, log out
          if (!_apiClient.isAuthenticated) {
            _currentUser = null;
            _status = AuthStatus.unauthenticated;
            notifyListeners();
          }
        }
        return;
      }
    }

    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Sign in with username and password
  Future<bool> login(String username, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.login(username, password);
      if (user.isAdmin) {
        // Block Admin accounts from accessing the mobile app
        await _authService.logout();
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        _errorMessage = 'ADMIN_RESTRICTED';
        notifyListeners();
        return false;
      }
      _currentUser = user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear any error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
