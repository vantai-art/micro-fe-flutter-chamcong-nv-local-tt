import '../core/api_client.dart';
import '../models/attendance.dart';

class AttendanceService {
  /// Trả về tất cả các ca chấm công trong ngày hôm nay (hỗ trợ nhiều ca/ngày).
  static Future<List<Attendance>> getTodayShifts(int employeeId) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final res = await ApiClient.get(
      '/hrm/attendances/employee/$employeeId?from=$today&to=$today',
    );
    final list = (res as List).map((e) => Attendance.fromJson(e)).toList();
    list.sort((a, b) => (a.checkIn ?? '').compareTo(b.checkIn ?? ''));
    return list;
  }

  static Future<List<Attendance>> getHistory(int employeeId, {int days = 30}) async {
    final now  = DateTime.now();
    final from = now.subtract(Duration(days: days)).toIso8601String().substring(0, 10);
    final to   = now.toIso8601String().substring(0, 10);
    final res  = await ApiClient.get('/hrm/attendances/employee/$employeeId?from=$from&to=$to');
    final list = (res as List).map((e) => Attendance.fromJson(e)).toList();
    list.sort((a, b) => (b.attendanceDate ?? '').compareTo(a.attendanceDate ?? ''));
    return list;
  }

  static Future<List<Attendance>> getByMonth(int employeeId, int month, int year) async {
    final from = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final today = DateTime.now();
    final to = lastDay.isAfter(today) ? today : lastDay;
    final fromStr = from.toIso8601String().substring(0, 10);
    final toStr   = to.toIso8601String().substring(0, 10);
    final res  = await ApiClient.get('/hrm/attendances/employee/$employeeId?from=$fromStr&to=$toStr');
    return (res as List).map((e) => Attendance.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>?> getMonthlySummary(int employeeId, int month, int year) async {
    final res = await ApiClient.get(
      '/hrm/attendances/employee/$employeeId/summary?month=$month&year=$year',
    );
    return res as Map<String, dynamic>?;
  }

  static Future<Attendance> checkIn(
    int employeeId, {
    double? latitude,
    double? longitude,
    String? ssid,
    String? bssid,
  }) async {
    final body = <String, dynamic>{'employeeId': employeeId};
    if (latitude  != null) body['latitude']  = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (ssid  != null) body['ssid']  = ssid;
    if (bssid != null) body['bssid'] = bssid;
    final res = await ApiClient.post('/hrm/attendance/check-in', body);
    return Attendance.fromJson(res as Map<String, dynamic>);
  }

  static Future<Attendance> checkOut(int attendanceId) async {
    final res = await ApiClient.post('/hrm/attendance/check-out', {
      'attendanceId': attendanceId,
    });
    return Attendance.fromJson(res as Map<String, dynamic>);
  }
}
