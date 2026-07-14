import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../core/theme.dart';

/// Một dòng hiển thị 1 ca chấm công (giờ vào/ra + trạng thái).
/// Dùng chung cho Trang chủ và màn Chấm công vì 1 ngày giờ có thể có nhiều ca.
class ShiftRow extends StatelessWidget {
  final int index;
  final Attendance att;
  const ShiftRow({super.key, required this.index, required this.att});

  static Color statusColor(String? s) {
    switch (s) {
      case 'ON_TIME':  return Colors.green;
      case 'LATE':     return Colors.orange;
      case 'ABSENT':   return Colors.red;
      case 'HALF_DAY': return Colors.amber;
      case 'LEAVE':    return Colors.blue;
      default:         return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = att.hasCheckedIn && !att.hasCheckedOut;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.text.withOpacity(0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: active ? Colors.green.withOpacity(0.35) : AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 24, height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.12), shape: BoxShape.circle),
            child: Text('$index', style: const TextStyle(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.login, size: 13, color: Colors.green),
          const SizedBox(width: 3),
          Text(att.checkInDisplay, style: const TextStyle(color: Colors.green, fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Icon(Icons.logout, size: 13, color: att.hasCheckedOut ? Colors.red : AppTheme.text.withOpacity(0.24)),
          const SizedBox(width: 3),
          Text(att.checkOutDisplay,
              style: TextStyle(
                  color: att.hasCheckedOut ? Colors.red : AppTheme.text.withOpacity(0.3),
                  fontSize: 12.5, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (active)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: Colors.green.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: const Text('Đang làm', style: TextStyle(color: Colors.green, fontSize: 9.5, fontWeight: FontWeight.w700)),
            )
          else if (att.status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: statusColor(att.status).withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: Text(att.statusLabel,
                  style: TextStyle(color: statusColor(att.status), fontSize: 9.5, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}
