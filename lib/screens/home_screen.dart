import 'dart:math' show sqrt, cos, sin, asin;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../core/theme.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prov = context.read<AttendanceProvider>();
      await prov.load();
      await prov.loadSensorData();
    });
  }

  Future<void> _refresh() async {
    final prov = context.read<AttendanceProvider>();
    await Future.wait([prov.load(), prov.loadSensorData()]);
  }

  Future<void> _doCheckIn() async {
    final prov = context.read<AttendanceProvider>();
    await prov.checkIn();
    if (mounted && prov.successMessage != null) {
      _showSnack(prov.successMessage!, isError: false);
      prov.clearMessages();
    } else if (mounted && prov.error != null) {
      _showSnack(prov.error!, isError: true);
      prov.clearMessages();
    }
  }

  Future<void> _doCheckOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Xác nhận Check-out', style: TextStyle(color: Colors.white)),
        content: const Text('Bạn có chắc muốn check-out?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Check-out'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final prov = context.read<AttendanceProvider>();
    await prov.checkOut();
    if (mounted && prov.successMessage != null) {
      _showSnack(prov.successMessage!, isError: false);
      prov.clearMessages();
    } else if (mounted && prov.error != null) {
      _showSnack(prov.error!, isError: true);
      prov.clearMessages();
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<AttendanceProvider>();
    final emp  = auth.employee;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.fingerprint, color: AppTheme.accent, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emp?.fullName ?? 'Nhân viên',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                if (emp?.employeeCode != null)
                  Text(emp!.employeeCode,
                      style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 11)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70, size: 22),
            tooltip: 'Lịch sử',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70, size: 22),
            tooltip: 'Làm mới',
            onPressed: prov.isLoading ? null : _refresh,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70, size: 22),
            tooltip: 'Đăng xuất',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: AppTheme.surface,
                  title: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
                  content: const Text('Bạn có chắc muốn đăng xuất?',
                      style: TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false),
                        child: const Text('Hủy', style: TextStyle(color: Colors.white54))),
                    TextButton(onPressed: () => Navigator.pop(context, true),
                        child: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent))),
                  ],
                ),
              );
              if (ok == true && mounted) context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface,
        onRefresh: _refresh,
        child: prov.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Date header
                  _DateHeader(),
                  const SizedBox(height: 16),

                  // Check-in/out times card
                  _AttendanceTimeCard(att: prov.todayAttendance),
                  const SizedBox(height: 16),

                  // Check-in / Check-out buttons
                  _CheckButtons(
                    prov: prov,
                    onCheckIn: _doCheckIn,
                    onCheckOut: _doCheckOut,
                  ),
                  const SizedBox(height: 16),

                  // WiFi status card
                  _WifiCard(
                    currentSsid: prov.currentSsid,
                    branchSsid:  emp?.branchSsid,
                    branchName:  emp?.branchName,
                    isDemo:      emp?.branchIsDemo,
                  ),
                  const SizedBox(height: 16),

                  // GPS status card
                  _GpsCard(
                    lat: prov.currentLat,
                    lng: prov.currentLng,
                    branchLat:    emp?.branchLatitude,
                    branchLng:    emp?.branchLongitude,
                    radiusMeters: emp?.branchRadiusMeters,
                  ),
                  const SizedBox(height: 16),

                  // Branch / shift info
                  if (emp?.branchName != null) _InfoCard(emp: emp!),
                ],
              ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────

class _DateHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = ['Chủ nhật','Thứ hai','Thứ ba','Thứ tư','Thứ năm','Thứ sáu','Thứ bảy'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: AppTheme.accent, size: 18),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(days[now.weekday % 7],
                  style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600, fontSize: 13)),
              Text('${now.day.toString().padLeft(2,'0')}/${now.month.toString().padLeft(2,'0')}/${now.year}',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimeCard extends StatelessWidget {
  final att;
  const _AttendanceTimeCard({this.att});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: AppTheme.accent, size: 16),
              const SizedBox(width: 6),
              const Text('Hôm nay', style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w600)),
              const Spacer(),
              if (att?.status != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor(att!.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor(att!.status).withOpacity(0.4)),
                  ),
                  child: Text(att!.statusLabel,
                      style: TextStyle(color: _statusColor(att!.status), fontSize: 11, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _TimeBox(label: 'VÀO', time: att?.checkInDisplay, color: Colors.green)),
              const SizedBox(width: 12),
              Expanded(child: _TimeBox(label: 'RA', time: att?.checkOutDisplay, color: Colors.red)),
              if (att?.workedHours != null) ...[
                const SizedBox(width: 12),
                Expanded(child: _TimeBox(label: 'GIỜ LÀM', time: '${att!.workedHours!.toStringAsFixed(1)}h', color: Colors.blue)),
              ],
            ],
          ),
          if (att?.shiftName != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 13, color: Colors.white.withOpacity(0.4)),
                const SizedBox(width: 4),
                Text('Ca: ${att!.shiftName}',
                    style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String? s) {
    switch (s) {
      case 'ON_TIME':  return Colors.green;
      case 'LATE':     return Colors.orange;
      case 'ABSENT':   return Colors.red;
      case 'HALF_DAY': return Colors.amber;
      case 'LEAVE':    return Colors.blue;
      default:         return Colors.grey;
    }
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String? time;
  final Color color;
  const _TimeBox({required this.label, this.time, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      color: time != null && time != '--:--' ? color.withOpacity(0.08) : Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: (time != null && time != '--:--' ? color : Colors.white).withOpacity(0.12)),
    ),
    child: Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
        const SizedBox(height: 6),
        Text(
          time ?? '--:--',
          style: TextStyle(
            color: (time != null && time != '--:--') ? color : Colors.white24,
            fontSize: 22, fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _CheckButtons extends StatelessWidget {
  final AttendanceProvider prov;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  const _CheckButtons({required this.prov, required this.onCheckIn, required this.onCheckOut});

  @override
  Widget build(BuildContext context) {
    final att           = prov.todayAttendance;
    final canCheckIn    = att == null || !att.hasCheckedIn;
    final canCheckOut   = att != null && att.hasCheckedIn && !att.hasCheckedOut;

    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: canCheckIn ? 'Check-in' : 'Đã Check-in',
            icon: Icons.login_rounded,
            color: Colors.green,
            enabled: canCheckIn,
            loading: prov.isCheckingIn,
            onTap: onCheckIn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            label: att?.hasCheckedOut == true ? 'Đã Check-out' : 'Check-out',
            icon: Icons.logout_rounded,
            color: Colors.red,
            enabled: canCheckOut,
            loading: prov.isCheckingOut,
            onTap: onCheckOut,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.icon, required this.color,
      required this.enabled, required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    child: ElevatedButton.icon(
      onPressed: (enabled && !loading) ? onTap : null,
      icon: loading
          ? SizedBox(width: 16, height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: enabled ? Colors.white : Colors.white30))
          : Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? color : AppTheme.surface,
        foregroundColor: enabled ? Colors.white : Colors.white30,
        disabledBackgroundColor: AppTheme.surface,
        disabledForegroundColor: Colors.white24,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: enabled ? 2 : 0,
      ),
    ),
  );
}

class _WifiCard extends StatelessWidget {
  final String? currentSsid;
  final String? branchSsid;
  final String? branchName;
  final bool? isDemo;
  const _WifiCard({this.currentSsid, this.branchSsid, this.branchName, this.isDemo});

  @override
  Widget build(BuildContext context) {
    final matched = branchSsid != null && currentSsid == branchSsid;
    final noConfig = branchSsid == null;

    return _InfoTile(
      icon: Icons.wifi,
      iconColor: noConfig ? Colors.grey : (matched ? Colors.green : Colors.orange),
      title: currentSsid ?? 'Không phát hiện WiFi',
      subtitle: noConfig
          ? 'Chi nhánh chưa cấu hình WiFi'
          : matched
              ? '✓ Đúng WiFi chi nhánh${branchName != null ? " ($branchName)" : ""}'
              : 'Cần kết nối: $branchSsid',
      subtitleColor: noConfig ? Colors.grey : (matched ? Colors.green : Colors.orange),
      badge: isDemo == false ? 'BSSID' : (isDemo == true ? 'SSID' : null),
    );
  }
}

class _GpsCard extends StatelessWidget {
  final double? lat;
  final double? lng;
  final double? branchLat;
  final double? branchLng;
  final double? radiusMeters;
  const _GpsCard({this.lat, this.lng, this.branchLat, this.branchLng, this.radiusMeters});

  double? _haversineMeters() {
    if (lat == null || lng == null || branchLat == null || branchLng == null) return null;
    const r    = 6371000.0;
    const toRad = 3.14159265358979 / 180;
    final dLat = (branchLat! - lat!) * toRad;
    final dLon = (branchLng! - lng!) * toRad;
    final a    = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat! * toRad) * cos(branchLat! * toRad) *
            sin(dLon / 2) * sin(dLon / 2);
    return 2 * r * asin(sqrt(a));
  }

  @override
  Widget build(BuildContext context) {
    final hasGps    = lat != null && lng != null;
    final dist      = _haversineMeters();
    final inRange   = dist != null && radiusMeters != null && dist <= radiusMeters!;

    String subtitle;
    Color  subColor;
    if (!hasGps) {
      subtitle = 'Đang lấy vị trí...';
      subColor = Colors.grey;
    } else if (dist != null && radiusMeters != null) {
      subtitle = inRange
          ? '✓ Trong phạm vi (${dist.toInt()} m)'
          : 'Cách chi nhánh: ${dist.toInt()} m / tối đa ${radiusMeters!.toInt()} m';
      subColor = inRange ? Colors.green : Colors.orange;
    } else if (branchLat != null) {
      subtitle = 'GPS đang hoạt động';
      subColor = Colors.blue;
    } else {
      subtitle = 'Chi nhánh chưa cấu hình GPS';
      subColor = Colors.grey;
    }

    return _InfoTile(
      icon: Icons.location_on,
      iconColor: !hasGps ? Colors.grey : (inRange ? Colors.green : Colors.blue),
      title: hasGps
          ? '${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}'
          : 'GPS chưa xác định',
      subtitle: subtitle,
      subtitleColor: subColor,
    );
  }
}

class _InfoCard extends StatelessWidget {
  final emp;
  const _InfoCard({required this.emp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Thông tin làm việc',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
          const SizedBox(height: 10),
          if (emp.branchName != null)
            _Row(icon: Icons.business, label: 'Chi nhánh', value: emp.branchName),
          if (emp.departmentName != null)
            _Row(icon: Icons.group, label: 'Phòng ban', value: emp.departmentName),
          if (emp.positionName != null)
            _Row(icon: Icons.work, label: 'Chức vụ', value: emp.positionName),
          if (emp.email != null)
            _Row(icon: Icons.email_outlined, label: 'Email', value: emp.email),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  const _Row({required this.icon, required this.label, this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 14, color: Colors.white38),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
        Expanded(
          child: Text(value ?? '-',
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final String? badge;
  const _InfoTile({required this.icon, required this.iconColor, required this.title,
      required this.subtitle, required this.subtitleColor, this.badge});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(0.06)),
    ),
    child: Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: iconColor.withOpacity(0.12), shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: subtitleColor, fontSize: 11)),
            ],
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(badge!, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w600)),
          ),
      ],
    ),
  );
}
