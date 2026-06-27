import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  String? _userId;
  bool _isLoading = true;

  String? get userId => _userId;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _userId != null;

  AuthProvider() {
    _initAuth();
    _authService.onLogout.listen((_) {
      _userId = null;
      notifyListeners();
    });
  }

  Future<void> _initAuth() async {
    _isLoading = true;
    notifyListeners();
    
    _userId = await _authService.getCurrentUserId();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    
    bool success = await _authService.login(email, password);
    if (success) {
      _userId = await _authService.getCurrentUserId();
    }
    
    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
    _userId = null;
    notifyListeners();
  }

  Future<bool> deleteAccount(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    bool success = await _authService.deleteAccount(userId);
    if (success) {
      _userId = null;
    }
    
    _isLoading = false;
    notifyListeners();
    return success;
  }
}
