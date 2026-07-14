import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  Employee? _employee;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? error;

  bool      get isLoggedIn     => _employee != null;
  Employee? get employee       => _employee;
  bool      get isLoading      => _isLoading;
  /// true trong lúc đang kiểm tra phiên đăng nhập đã lưu, dùng để hiện màn splash.
  bool      get isInitializing => _isInitializing;

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    final started = DateTime.now();
    final emp = await AuthService.loadSaved();
    if (emp != null) {
      _employee = emp;
    }
    // Đọc phiên đã lưu thường xong quá nhanh (trong lúc splash gốc của hệ
    // điều hành còn hiện) nên giữ splash tối thiểu 1 khoảng để hiệu ứng
    // chuyển cảnh còn kịp nhìn thấy, thay vì "nhảy thẳng" vào app.
    const minSplash = Duration(milliseconds: 700);
    final elapsed = DateTime.now().difference(started);
    if (elapsed < minSplash) {
      await Future.delayed(minSplash - elapsed);
    }
    _isInitializing = false;
    notifyListeners();

    // Đồng bộ ngầm thông tin chi nhánh mới nhất (SSID, GPS, bán kính...) từ
    // server, phòng khi admin đã đổi cấu hình sau lần đăng nhập trước.
    if (_employee != null) refreshEmployee();
  }

  /// Lấy lại thông tin nhân viên/chi nhánh mới nhất từ server, không hiện loading
  /// toàn màn hình — dùng lúc mở app và khi người dùng kéo để làm mới.
  Future<void> refreshEmployee() async {
    try {
      final fresh = await AuthService.refreshEmployee();
      if (fresh != null) {
        _employee = fresh;
        notifyListeners();
      }
    } catch (_) {
      // Im lặng bỏ qua: không có mạng thì vẫn dùng dữ liệu đã cache.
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
