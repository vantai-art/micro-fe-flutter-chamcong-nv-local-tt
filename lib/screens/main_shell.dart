import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_settings_provider.dart';
import 'home_screen.dart';
import 'schedule_screen.dart';
import 'checkin_screen.dart';
import 'map_screen.dart';
import 'account_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  List<Widget> get _screens => [
    HomeScreen(onNavigate: (i) => setState(() => _index = i)),
    const ScheduleScreen(),
    const CheckinScreen(),
    const MapScreen(),
    const AccountScreen(),
  ];

  static const _items = [
    (icon: Icons.home_rounded, label: 'Trang chủ'),
    (icon: Icons.calendar_month_rounded, label: 'Lịch làm việc'),
    (icon: Icons.fingerprint, label: 'Chấm công'),
    (icon: Icons.map_rounded, label: 'Xem bản đồ'),
    (icon: Icons.person_rounded, label: 'Tài khoản'),
  ];

  @override
  Widget build(BuildContext context) {
    // Đăng ký lắng nghe để cả shell vẽ lại đúng màu khi đổi Sáng/Tối.
    context.watch<AppSettingsProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: _BottomBar(
        index: _index,
        items: _items,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int index;
  final List<({IconData icon, String label})> items;
  final ValueChanged<int> onTap;
  const _BottomBar({required this.index, required this.items, required this.onTap});

  static const int centerIndex = 2;
  static const double _barHeight = 62;
  static const double _circleSize = 56;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _barHeight + 18,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              height: _barHeight,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, -2)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(items.length, (i) {
                  final selected = index == i;
                  final it = items[i];
                  final isCenter = i == centerIndex;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      // Mỗi tab là 1 Stack riêng → nút nổi ở giữa canh đúng theo
                      // chiều rộng của chính cột này, không lệch theo cả thanh.
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (!isCenter) ...[
                                  Icon(it.icon, size: 22, color: selected ? AppTheme.accent : AppTheme.text.withOpacity(0.38)),
                                  const SizedBox(height: 3),
                                ],
                                Text(it.label,
                                    style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                        color: selected ? AppTheme.accent : AppTheme.text.withOpacity(0.38))),
                              ],
                            ),
                          ),
                          if (isCenter)
                            Positioned(
                              top: -20,
                              child: Container(
                                width: _circleSize, height: _circleSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.accent,
                                  boxShadow: [
                                    BoxShadow(color: AppTheme.accent.withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 4)),
                                  ],
                                  border: Border.all(color: AppTheme.bg, width: 4),
                                ),
                                child: Icon(it.icon, color: Colors.black, size: 26),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
