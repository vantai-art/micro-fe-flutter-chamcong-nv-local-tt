import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/app_settings_provider.dart';
import '../core/theme.dart';
import '../widgets/shift_row.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  const HomeScreen({super.key, this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<AttendanceProvider>();
      prov.load();
      prov.loadMonthlySummary();
    });
  }

  Future<void> _refresh() async {
    final prov = context.read<AttendanceProvider>();
    await Future.wait([
      prov.load(),
      prov.loadMonthlySummary(),
      context.read<AuthProvider>().refreshEmployee(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<AttendanceProvider>();
    final emp  = auth.employee;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface,
        onRefresh: _refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _HeaderBanner(
              name: emp?.fullName ?? 'Nhân viên',
              code: emp?.employeeCode ?? '',
              summary: prov.monthlySummary,
              onSeeMore: () => widget.onNavigate?.call(1),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _TodayShiftsCard(shifts: prov.todayShifts, totalHours: prov.todayWorkedHours),
                  const SizedBox(height: 16),
                  _QuickCheckCard(
                    canCheckIn: prov.activeShift == null,
                    canCheckOut: prov.activeShift != null,
                    onTap: () => widget.onNavigate?.call(2),
                  ),
                  if (emp?.branchName != null) ...[
                    const SizedBox(height: 16),
                    _InfoCard(emp: emp!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
class _HeaderBanner extends StatelessWidget {
  final String name;
  final String code;
  final Map<String, dynamic>? summary;
  final VoidCallback onSeeMore;
  const _HeaderBanner({required this.name, required this.code, this.summary, required this.onSeeMore});

  @override
  Widget build(BuildContext context) {
    final now  = DateTime.now();
    final days = ['Chủ nhật','Thứ hai','Thứ ba','Thứ tư','Thứ năm','Thứ sáu','Thứ bảy'];
    final present = summary?['presentDays'] ?? 0;
    final late_   = summary?['lateDays'] ?? 0;
    final absent  = summary?['absentDays'] ?? 0;
    final initials = name.trim().isNotEmpty
        ? name.trim().split(RegExp(r'\s+')).map((w) => w[0]).take(2).join().toUpperCase()
        : '?';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 40),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF16a34a), Color(0xFF15803d)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52, height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
                ),
                child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('$code · ${days[now.weekday % 7]}, ${now.day.toString().padLeft(2,'0')}/${now.month.toString().padLeft(2,'0')}',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 16, right: 16, bottom: -28,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                _StatItem(value: '$present', label: 'Công làm', color: Colors.greenAccent),
                _VDivider(),
                _StatItem(value: '$late_', label: 'Đi muộn', color: Colors.orangeAccent),
                _VDivider(),
                _StatItem(value: '$absent', label: 'Nghỉ làm', color: Colors.redAccent),
                InkWell(
                  onTap: onSeeMore,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.15), shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded, color: AppTheme.accent, size: 18),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1, height: 30,
    color: AppTheme.border,
    margin: const EdgeInsets.symmetric(horizontal: 4),
  );
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: AppTheme.text.withOpacity(0.5), fontSize: 10.5)),
      ],
    ),
  );
}

// ──────────────────────────────────────────────────────────
class _TodayShiftsCard extends StatelessWidget {
  final List<Attendance> shifts;
  final double totalHours;
  const _TodayShiftsCard({required this.shifts, required this.totalHours});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: AppTheme.accent, size: 16),
              const SizedBox(width: 6),
              Text('Hôm nay', style: TextStyle(color: AppTheme.text.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w600)),
              const Spacer(),
              if (totalHours > 0)
                Text('${totalHours.toStringAsFixed(1)}h',
                    style: const TextStyle(color: AppTheme.accent, fontSize: 13, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 14),
          if (shifts.isEmpty)
            Text('Chưa chấm công hôm nay', style: TextStyle(color: AppTheme.text.withOpacity(0.35), fontSize: 12.5))
          else
            Column(
              children: [
                for (int i = 0; i < shifts.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  ShiftRow(index: i + 1, att: shifts[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _QuickCheckCard extends StatelessWidget {
  final bool canCheckIn;
  final bool canCheckOut;
  final VoidCallback onTap;
  const _QuickCheckCard({required this.canCheckIn, required this.canCheckOut, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final label = canCheckIn ? 'Đi tới Check-in' : (canCheckOut ? 'Đi tới Check-out' : 'Đã hoàn tất chấm công hôm nay');
    final icon  = canCheckIn ? Icons.login_rounded : (canCheckOut ? Icons.logout_rounded : Icons.check_circle_outline);
    final color = canCheckIn ? Colors.green : (canCheckOut ? Colors.red : Colors.blueGrey);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14))),
            Icon(Icons.chevron_right, color: color.withOpacity(0.6)),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final dynamic emp;
  const _InfoCard({required this.emp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Thông tin làm việc',
              style: TextStyle(color: AppTheme.text.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
          const SizedBox(height: 10),
          if (emp.branchName != null)
            _Row(icon: Icons.business, label: 'Chi nhánh', value: emp.branchName),
          if (emp.departmentName != null)
            _Row(icon: Icons.group, label: 'Phòng ban', value: emp.departmentName),
          if (emp.positionName != null)
            _Row(icon: Icons.work, label: 'Chức vụ', value: emp.positionName),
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
        Icon(icon, size: 14, color: AppTheme.text.withOpacity(0.38)),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: AppTheme.text.withOpacity(0.4), fontSize: 12)),
        Expanded(
          child: Text(value ?? '-',
              style: TextStyle(color: AppTheme.text.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}
