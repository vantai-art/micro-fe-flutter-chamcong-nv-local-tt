import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/employee.dart';

class AuthService {
  /// Login: POST /auth/login → token + userId
  /// Then fetch employee: GET /hrm/employees/by-user/{userId}
  static Future<Employee> login(String username, String password) async {
    // Step 1: authenticate
    final loginRes = await ApiClient.post('/auth/login', {
      'username': username,
      'password': password,
    });

    final token  = loginRes['token'] as String;
    final userId = loginRes['id'] as int;

    // Persist token so subsequent requests are authenticated
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setInt(AppConstants.userIdKey, userId);

    // Step 2: fetch linked HRM employee
    final empRes = await ApiClient.get('/hrm/employees/by-user/$userId');
    final employee = Employee.fromJson(empRes as Map<String, dynamic>);

    await prefs.setString(AppConstants.userKey, jsonEncode(employee.toJson()));
    return employee;
  }

  static Future<Employee?> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(AppConstants.userKey);
    if (raw == null) return null;
    return Employee.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Lấy lại thông tin nhân viên mới nhất từ server (chi nhánh, SSID, bán kính GPS...)
  /// và cập nhật cache — dùng để đồng bộ khi admin thay đổi cấu hình chi nhánh
  /// mà không cần người dùng đăng xuất/đăng nhập lại.
  static Future<Employee?> refreshEmployee() async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getInt(AppConstants.userIdKey);
    if (userId == null) return null;
    final empRes   = await ApiClient.get('/hrm/employees/by-user/$userId');
    final employee = Employee.fromJson(empRes as Map<String, dynamic>);
    await prefs.setString(AppConstants.userKey, jsonEncode(employee.toJson()));
    return employee;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    await prefs.remove(AppConstants.userIdKey);
  }
}
