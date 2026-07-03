class Attendance {
  final int id;
  final int employeeId;
  final String? attendanceDate; // "yyyy-MM-dd"
  final String? checkIn;        // "HH:mm:ss"
  final String? checkOut;       // "HH:mm:ss"
  final double? workedHours;
  final double? overtimeHours;
  final String? status;         // ON_TIME, LATE, ABSENT, HALF_DAY, LEAVE
  final String? shiftName;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final String? bssidUsed;
  final bool? isDemo;

  const Attendance({
    required this.id,
    required this.employeeId,
    this.attendanceDate,
    this.checkIn,
    this.checkOut,
    this.workedHours,
    this.overtimeHours,
    this.status,
    this.shiftName,
    this.checkInLatitude,
    this.checkInLongitude,
    this.bssidUsed,
    this.isDemo,
  });

  factory Attendance.fromJson(Map<String, dynamic> j) => Attendance(
    id:               (j['id'] as num).toInt(),
    employeeId:       (j['employeeId'] as num).toInt(),
    attendanceDate:   j['attendanceDate'],
    checkIn:          j['checkIn'],
    checkOut:         j['checkOut'],
    workedHours:      j['workedHours'] != null ? (j['workedHours'] as num).toDouble() : null,
    overtimeHours:    j['overtimeHours'] != null ? (j['overtimeHours'] as num).toDouble() : null,
    status:           j['status'],
    shiftName:        j['shiftName'],
    checkInLatitude:  j['checkInLatitude'] != null ? (j['checkInLatitude'] as num).toDouble() : null,
    checkInLongitude: j['checkInLongitude'] != null ? (j['checkInLongitude'] as num).toDouble() : null,
    bssidUsed:        j['bssidUsed'],
    isDemo:           j['isDemo'],
  );

  bool get hasCheckedIn  => checkIn  != null && checkIn!.isNotEmpty;
  bool get hasCheckedOut => checkOut != null && checkOut!.isNotEmpty;

  // "08:30:00" → "08:30"
  String get checkInDisplay  => _fmtTime(checkIn);
  String get checkOutDisplay => _fmtTime(checkOut);

  static String _fmtTime(String? t) {
    if (t == null || t.isEmpty) return '--:--';
    final part = t.contains('T') ? t.split('T').last : t;
    return part.length >= 5 ? part.substring(0, 5) : part;
  }

  String get statusLabel {
    switch (status) {
      case 'ON_TIME':  return 'Đúng giờ';
      case 'LATE':     return 'Trễ';
      case 'ABSENT':   return 'Vắng';
      case 'HALF_DAY': return 'Nửa ngày';
      case 'LEAVE':    return 'Nghỉ phép';
      default:         return status ?? '';
    }
  }
}
