import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import '../providers/attendance_provider.dart';
import '../providers/app_settings_provider.dart';
import '../core/theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().loadSensorData();
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettingsProvider>();
    final prov = context.watch<AttendanceProvider>();
    final emp  = prov.employee;

    final currentLat   = prov.currentLat;
    final currentLng   = prov.currentLng;
    final branchLat    = emp?.branchLatitude;
    final branchLng    = emp?.branchLongitude;
    final radiusMeters = emp?.branchRadiusMeters;
    final branchName   = emp?.branchName;

    final hasCurrent = currentLat != null && currentLng != null;
    final hasBranch  = branchLat != null && branchLng != null;

    final center = hasCurrent
        ? ll.LatLng(currentLat, currentLng)
        : (hasBranch ? ll.LatLng(branchLat, branchLng) : const ll.LatLng(21.0285, 105.8542));

    final bounds = <ll.LatLng>[
      if (hasCurrent) ll.LatLng(currentLat, currentLng),
      if (hasBranch) ll.LatLng(branchLat, branchLng),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text('Bản đồ vị trí', style: TextStyle(color: AppTheme.text, fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.text.withOpacity(0.7), size: 22),
            tooltip: 'Làm mới vị trí',
            onPressed: () => context.read<AttendanceProvider>().loadSensorData(),
          ),
        ],
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: hasCurrent && hasBranch ? 16 : 15,
          initialCameraFit: bounds.length > 1
              ? CameraFit.coordinates(coordinates: bounds, padding: const EdgeInsets.all(80))
              : null,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.attendance.app',
          ),
          if (hasBranch && radiusMeters != null)
            CircleLayer(circles: [
              CircleMarker(
                point: ll.LatLng(branchLat, branchLng),
                radius: radiusMeters,
                useRadiusInMeter: true,
                color: AppTheme.accent.withOpacity(0.15),
                borderColor: AppTheme.accent,
                borderStrokeWidth: 2,
              ),
            ]),
          MarkerLayer(markers: [
            if (hasBranch)
              Marker(
                point: ll.LatLng(branchLat, branchLng),
                width: 40, height: 40,
                child: const Icon(Icons.store, color: AppTheme.accent, size: 34),
              ),
            if (hasCurrent)
              Marker(
                point: ll.LatLng(currentLat, currentLng),
                width: 34, height: 34,
                child: const Icon(Icons.my_location, color: Colors.blueAccent, size: 30),
              ),
          ]),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(14),
        color: AppTheme.surface,
        child: Row(
          children: [
            _Legend(color: Colors.blueAccent, icon: Icons.my_location, label: 'Vị trí của bạn'),
            const SizedBox(width: 20),
            _Legend(color: AppTheme.accent, icon: Icons.store, label: branchName ?? 'Chi nhánh'),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  const _Legend({required this.color, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label,
              style: TextStyle(color: AppTheme.text.withOpacity(0.75), fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}
