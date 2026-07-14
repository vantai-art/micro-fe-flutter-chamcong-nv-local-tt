import 'package:flutter/material.dart';
import '../core/settings_service.dart';
import '../core/theme.dart';

class AppSettingsProvider extends ChangeNotifier {
  double textScale = 1.0;
  bool isDarkMode = true;

  AppSettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    textScale  = await SettingsService.getTextScale();
    isDarkMode = await SettingsService.getDarkMode();
    AppTheme.isDark = isDarkMode;
    notifyListeners();
  }

  Future<void> setTextScale(double scale) async {
    textScale = scale;
    notifyListeners();
    await SettingsService.saveTextScale(scale);
  }

  Future<void> setDarkMode(bool isDark) async {
    isDarkMode = isDark;
    AppTheme.isDark = isDark;
    notifyListeners();
    await SettingsService.saveDarkMode(isDark);
  }
}
