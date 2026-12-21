import 'package:flutter/material.dart';
import '../services/local_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final LocalAuthService _authService = LocalAuthService();
  String? _currentUser;

  AuthProvider() {
    _currentUser = _authService.currentUser;
  }

  String? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<String?> register(String username, String password) async {
    final error = await _authService.register(username, password);
    if (error == null) {
      _currentUser = _authService.currentUser;
      notifyListeners();
    }
    return error;
  }

  Future<String?> login(String username, String password) async {
    final error = await _authService.login(username, password);
    if (error == null) {
      _currentUser = _authService.currentUser;
      notifyListeners();
    }
    return error;
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}