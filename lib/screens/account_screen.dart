import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/app_settings_provider.dart';
import '../core/theme.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final emp  = auth.employee;
    final initials = (emp?.fullName ?? '?').trim().isNotEmpty
        ? emp!.fullName.trim().split(RegExp(r'\s+')).map((w) => w[0]).take(2).join().toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text('Tài khoản', style: TextStyle(color: AppTheme.text, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.accent.withOpacity(0.4), width: 1.5),
                  ),
                  child: Text(initials, style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w800, fontSize: 18)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(emp?.fullName ?? '-', style: TextStyle(color: AppTheme.text, fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(emp?.employeeCode ?? '', style: TextStyle(color: AppTheme.text.withOpacity(0.45), fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (emp?.branchName != null || emp?.departmentName != null || emp?.positionName != null || emp?.email != null)
            _SectionCard(
              title: 'Thông tin công việc',
              children: [
                if (emp?.branchName != null) _InfoRow(icon: Icons.business, label: 'Chi nhánh', value: emp!.branchName!),
                if (emp?.departmentName != null) _InfoRow(icon: Icons.group, label: 'Phòng ban', value: emp!.departmentName!),
                if (emp?.positionName != null) _InfoRow(icon: Icons.work, label: 'Chức vụ', value: emp!.positionName!),
                if (emp?.email != null) _InfoRow(icon: Icons.email_outlined, label: 'Email', value: emp!.email!),
              ],
            ),
          const SizedBox(height: 16),

          _SectionCard(
            title: 'Cài đặt',
            children: [
              _ThemeTile(),
              _TextSizeTile(),
              _SettingTile(
                icon: Icons.info_outline,
                label: 'Giới thiệu ứng dụng',
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _SectionCard(
            children: [
              _SettingTile(
                icon: Icons.logout,
                label: 'Đăng xuất',
                labelColor: Colors.redAccent,
                iconColor: Colors.redAccent,
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Chấm Công', style: TextStyle(color: AppTheme.text)),
        content: Text('Ứng dụng chấm công nhân viên\nPhiên bản 1.0.0',
            style: TextStyle(color: AppTheme.text.withOpacity(0.7))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Đóng', style: TextStyle(color: AppTheme.accent))),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Đăng xuất', style: TextStyle(color: AppTheme.text)),
        content: Text('Bạn có chắc muốn đăng xuất?', style: TextStyle(color: AppTheme.text.withOpacity(0.7))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Hủy', style: TextStyle(color: AppTheme.text.withOpacity(0.54)))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AuthProvider>().logout();
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  const _SectionCard({this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(title!,
                style: TextStyle(color: AppTheme.text.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
          ),
        ...children,
        const SizedBox(height: 4),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    child: Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.text.withOpacity(0.38)),
        const SizedBox(width: 10),
        Text('$label: ', style: TextStyle(color: AppTheme.text.withOpacity(0.4), fontSize: 12.5)),
        Expanded(
          child: Text(value,
              style: TextStyle(color: AppTheme.text.withOpacity(0.7), fontSize: 12.5, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Color? iconColor;
  final VoidCallback onTap;
  const _SettingTile({required this.icon, required this.label, required this.onTap, this.labelColor, this.iconColor});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor ?? AppTheme.text.withOpacity(0.6)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(color: labelColor ?? AppTheme.text, fontSize: 13.5, fontWeight: FontWeight.w600))),
          Icon(Icons.chevron_right, size: 18, color: AppTheme.text.withOpacity(0.3)),
        ],
      ),
    ),
  );
}

class _ThemeTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.brightness_6_outlined, size: 18, color: AppTheme.text.withOpacity(0.6)),
              const SizedBox(width: 12),
              Expanded(child: Text('Giao diện', style: TextStyle(color: AppTheme.text, fontSize: 13.5, fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ChoiceChip(
                  label: 'Tối',
                  icon: Icons.dark_mode_outlined,
                  selected: settings.isDarkMode,
                  onTap: () => context.read<AppSettingsProvider>().setDarkMode(true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ChoiceChip(
                  label: 'Sáng',
                  icon: Icons.light_mode_outlined,
                  selected: !settings.isDarkMode,
                  onTap: () => context.read<AppSettingsProvider>().setDarkMode(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceChip({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppTheme.accent.withOpacity(0.15) : AppTheme.text.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: selected ? AppTheme.accent : AppTheme.text.withOpacity(0.7)),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: selected ? AppTheme.accent : AppTheme.text.withOpacity(0.7),
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
        ],
      ),
    ),
  );
}

class _TextSizeTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    const options = [(scale: 0.9, label: 'Nhỏ'), (scale: 1.0, label: 'Vừa'), (scale: 1.2, label: 'Lớn')];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.text_fields, size: 18, color: AppTheme.text.withOpacity(0.6)),
              const SizedBox(width: 12),
              Expanded(child: Text('Cỡ chữ', style: TextStyle(color: AppTheme.text, fontSize: 13.5, fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: options.map((o) {
              final selected = (settings.textScale - o.scale).abs() < 0.01;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => context.read<AppSettingsProvider>().setTextScale(o.scale),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.accent.withOpacity(0.15) : AppTheme.text.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
                      ),
                      child: Text(o.label,
                          style: TextStyle(
                              color: selected ? AppTheme.accent : AppTheme.text.withOpacity(0.7),
                              fontSize: 12.5 * o.scale,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
