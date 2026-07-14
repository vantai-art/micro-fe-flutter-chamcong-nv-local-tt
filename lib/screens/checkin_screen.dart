import 'dart:math' show sqrt, cos, sin, asin;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/app_settings_provider.dart';
import '../providers/auth_provider.dart';
import '../core/theme.dart';
import '../widgets/shift_row.dart';

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});
  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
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
    await Future.wait([
      prov.load(),
      prov.loadSensorData(),
      context.read<AuthProvider>().refreshEmployee(),
    ]);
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
        title: Text('Xác nhận Check-out', style: TextStyle(color: AppTheme.text)),
        content: Text('Bạn có chắc muốn check-out?', style: TextStyle(color: AppTheme.text.withOpacity(0.7))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Hủy', style: TextStyle(color: AppTheme.text.withOpacity(0.54)))),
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
    context.watch<AppSettingsProvider>();
    final prov = context.watch<AttendanceProvider>();
    final emp  = prov.employee;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text('Chấm công', style: TextStyle(color: AppTheme.text, fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.text.withOpacity(0.7), size: 22),
            tooltip: 'Làm mới',
            onPressed: prov.isLoading ? null : _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface,
        onRefresh: _refresh,
        child: prov.isLoading
            ? ListView(children: const [
                SizedBox(height: 200),
                Center(child: CircularProgressIndicator(color: AppTheme.accent)),
              ])
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _CheckButtons(
                    prov: prov,
                    onCheckIn: _doCheckIn,
                    onCheckOut: _doCheckOut,
                  ),
                  const SizedBox(height: 16),
                  _WifiCard(
                    currentSsid: prov.currentSsid,
                    branchSsid:  emp?.branchSsid,
                    branchName:  emp?.branchName,
                    isDemo:      emp?.branchIsDemo,
                  ),
                  const SizedBox(height: 16),
                  _GpsCard(
                    lat: prov.currentLat,
                    lng: prov.currentLng,
                    branchLat:    emp?.branchLatitude,
                    branchLng:    emp?.branchLongitude,
                    radiusMeters: emp?.branchRadiusMeters,
                  ),
                  if (prov.todayShifts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Các ca hôm nay',
                        style: TextStyle(color: AppTheme.text.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    const SizedBox(height: 8),
                    for (int i = 0; i < prov.todayShifts.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      ShiftRow(index: i + 1, att: prov.todayShifts[i]),
                    ],
                  ],
                ],
              ),
      ),
    );
  }
}

class _CheckButtons extends StatelessWidget {
  final AttendanceProvider prov;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  const _CheckButtons({required this.prov, required this.onCheckIn, required this.onCheckOut});

  @override
  Widget build(BuildContext context) {
    final active        = prov.activeShift;
    final canCheckIn    = active == null;
    final canCheckOut   = active != null;

    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: canCheckIn ? 'Check-in' : 'Đang làm việc',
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
            label: 'Check-out',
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
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: (enabled && !loading) ? onTap : null,
    icon: loading
        ? SizedBox(width: 16, height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: enabled ? Colors.white : AppTheme.text.withOpacity(0.3)))
        : Icon(icon, size: 18),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
    style: ElevatedButton.styleFrom(
      backgroundColor: enabled ? color : AppTheme.surface,
      foregroundColor: enabled ? Colors.white : AppTheme.text.withOpacity(0.3),
      disabledBackgroundColor: AppTheme.surface,
      disabledForegroundColor: AppTheme.text.withOpacity(0.24),
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: enabled ? 2 : 0,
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
      border: Border.all(color: AppTheme.border),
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
              Text(title, style: TextStyle(color: AppTheme.text, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: subtitleColor, fontSize: 11)),
            ],
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.text.withOpacity(0.06),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(badge!, style: TextStyle(color: AppTheme.text.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w600)),
          ),
      ],
    ),
  );
}
