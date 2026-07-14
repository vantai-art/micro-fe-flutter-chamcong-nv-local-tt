import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/attendance.dart';
import '../models/employee.dart';
import '../services/attendance_service.dart';
import '../services/wifi_service.dart';

class AttendanceProvider extends ChangeNotifier {
  Employee? employee;
  /// Tất cả các ca chấm công trong hôm nay (hỗ trợ nhiều ca/ngày).
  List<Attendance> todayShifts = [];
  List<Attendance> history = [];
  List<Attendance> monthAttendances = [];
  Map<String, dynamic>? monthlySummary;
  bool isLoading = false;
  bool isLoadingMonth = false;
  bool isCheckingIn = false;
  bool isCheckingOut = false;
  String? error;
  String? successMessage;

  // Current location/wifi info for display
  String? currentSsid;
  String? currentBssid;
  double? currentLat;
  double? currentLng;

  /// Ca đang mở (đã check-in nhưng chưa check-out), null nếu không có ca nào đang chạy.
  Attendance? get activeShift {
    for (final a in todayShifts) {
      if (a.hasCheckedIn && !a.hasCheckedOut) return a;
    }
    return null;
  }

  /// Tổng số giờ làm cộng dồn của tất cả các ca hôm nay.
  double get todayWorkedHours =>
      todayShifts.fold(0.0, (sum, a) => sum + (a.workedHours ?? 0));

  Future<void> load() async {
    if (employee == null) return;
    isLoading = true; error = null; notifyListeners();
    try {
      todayShifts = await AttendanceService.getTodayShifts(employee!.id);
    } catch (e) {
      error = _parseError(e);
    } finally {
      isLoading = false; notifyListeners();
    }
  }

  Future<void> loadSensorData() async {
    try {
      currentSsid  = await WifiService.getCurrentSsid();
      currentBssid = await WifiService.getCurrentBssid();
      final pos    = await _getPosition();
      currentLat   = pos?.latitude;
      currentLng   = pos?.longitude;
    } catch (_) {}
    notifyListeners();
  }

  Future<void> loadHistory({int days = 30}) async {
    if (employee == null) return;
    isLoading = true; error = null; notifyListeners();
    try {
      history = await AttendanceService.getHistory(employee!.id, days: days);
    } catch (e) {
      error = _parseError(e);
    } finally {
      isLoading = false; notifyListeners();
    }
  }

  Future<void> loadMonthlySummary({int? month, int? year}) async {
    if (employee == null) return;
    final now = DateTime.now();
    isLoading = true; notifyListeners();
    try {
      monthlySummary = await AttendanceService.getMonthlySummary(
        employee!.id, month ?? now.month, year ?? now.year,
      );
    } catch (e) {
      error = _parseError(e);
    } finally {
      isLoading = false; notifyListeners();
    }
  }

  Future<void> loadMonthAttendances({int? month, int? year}) async {
    if (employee == null) return;
    final now = DateTime.now();
    isLoadingMonth = true; notifyListeners();
    try {
      monthAttendances = await AttendanceService.getByMonth(
        employee!.id, month ?? now.month, year ?? now.year,
      );
    } catch (e) {
      error = _parseError(e);
    } finally {
      isLoadingMonth = false; notifyListeners();
    }
  }

  Future<void> checkIn() async {
    if (employee == null || activeShift != null) return;
    isCheckingIn = true; error = null; successMessage = null; notifyListeners();
    try {
      final ssid  = await WifiService.getCurrentSsid();
      final bssid = await WifiService.getCurrentBssid();
      final pos   = await _getPosition();

      final shift = await AttendanceService.checkIn(
        employee!.id,
        latitude:  pos?.latitude,
        longitude: pos?.longitude,
        ssid:      ssid,
        bssid:     bssid,
      );
      todayShifts = [...todayShifts, shift];
      successMessage = 'Check-in thành công lúc ${shift.checkInDisplay}';
    } catch (e) {
      error = _parseError(e);
    } finally {
      isCheckingIn = false; notifyListeners();
    }
  }

  Future<void> checkOut() async {
    if (employee == null || activeShift == null) return;
    isCheckingOut = true; error = null; successMessage = null; notifyListeners();
    try {
      final updated = await AttendanceService.checkOut(employee!.id);
      todayShifts = [
        for (final a in todayShifts) a.id == updated.id ? updated : a,
      ];
      successMessage = 'Check-out thành công lúc ${updated.checkOutDisplay}';
    } catch (e) {
      error = _parseError(e);
    } finally {
      isCheckingOut = false; notifyListeners();
    }
  }

  void clearMessages() {
    error = null; successMessage = null; notifyListeners();
  }

  String _parseError(dynamic e) {
    final msg = e is Exception ? e.toString().replaceFirst('Exception: ', '') : e.toString();
    // Extract readable message from common error formats
    if (msg.contains('Ngoài phạm vi')) return msg;
    if (msg.contains('Sai WiFi'))      return msg;
    if (msg.contains('Không tìm'))     return msg;
    if (msg.contains('Đã check-in'))   return msg;
    return msg;
  }

  static Future<Position?> _getPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) return null;
      }
      if (perm == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }
}
