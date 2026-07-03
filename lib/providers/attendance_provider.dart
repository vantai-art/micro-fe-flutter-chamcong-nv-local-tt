import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/attendance.dart';
import '../models/employee.dart';
import '../services/attendance_service.dart';
import '../services/wifi_service.dart';

class AttendanceProvider extends ChangeNotifier {
  Employee? employee;
  Attendance? todayAttendance;
  List<Attendance> history = [];
  Map<String, dynamic>? monthlySummary;
  bool isLoading = false;
  bool isCheckingIn = false;
  bool isCheckingOut = false;
  String? error;
  String? successMessage;

  // Current location/wifi info for display
  String? currentSsid;
  String? currentBssid;
  double? currentLat;
  double? currentLng;

  Future<void> load() async {
    if (employee == null) return;
    isLoading = true; error = null; notifyListeners();
    try {
      todayAttendance = await AttendanceService.getToday(employee!.id);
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

  Future<void> checkIn() async {
    if (employee == null) return;
    isCheckingIn = true; error = null; successMessage = null; notifyListeners();
    try {
      final ssid  = await WifiService.getCurrentSsid();
      final bssid = await WifiService.getCurrentBssid();
      final pos   = await _getPosition();

      todayAttendance = await AttendanceService.checkIn(
        employee!.id,
        latitude:  pos?.latitude,
        longitude: pos?.longitude,
        ssid:      ssid,
        bssid:     bssid,
      );
      successMessage = 'Check-in thành công lúc ${todayAttendance!.checkInDisplay}';
    } catch (e) {
      error = _parseError(e);
    } finally {
      isCheckingIn = false; notifyListeners();
    }
  }

  Future<void> checkOut() async {
    if (employee == null || todayAttendance == null) return;
    isCheckingOut = true; error = null; successMessage = null; notifyListeners();
    try {
      todayAttendance = await AttendanceService.checkOut(todayAttendance!.id);
      successMessage = 'Check-out thành công lúc ${todayAttendance!.checkOutDisplay}';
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
