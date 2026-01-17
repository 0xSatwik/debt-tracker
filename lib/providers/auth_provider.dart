import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  AuthProvider() {
    _loadStoredUser();
  }

  Future<void> _loadStoredUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final userJson = await StorageService.getUser();
      if (userJson != null) {
        _user = User.fromJsonString(userJson);
      }
    } catch (e) {
      debugPrint('Error loading stored user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);

      final token = response['token'] as String?;
      final userData = response['user'] as Map<String, dynamic>?;

      if (token != null && userData != null) {
        await StorageService.saveToken(token);

        _user = User.fromJson(userData);
        await StorageService.saveUser(_user!.toJsonString());

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw Exception('Invalid response from server');
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.register(name, email, password);

      final token = response['token'] as String?;
      final userData = response['user'] as Map<String, dynamic>?;

      if (token != null && userData != null) {
        await StorageService.saveToken(token);

        _user = User.fromJson(userData);
        await StorageService.saveUser(_user!.toJsonString());

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw Exception('Invalid response from server');
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await StorageService.clearAll();
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
