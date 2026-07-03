import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class WifiService {
  static final _info = NetworkInfo();

  static Future<String?> getCurrentSsid() async {
    final status = await Permission.locationWhenInUse.request();
    if (!status.isGranted) return null;
    final ssid = await _info.getWifiName();
    return ssid?.replaceAll('"', '');
  }

  static Future<String?> getCurrentBssid() async {
    return await _info.getWifiBSSID();
  }
}
