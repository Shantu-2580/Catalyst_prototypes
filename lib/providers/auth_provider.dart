import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  String? _userId;
  String? _userEmail;

  bool get isAuthenticated => _isAuthenticated;
  String? get userId => _userId;
  String? get userEmail => _userEmail;

  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isAuthenticated = true;
    _userId = 'user_${email.split('@')[0]}';
    _userEmail = email;
    notifyListeners();
  }

  Future<void> register(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isAuthenticated = true;
    _userId = 'user_${email.split('@')[0]}';
    _userEmail = email;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _userId = null;
    _userEmail = null;
    notifyListeners();
  }
}
