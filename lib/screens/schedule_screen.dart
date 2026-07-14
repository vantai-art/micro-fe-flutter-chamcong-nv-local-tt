import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/attendance_provider.dart';
import '../providers/app_settings_provider.dart';
import '../core/theme.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  int _month = DateTime.now().month;
  int _year  = DateTime.now().year;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<AttendanceProvider>();
      prov.loadHistory();
      prov.loadMonthlySummary(month: _month, year: _year);
      prov.loadMonthAttendances(month: _month, year: _year);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _changeMonth(int m, int y) {
    setState(() { _month = m; _year = y; _selectedDay = null; });
    final prov = context.read<AttendanceProvider>();
    prov.loadMonthlySummary(month: m, year: y);
    prov.loadMonthAttendances(month: m, year: y);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettingsProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text('Lịch làm việc', style: TextStyle(color: AppTheme.text, fontSize: 16, fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.text.withOpacity(0.38),
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Lịch tháng'),
            Tab(text: '30 ngày gần đây'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _CalendarTab(
            month: _month,
            year: _year,
            selectedDay: _selectedDay,
            onMonthChanged: _changeMonth,
            onDaySelected: (d) => setState(() => _selectedDay = d),
          ),
          _HistoryTab(),
        ],
      ),
    );
  }
}

// ── Tab 1: month calendar with colored dots ─────────────────────
class _CalendarTab extends StatelessWidget {
  final int month;
  final int year;
  final DateTime? selectedDay;
  final void Function(int month, int year) onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;
  const _CalendarTab({
    required this.month,
    required this.year,
    required this.selectedDay,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AttendanceProvider>();
    final summary = prov.monthlySummary;
    final byDate  = <String, List<Attendance>>{};
    for (final a in prov.monthAttendances) {
      if (a.attendanceDate == null) continue;
      byDate.putIfAbsent(a.attendanceDate!, () => []).add(a);
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          color: AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: AppTheme.text.withOpacity(0.7)),
                onPressed: () {
                  int m = month - 1, y = year;
                  if (m < 1) { m = 12; y--; }
                  onMonthChanged(m, y);
                },
              ),
              Text('Tháng $month / $year',
                  style: TextStyle(color: AppTheme.text, fontWeight: FontWeight.w700, fontSize: 15)),
              IconButton(
                icon: Icon(Icons.chevron_right, color: AppTheme.text.withOpacity(0.7)),
                onPressed: () {
                  int m = month + 1, y = year;
                  if (m > 12) { m = 1; y++; }
                  onMonthChanged(m, y);
                },
              ),
            ],
          ),
        ),
        if (summary != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                _MiniStat(value: '${summary['presentDays'] ?? 0}', label: 'Công làm', color: Colors.green),
                _MiniStat(value: '${summary['lateDays'] ?? 0}', label: 'Đi muộn', color: Colors.orange),
                _MiniStat(value: '${summary['absentDays'] ?? 0}', label: 'Nghỉ làm', color: Colors.red),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: prov.isLoadingMonth
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator(color: AppTheme.accent)),
                )
              : _MonthGrid(
                  month: month,
                  year: year,
                  byDate: byDate,
                  selectedDay: selectedDay,
                  onDaySelected: onDaySelected,
                ),
        ),
        if (selectedDay != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _ShiftDetailCard(
              day: selectedDay!,
              shifts: byDate[DateFormat('yyyy-MM-dd').format(selectedDay!)] ?? const [],
            ),
          ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MiniStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: AppTheme.text.withOpacity(0.45), fontSize: 10.5)),
        ],
      ),
    ),
  );
}

class _MonthGrid extends StatelessWidget {
  final int month;
  final int year;
  final Map<String, List<Attendance>> byDate;
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onDaySelected;
  const _MonthGrid({
    required this.month,
    required this.year,
    required this.byDate,
    required this.selectedDay,
    required this.onDaySelected,
  });

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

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

  // 1 ngày có thể có nhiều ca → ưu tiên hiện màu của trạng thái "đáng chú ý" nhất.
  static const _priority = ['ABSENT', 'LATE', 'HALF_DAY', 'LEAVE', 'ON_TIME'];
  Color? _dayColor(List<Attendance>? shifts) {
    if (shifts == null || shifts.isEmpty) return null;
    for (final p in _priority) {
      if (shifts.any((a) => a.status == p)) return _statusColor(p);
    }
    return _statusColor(shifts.first.status);
  }

  @override
  Widget build(BuildContext context) {
    final firstDay   = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leading    = firstDay.weekday - 1; // Monday = 1 → 0 leading blanks
    final today      = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Row(
            children: _weekdays
                .map((w) => Expanded(
                      child: Center(
                        child: Text(w,
                            style: TextStyle(color: AppTheme.text.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
            itemCount: leading + daysInMonth,
            itemBuilder: (_, i) {
              if (i < leading) return const SizedBox();
              final day  = i - leading + 1;
              final date = DateTime(year, month, day);
              final key  = DateFormat('yyyy-MM-dd').format(date);
              final dayColor = _dayColor(byDate[key]);
              final isToday    = date.year == today.year && date.month == today.month && date.day == today.day;
              final isSelected = selectedDay != null &&
                  date.year == selectedDay!.year && date.month == selectedDay!.month && date.day == selectedDay!.day;

              return InkWell(
                onTap: () => onDaySelected(date),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppTheme.accent.withOpacity(0.25) : null,
                    border: isToday ? Border.all(color: AppTheme.accent, width: 1.4) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$day',
                          style: TextStyle(
                              color: isSelected ? AppTheme.accent : AppTheme.text.withOpacity(0.85),
                              fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w500,
                              fontSize: 13)),
                      const SizedBox(height: 2),
                      Container(
                        width: 5, height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dayColor ?? Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ShiftDetailCard extends StatelessWidget {
  final DateTime day;
  final List<Attendance> shifts;
  const _ShiftDetailCard({required this.day, required this.shifts});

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

  static const _days = ['Chủ nhật','Thứ hai','Thứ ba','Thứ tư','Thứ năm','Thứ sáu','Thứ bảy'];

  @override
  Widget build(BuildContext context) {
    final dateStr = '${_days[day.weekday % 7]}, ${DateFormat('dd/MM/yyyy').format(day)}';
    return Container(
      padding: const EdgeInsets.all(16),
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
              Expanded(
                child: Text(dateStr,
                    style: TextStyle(color: AppTheme.text, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              if (shifts.length > 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
                  ),
                  child: Text('${shifts.length} ca',
                      style: const TextStyle(color: AppTheme.accent, fontSize: 10.5, fontWeight: FontWeight.w600)),
                )
              else if (shifts.length == 1 && shifts.first.status != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor(shifts.first.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor(shifts.first.status).withOpacity(0.4)),
                  ),
                  child: Text(shifts.first.statusLabel,
                      style: TextStyle(color: _statusColor(shifts.first.status), fontSize: 10.5, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (shifts.isEmpty)
            Text('Không có dữ liệu chấm công', style: TextStyle(color: AppTheme.text.withOpacity(0.35), fontSize: 12.5))
          else
            Column(
              children: [
                for (int i = 0; i < shifts.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _ShiftBlock(index: i + 1, att: shifts[i], showIndex: shifts.length > 1),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ShiftBlock extends StatelessWidget {
  final int index;
  final Attendance att;
  final bool showIndex;
  const _ShiftBlock({required this.index, required this.att, required this.showIndex});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showIndex || att.shiftName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                if (showIndex) ...[
                  Icon(Icons.circle, size: 6, color: AppTheme.accent),
                  const SizedBox(width: 6),
                  Text('Ca $index', style: TextStyle(color: AppTheme.text.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                ],
                if (att.shiftName != null) ...[
                  Icon(Icons.schedule, size: 13, color: AppTheme.text.withOpacity(0.4)),
                  const SizedBox(width: 4),
                  Text(att.shiftName!, style: TextStyle(color: AppTheme.text.withOpacity(0.5), fontSize: 12)),
                ],
              ],
            ),
          ),
        Row(
          children: [
            Expanded(child: _KV(label: 'Giờ vào', value: att.checkInDisplay, color: Colors.green)),
            const SizedBox(width: 10),
            Expanded(child: _KV(label: 'Giờ ra', value: att.checkOutDisplay, color: Colors.red)),
            if (att.workedHours != null) ...[
              const SizedBox(width: 10),
              Expanded(child: _KV(label: 'Giờ làm', value: '${att.workedHours!.toStringAsFixed(1)}h', color: Colors.blue)),
            ],
          ],
        ),
      ],
    );
  }
}

class _KV extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _KV({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Column(
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(color: AppTheme.text.withOpacity(0.4), fontSize: 10.5)),
      ],
    ),
  );
}

// ── Tab 2: 30-day history list ────────────────────────────────────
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
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              fmtDate,
              style: TextStyle(color: AppTheme.text, fontWeight: FontWeight.w600, fontSize: 13),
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
        Icon(icon, size: 12, color: missing ? AppTheme.text.withOpacity(0.24) : color),
        const SizedBox(width: 3),
        Text(
          time,
          style: TextStyle(
              color: missing ? AppTheme.text.withOpacity(0.24) : color,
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
                color: AppTheme.text.withOpacity(0.15), size: 52),
            const SizedBox(height: 12),
            Text(msg,
                style: TextStyle(
                    color: AppTheme.text.withOpacity(0.3), fontSize: 13)),
          ],
        ),
      );
}
