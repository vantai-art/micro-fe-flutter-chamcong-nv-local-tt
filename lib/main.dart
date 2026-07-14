import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/api_client.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/app_settings_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final settings  = context.watch<AppSettingsProvider>();
    final textScale = settings.textScale;
    final isDark    = settings.isDarkMode;
    return MaterialApp(
      title: 'Chấm Công',
      debugShowCheckedModeBanner: false,
      theme: (isDark ? ThemeData.dark() : ThemeData.light()).copyWith(
        colorScheme: (isDark ? ColorScheme.dark : ColorScheme.light)(primary: Colors.amber.shade600),
        scaffoldBackgroundColor: AppTheme.bg,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      // `home` luôn là CÙNG MỘT instance const để MaterialApp không cần build
      // lại route gốc — việc chuyển cảnh do chính _AuthGate tự lắng nghe
      // AuthProvider và quyết định, đảm bảo AnimatedSwitcher luôn nhận được
      // thay đổi (không phụ thuộc việc widget cha ở trên có rebuild hay không).
      home: const _AuthGate(),
    );
  }
}

/// Quyết định hiển thị Splash / Đăng nhập / App chính, và tự lắng nghe
/// AuthProvider trực tiếp để đảm bảo hiệu ứng chuyển cảnh luôn chạy —
/// kể cả khi tự động đăng nhập lại từ phiên đã lưu lúc mở app.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final Widget child;
    if (auth.isInitializing) {
      child = const _SplashView(key: ValueKey('splash'));
    } else if (auth.isLoggedIn) {
      child = const MainShell(key: ValueKey('main'));
    } else {
      child = const LoginScreen(key: ValueKey('login'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.bg,
    body: Center(
      child: Container(
        width: 84, height: 84,
        decoration: BoxDecoration(
          color: AppTheme.accent.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.accent.withOpacity(0.3), width: 2),
        ),
        child: const Icon(Icons.fingerprint, size: 46, color: AppTheme.accent),
      ),
    ),
  );
}
