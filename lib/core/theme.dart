import 'package:flutter/material.dart';

class AppTheme {
  static bool isDark = true;

  static const Color accent = Color(0xFFf59e0b);

  static Color get bg      => isDark ? const Color(0xFF0f172a) : const Color(0xFFf3f4f6);
  static Color get surface => isDark ? const Color(0xFF1e293b) : const Color(0xFFffffff);

  /// Cơ bản: trắng ở dark mode, gần đen ở light mode.
  static Color get text => isDark ? Colors.white : const Color(0xFF0f172a);

  /// Viền/đường phân cách mờ, tự đảo theo nền.
  static Color get border => text.withOpacity(0.08);
}
