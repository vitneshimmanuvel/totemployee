import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  AppUser? _user;
  bool _isLoading = true;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _user = await ApiService.getCurrentUser();
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> sendOTP(String phone) async {
    return await ApiService.sendOTP(phone);
  }

  Future<bool> verifyOTP(String phone, String otp) async {
    final result = await ApiService.verifyOTP(phone, otp);
    if (result['success'] == true) {
      _user = AppUser.fromJson(result['user'] as Map<String, dynamic>);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> devLogin(String phone) async {
    final result = await ApiService.devLogin(phone);
    if (result['success'] == true) {
      _user = AppUser.fromJson(result['employee'] as Map<String, dynamic>);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>> loginWithEmail(String email, String password) async {
    final result = await ApiService.loginWithEmail(email, password);
    if (result['success'] == true && result['employee'] != null) {
      _user = AppUser.fromJson(result['employee'] as Map<String, dynamic>);
      notifyListeners();
    }
    return result;
  }

  Future<void> logout() async {
    await ApiService.logoutUser();
    _user = null;
    notifyListeners();
  }

  void login(AppUser u) {
    _user = u;
    notifyListeners();
  }
}
