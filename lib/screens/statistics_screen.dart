import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  void _shiftMonth(int delta) {
    final next = DateTime(_selectedYear, _selectedMonth + delta, 1);
    setState(() {
      _selectedYear = next.year;
      _selectedMonth = next.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final projects = appState.visibleProjects;
    final employees = appState.visibleEmployees;
    final materials = appState.visibleMaterials;
    final payroll = appState.monthlyPayroll(
      year: _selectedYear,
      month: _selectedMonth,
    );
    final monthRecords = appState.monthlyRecordsForScope(
      year: _selectedYear,
      month: _selectedMonth,
    );

    final activeProjects =
        projects.where((p) => p.status == ProjectStatus.active).length;
    final totalPayroll = payroll.fold<double>(0, (s, p) => s + p.netSalary);
    final totalWorkUnits =
        payroll.fold<double>(0, (s, p) => s + p.totalWorkUnits);
    final totalStockValue =
        materials.fold<double>(0, (s, m) => s + m.remainingValue);
    final totalUsedMatValue =
        materials.fold<double>(0, (s, m) => s + m.usedValue);
    final lowStockCount = materials.where((m) => m.isLowStock).length;

    // Attendance distribution
    final fullCount =
        monthRecords.where((r) => r.status == AttendanceStatus.full).length;
    final overtimeCount =
        monthRecords.where((r) => r.status == AttendanceStatus.overtime).length;
    final halfCount =
        monthRecords.where((r) => r.status == AttendanceStatus.half).length;
    final absentCount =
        monthRecords.where((r) => r.status == AttendanceStatus.absent).length;

    // Per-project metrics
    final projectStats = projects.map((p) {
      final pStaff = appState.employeesInProject(p.id);
      final pPayroll = appState.monthlyPayroll(
        year: _selectedYear,
        month: _selectedMonth,
        projectId: p.id,
      );
      final pWork = pPayroll.fold<double>(0, (s, e) => s + e.totalWorkUnits);
      final pCost = pPayroll.fold<double>(0, (s, e) => s + e.netSalary);
      final pMats = appState.materialsInProject(p.id);
      final pImportedVal = pMats.fold<double>(0, (s, m) => s + m.importedValue);
      final pUsedVal = pMats.fold<double>(0, (s, m) => s + m.usedValue);
      final pRemainVal = pMats.fold<double>(0, (s, m) => s + m.remainingValue);
      return _ProjectStat(
        project: p,
        staffCount: pStaff.length,
        totalWorkUnits: pWork,
        payrollCost: pCost,
        materialCount: pMats.length,
        importedValue: pImportedVal,
        usedValue: pUsedVal,
        remainingValue: pRemainVal,
      );
    }).toList();

    final maxPayroll = projectStats.fold<double>(
      1,
      (m, item) => math.max(m, item.payrollCost),
    );
    final maxMatVal = projectStats.fold<double>(
      1,
      (m, item) => math.max(m, item.importedValue),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined, color: AppTheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Báo cáo thống kê ${AppFormatters.monthYear(_selectedYear, _selectedMonth)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tháng trước',
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Tháng sau',
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 920
                ? 4
                : constraints.maxWidth >= 560
                    ? 2
                    : 1;
            final cards = [
              StatCard(
                title: 'Công trình quản lý',
                value: '${projects.length}',
                subtitle: '$activeProjects đang thi công',
                icon: Icons.apartment_rounded,
                color: AppTheme.primary,
              ),
              StatCard(
                title: 'Nhân sự theo dõi',
                value: '${employees.length} người',
                subtitle: '${AppFormatters.quantity(totalWorkUnits)} ngày công tháng',
                icon: Icons.groups_rounded,
                color: const Color(0xFF3B82F6),
              ),
              StatCard(
                title: 'Quỹ lương tháng',
                value: AppFormatters.compactCurrency(totalPayroll),
                subtitle: AppFormatters.currency(totalPayroll),
                icon: Icons.payments_rounded,
                color: AppTheme.accent,
              ),
              StatCard(
                title: 'Giá trị tồn vật tư',
                value: AppFormatters.compactCurrency(totalStockValue),
                subtitle: lowStockCount > 0
                    ? '$lowStockCount vật tư sắp hết • Đã dùng ${AppFormatters.compactCurrency(totalUsedMatValue)}'
                    : 'Đã dùng ${AppFormatters.compactCurrency(totalUsedMatValue)}',
                icon: Icons.inventory_2_rounded,
                color: const Color(0xFF10B981),
              ),
            ];

            if (cols == 1) {
              return Column(
                children: cards
                    .map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: c,
                        ))
                    .toList(),
              );
            }

            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 4 ? 2.1 : 2.5,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 14),
        // Attendance distribution card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tỷ lệ chấm công trong tháng',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tổng ${monthRecords.length} lượt chấm công đã ghi nhận',
                  style: const TextStyle(
                      fontSize: 12.5, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                if (monthRecords.isEmpty)
                  const Text(
                    'Chưa có dữ liệu chấm công trong tháng này.',
                    style: TextStyle(color: AppTheme.textMuted),
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 16,
                      child: Row(
                        children: [
                          if (fullCount > 0)
                            Expanded(
                              flex: fullCount,
                              child: Container(
                                  color: AttendanceStatus.full.color),
                            ),
                          if (overtimeCount > 0)
                            Expanded(
                              flex: overtimeCount,
                              child: Container(
                                  color: AttendanceStatus.overtime.color),
                            ),
                          if (halfCount > 0)
                            Expanded(
                              flex: halfCount,
                              child: Container(
                                  color: AttendanceStatus.half.color),
                            ),
                          if (absentCount > 0)
                            Expanded(
                              flex: absentCount,
                              child: Container(
                                  color: AttendanceStatus.absent.color),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _LegendItem(
                        color: AttendanceStatus.full.color,
                        label: 'Đủ công',
                        count: fullCount,
                        total: monthRecords.length,
                      ),
                      _LegendItem(
                        color: AttendanceStatus.overtime.color,
                        label: 'Tăng ca',
                        count: overtimeCount,
                        total: monthRecords.length,
                      ),
                      _LegendItem(
                        color: AttendanceStatus.half.color,
                        label: 'Nửa công',
                        count: halfCount,
                        total: monthRecords.length,
                      ),
                      _LegendItem(
                        color: AttendanceStatus.absent.color,
                        label: 'Nghỉ',
                        count: absentCount,
                        total: monthRecords.length,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Payroll bar chart by project
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chi phí nhân công theo công trình',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                if (projectStats.isEmpty)
                  const Text('Chưa có công trình.',
                      style: TextStyle(color: AppTheme.textMuted))
                else
                  ...projectStats.map((ps) {
                    final ratio = (ps.payrollCost / maxPayroll).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${ps.project.code} • ${ps.project.name}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              Text(
                                '${AppFormatters.quantity(ps.totalWorkUnits)} công • ${AppFormatters.currency(ps.payrollCost)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppTheme.accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 10,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.primary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Materials value by project
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thống kê nguyên vật liệu theo công trình',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'So sánh giá trị đã sử dụng và tồn kho còn dư (VNĐ)',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                if (projectStats.isEmpty)
                  const Text('Chưa có công trình.',
                      style: TextStyle(color: AppTheme.textMuted))
                else
                  ...projectStats.map((ps) {
                    final usedRatio =
                        (ps.usedValue / maxMatVal).clamp(0.0, 1.0);
                    final remainRatio =
                        (ps.remainingValue / maxMatVal).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${ps.project.name} (${ps.materialCount} loại)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              Text(
                                'Nhập: ${AppFormatters.compactCurrency(ps.importedValue)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: SizedBox(
                                    height: 12,
                                    child: Stack(
                                      children: [
                                        Container(
                                            color: const Color(0xFFE2E8F0)),
                                        FractionallySizedBox(
                                          widthFactor:
                                              (usedRatio + remainRatio)
                                                  .clamp(0.0, 1.0),
                                          child: Container(
                                              color: const Color(0xFF10B981)),
                                        ),
                                        FractionallySizedBox(
                                          widthFactor: usedRatio,
                                          child: Container(
                                              color: AppTheme.accent),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Đã dùng: ${AppFormatters.currency(ps.usedValue)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Còn dư: ${AppFormatters.currency(ps.remainingValue)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF10B981),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProjectStat {
  const _ProjectStat({
    required this.project,
    required this.staffCount,
    required this.totalWorkUnits,
    required this.payrollCost,
    required this.materialCount,
    required this.importedValue,
    required this.usedValue,
    required this.remainingValue,
  });

  final Project project;
  final int staffCount;
  final double totalWorkUnits;
  final double payrollCost;
  final int materialCount;
  final double importedValue;
  final double usedValue;
  final double remainingValue;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  final Color color;
  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count ($pct%)',
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
