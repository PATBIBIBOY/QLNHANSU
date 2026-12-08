import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'attendance_payroll_screen.dart';
import 'materials_screen.dart';
import 'projects_screen.dart';
import 'staff_screen.dart';
import 'statistics_screen.dart';
import 'user_management_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    _NavItem(
      label: 'Công trình',
      icon: Icons.apartment_outlined,
      selectedIcon: Icons.apartment_rounded,
    ),
    _NavItem(
      label: 'Nhân sự',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
    ),
    _NavItem(
      label: 'Vật tư',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
    ),
    _NavItem(
      label: 'Chấm công',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check_rounded,
    ),
    _NavItem(
      label: 'Thống kê',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
    ),
  ];

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const ProjectsScreen();
      case 1:
        return const StaffScreen();
      case 2:
        return const MaterialsScreen();
      case 3:
        return const AttendancePayrollScreen();
      case 4:
        return const StatisticsScreen();
      default:
        return const ProjectsScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final user = appState.currentUser!;
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.engineering_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _destinations[_selectedIndex].label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // Quick user switcher menu for multi-user workflow
          PopupMenuButton<String>(
            tooltip: 'Đổi người dùng / Tài khoản',
            onSelected: (val) {
              if (val == 'manage_users') {
                showDialog(
                  context: context,
                  builder: (_) => const UserManagementDialog(),
                );
              } else if (val == 'logout') {
                appState.logout();
              } else if (val.startsWith('switch:')) {
                appState.quickLogin(val.substring(7));
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      user.role.label,
                      style: TextStyle(fontSize: 12, color: user.role.color),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              if (appState.canManageUsers)
                const PopupMenuItem<String>(
                  value: 'manage_users',
                  child: Row(
                    children: [
                      Icon(Icons.manage_accounts_outlined, size: 19),
                      SizedBox(width: 8),
                      Text('Quản lý người dùng'),
                    ],
                  ),
                ),
              const PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  'Chuyển nhanh tài khoản:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              ...appState.users.where((u) => u.id != user.id).map(
                    (u) => PopupMenuItem<String>(
                      value: 'switch:${u.id}',
                      child: Row(
                        children: [
                          Icon(Icons.switch_account_outlined,
                              size: 18, color: u.role.color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${u.fullName} (${u.role == UserRole.admin ? 'Admin' : u.role == UserRole.siteManager ? 'Chỉ huy' : 'Kế toán'})',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 19, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: user.role.color.withValues(alpha: 0.14),
                    child: Text(
                      user.fullName.characters.first.toUpperCase(),
                      style: TextStyle(
                        color: user.role.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (MediaQuery.sizeOf(context).width >= 480) ...[
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                        StatusBadge(
                          label: user.role == UserRole.admin
                              ? 'Admin'
                              : user.role == UserRole.siteManager
                                  ? 'Chỉ huy trưởng'
                                  : 'Kế toán',
                          color: user.role.color,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: _destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
