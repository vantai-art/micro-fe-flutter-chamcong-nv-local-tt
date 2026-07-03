import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  Employee? _employee;
  bool _isLoading = false;
  String? error;

  bool     get isLoggedIn => _employee != null;
  Employee? get employee  => _employee;
  bool     get isLoading  => _isLoading;

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    final emp = await AuthService.loadSaved();
    if (emp != null) {
      _employee = emp;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true; error = null; notifyListeners();
    try {
      _employee = await AuthService.login(username, password);
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false; notifyListeners();
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _employee = null;
    notifyListeners();
  }
}
