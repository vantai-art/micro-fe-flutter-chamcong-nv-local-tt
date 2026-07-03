import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/attendance_provider.dart';
import '../core/theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear  = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<AttendanceProvider>();
      prov.loadHistory();
      prov.loadMonthlySummary(month: _selectedMonth, year: _selectedYear);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: const Text(
          'Lịch sử chấm công',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        iconTheme: const IconThemeData(color: Colors.white70),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: '30 ngày gần đây'),
            Tab(text: 'Tháng này'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _HistoryTab(),
          _SummaryTab(
            selectedMonth: _selectedMonth,
            selectedYear:  _selectedYear,
            onMonthChanged: (m, y) {
              setState(() { _selectedMonth = m; _selectedYear = y; });
              context.read<AttendanceProvider>()
                  .loadMonthlySummary(month: m, year: y);
            },
          ),
        ],
      ),
    );
  }
}

// ── Tab 1: 30-day history list ────────────────────────────────────
class _HistoryTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AttendanceProvider>();
    if (prov.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.accent));
    }
    if (prov.error != null) return _ErrorView(prov.error!);
    if (prov.history.isEmpty) return const _EmptyView('Không có dữ liệu chấm công');
    return RefreshIndicator(
      color: AppTheme.accent,
      backgroundColor: AppTheme.surface,
      onRefresh: () => prov.loadHistory(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: prov.history.length,
        itemBuilder: (_, i) => _AttendanceRow(prov.history[i]),
      ),
    );
  }
}

// ── Tab 2: Monthly summary ────────────────────────────────────────
class _SummaryTab extends StatelessWidget {
  final int selectedMonth;
  final int selectedYear;
  final void Function(int month, int year) onMonthChanged;
  const _SummaryTab({
    required this.selectedMonth,
    required this.selectedYear,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AttendanceProvider>();
    final summary = prov.monthlySummary;

    return Column(
      children: [
        // Month navigation
        Container(
          color: AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white70),
                onPressed: () {
                  int m = selectedMonth - 1, y = selectedYear;
                  if (m < 1) { m = 12; y--; }
                  onMonthChanged(m, y);
                },
              ),
              Text(
                'Tháng $selectedMonth / $selectedYear',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white70),
                onPressed: () {
                  int m = selectedMonth + 1, y = selectedYear;
                  if (m > 12) { m = 1; y++; }
                  onMonthChanged(m, y);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: prov.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
              : summary == null
                  ? const _EmptyView('Không có dữ liệu tháng này')
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _SummaryGrid(summary),
                        const SizedBox(height: 14),
                        _WorkHoursCard(summary),
                      ],
                    ),
        ),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final Map<String, dynamic> s;
  const _SummaryGrid(this.s);

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'label': 'Đúng giờ',
        'value': s['presentDays'] ?? 0,
        'color': Colors.green,
        'icon': Icons.check_circle_outline,
      },
      {
        'label': 'Đi trễ',
        'value': s['lateDays'] ?? 0,
        'color': Colors.orange,
        'icon': Icons.watch_later_outlined,
      },
      {
        'label': 'Vắng mặt',
        'value': s['absentDays'] ?? 0,
        'color': Colors.red,
        'icon': Icons.cancel_outlined,
      },
      {
        'label': 'Nghỉ phép',
        'value': s['leaveDays'] ?? 0,
        'color': Colors.blue,
        'icon': Icons.event_busy_outlined,
      },
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final it    = items[i];
        final color = it['color'] as Color;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(it['icon'] as IconData, color: color, size: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${it['value']}',
                    style: TextStyle(
                        color: color, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'ngày',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.35), fontSize: 11),
                  ),
                ],
              ),
              Text(
                it['label'] as String,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkHoursCard extends StatelessWidget {
  final Map<String, dynamic> s;
  const _WorkHoursCard(this.s);

  @override
  Widget build(BuildContext context) {
    final worked   = (s['totalWorkedHours']   as num?)?.toDouble() ?? 0.0;
    final overtime = (s['totalOvertimeHours'] as num?)?.toDouble() ?? 0.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tổng giờ làm việc',
            style: TextStyle(
                color: Colors.white.withOpacity(0.45),
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _HourBox(
                  label: 'Giờ làm',
                  value: '${worked.toStringAsFixed(1)}h',
                  color: Colors.green),
              const SizedBox(width: 10),
              _HourBox(
                  label: 'Tăng ca',
                  value: '${overtime.toStringAsFixed(1)}h',
                  color: Colors.amber),
            ],
          ),
        ],
      ),
    );
  }
}

class _HourBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _HourBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.4), fontSize: 11)),
            ],
          ),
        ),
      );
}

// ── Attendance row ────────────────────────────────────────────────
class _AttendanceRow extends StatelessWidget {
  final Attendance att;
  const _AttendanceRow(this.att);

  Color _statusColor() {
    switch (att.status) {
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
    String fmtDate = att.attendanceDate ?? '--';
    try {
      fmtDate = DateFormat('dd/MM/yyyy').format(DateTime.parse(att.attendanceDate!));
    } catch (_) {}

    final sc = _statusColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              fmtDate,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _TimeChip(time: att.checkInDisplay,  color: Colors.green, icon: Icons.login),
                const SizedBox(width: 8),
                _TimeChip(time: att.checkOutDisplay, color: Colors.red,   icon: Icons.logout),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: sc.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: sc.withOpacity(0.35)),
            ),
            child: Text(
              att.statusLabel,
              style: TextStyle(color: sc, fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String time;
  final Color color;
  final IconData icon;
  const _TimeChip({required this.time, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final missing = time == '--:--';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: missing ? Colors.white24 : color),
        const SizedBox(width: 3),
        Text(
          time,
          style: TextStyle(
              color: missing ? Colors.white24 : color,
              fontSize: 12,
              fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String msg;
  const _ErrorView(this.msg);
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 36),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(msg,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                  textAlign: TextAlign.center),
            ),
          ],
        ),
      );
}

class _EmptyView extends StatelessWidget {
  final String msg;
  const _EmptyView(this.msg);
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                color: Colors.white.withOpacity(0.15), size: 52),
            const SizedBox(height: 12),
            Text(msg,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.3), fontSize: 13)),
          ],
        ),
      );
}
