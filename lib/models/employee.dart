class Employee {
  final int id;
  final String fullName;
  final String employeeCode;
  final String? email;
  final String? phone;
  final String? departmentName;
  final String? positionName;
  final int? branchId;
  final String? branchName;
  final String? branchSsid;
  final String? branchBssid;
  final double? branchLatitude;
  final double? branchLongitude;
  final double? branchRadiusMeters;
  final bool? branchIsDemo;

  const Employee({
    required this.id,
    required this.fullName,
    required this.employeeCode,
    this.email,
    this.phone,
    this.departmentName,
    this.positionName,
    this.branchId,
    this.branchName,
    this.branchSsid,
    this.branchBssid,
    this.branchLatitude,
    this.branchLongitude,
    this.branchRadiusMeters,
    this.branchIsDemo,
  });

  factory Employee.fromJson(Map<String, dynamic> j) => Employee(
    id:                 (j['id'] as num).toInt(),
    fullName:           j['fullName'] ?? '',
    employeeCode:       j['employeeCode'] ?? '',
    email:              j['email'],
    phone:              j['phone'],
    departmentName:     j['departmentName'],
    positionName:       j['positionName'],
    branchId:           j['branchId'] != null ? (j['branchId'] as num).toInt() : null,
    branchName:         j['branchName'],
    branchSsid:         j['branchSsid'],
    branchBssid:        j['branchBssid'],
    branchLatitude:     j['branchLatitude'] != null ? (j['branchLatitude'] as num).toDouble() : null,
    branchLongitude:    j['branchLongitude'] != null ? (j['branchLongitude'] as num).toDouble() : null,
    branchRadiusMeters: j['branchRadiusMeters'] != null ? (j['branchRadiusMeters'] as num).toDouble() : null,
    branchIsDemo:       j['branchIsDemo'],
  );

  Map<String, dynamic> toJson() => {
    'id':                 id,
    'fullName':           fullName,
    'employeeCode':       employeeCode,
    'email':              email,
    'phone':              phone,
    'departmentName':     departmentName,
    'positionName':       positionName,
    'branchId':           branchId,
    'branchName':         branchName,
    'branchSsid':         branchSsid,
    'branchBssid':        branchBssid,
    'branchLatitude':     branchLatitude,
    'branchLongitude':    branchLongitude,
    'branchRadiusMeters': branchRadiusMeters,
    'branchIsDemo':       branchIsDemo,
  };
}
