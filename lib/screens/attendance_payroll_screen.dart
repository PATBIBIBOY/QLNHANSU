import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class AttendancePayrollScreen extends StatefulWidget {
  const AttendancePayrollScreen({super.key});

  @override
  State<AttendancePayrollScreen> createState() =>
      _AttendancePayrollScreenState();
}

class _AttendancePayrollScreenState extends State<AttendancePayrollScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  DateTime _selectedDate = AppFormatters.dateOnly(DateTime.now());
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  String? _projectFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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

    return Column(
      children: [
        Material(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(
                icon: Icon(Icons.fact_check_outlined, size: 19),
                text: 'Chấm công theo ngày',
              ),
              Tab(
                icon: Icon(Icons.payments_outlined, size: 19),
                text: 'Tính lương cuối tháng',
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Tất cả công trình'),
                selected: _projectFilter == null,
                onSelected: (_) => setState(() => _projectFilter = null),
              ),
              const SizedBox(width: 8),
              ...projects.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${p.code} - ${p.name}'),
                    selected: _projectFilter == p.id,
                    onSelected: (_) => setState(() => _projectFilter = p.id),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildDailyAttendanceTab(context, appState),
              _buildMonthlyPayrollTab(context, appState),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDailyAttendanceTab(BuildContext context, AppState appState) {
    final employees = appState.visibleEmployees.where((e) {
      if (e.projectId == null) return false;
      if (_projectFilter != null && e.projectId != _projectFilter) return false;
      return true;
    }).toList();

    final hasEditable = employees.any(
      (e) => e.projectId != null && appState.canEditProjectResources(e.projectId!),
    );

    var checkedCount = 0;
    var totalUnitsToday = 0.0;
    for (final emp in employees) {
      final rec = appState.getAttendance(emp.id, _selectedDate);
      if (rec != null) {
        checkedCount++;
        totalUnitsToday += rec.status.workValue;
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Ngày trước',
                        onPressed: () => setState(() => _selectedDate =
                            _selectedDate.subtract(const Duration(days: 1))),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2024),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _selectedDate =
                                  AppFormatters.dateOnly(picked));
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.calendar_month_outlined,
                                    size: 18, color: AppTheme.primary),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '${AppFormatters.weekdayVi(_selectedDate)}, ${AppFormatters.date(_selectedDate)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ngày sau',
                        onPressed: () => setState(() => _selectedDate =
                            _selectedDate.add(const Duration(days: 1))),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const Divider(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Đã chấm: $checkedCount/${employees.length} người • Tổng công ngày: ${AppFormatters.quantity(totalUnitsToday)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (hasEditable && employees.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            appState.markAllAttendance(
                              employees: employees,
                              date: _selectedDate,
                              status: AttendanceStatus.full,
                            );
                          },
                          icon: const Icon(Icons.done_all_rounded, size: 18),
                          label: const Text('Chấm đủ tất cả'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: employees.isEmpty
              ? const EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'Không có nhân sự thuộc công trình nào để chấm công',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: employees.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final emp = employees[index];
                    final proj = appState.projectById(emp.projectId);
                    final rec = appState.getAttendance(emp.id, _selectedDate);
                    final canEdit = emp.projectId != null &&
                        appState.canEditProjectResources(emp.projectId!);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${emp.fullName} (${emp.code})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${emp.position} • ${proj?.name ?? ''} • ${AppFormatters.currency(emp.dailyRate)}/công',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (rec != null)
                                  StatusBadge(
                                    label:
                                        '${rec.status.label} (${rec.status.shortLabel})',
                                    color: rec.status.color,
                                    bgColor: rec.status.bgColor,
                                  )
                                else
                                  const StatusBadge(
                                    label: 'Chưa chấm',
                                    color: AppTheme.textMuted,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: AttendanceStatus.values.map((st) {
                                final isSelected = rec?.status == st;
                                return ChoiceChip(
                                  label: Text('${st.label} (${st.shortLabel})'),
                                  selected: isSelected,
                                  selectedColor: st.bgColor,
                                  labelStyle: TextStyle(
                                    color: isSelected ? st.color : null,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 12.5,
                                  ),
                                  onSelected: canEdit
                                      ? (selected) {
                                          if (isSelected) {
                                            appState.clearAttendance(
                                                emp.id, _selectedDate);
                                          } else {
                                            appState.setAttendance(
                                              employeeId: emp.id,
                                              projectId: emp.projectId!,
                                              date: _selectedDate,
                                              status: st,
                                            );
                                          }
                                        }
                                      : null,
                                );
                              }).toList(),
                            ),
                            if (rec != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Người chấm: ${rec.recordedBy}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMonthlyPayrollTab(BuildContext context, AppState appState) {
    final summaries = appState.monthlyPayroll(
      year: _selectedYear,
      month: _selectedMonth,
      projectId: _projectFilter,
    );

    final totalWork =
        summaries.fold<double>(0, (s, item) => s + item.totalWorkUnits);
    final totalNet =
        summaries.fold<double>(0, (s, item) => s + item.netSalary);
    final paidCount = summaries.where((s) => s.isPaid).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Tháng trước',
                        onPressed: () => _shiftMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          'Bảng tổng kết lương ${AppFormatters.monthYear(_selectedYear, _selectedMonth)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tháng sau',
                        onPressed: () => _shiftMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const Divider(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nhân sự: ${summaries.length}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Tổng công: ${AppFormatters.quantity(totalWork)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      Text(
                        'Tổng thực lãnh: ${AppFormatters.currency(totalNet)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accent,
                        ),
                      ),
                      Text(
                        'Đã chi: $paidCount/${summaries.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: summaries.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Chưa có dữ liệu công trong tháng này',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: summaries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = summaries[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.employee.fullName} (${item.employee.code})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.employee.position} • ${item.projectName}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: item.isPaid
                                      ? 'Đã trả lương'
                                      : 'Chưa thanh toán',
                                  color: item.isPaid
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFF59E0B),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _MiniPill(
                                  label:
                                      'Tổng công: ${AppFormatters.quantity(item.totalWorkUnits)}',
                                  color: AppTheme.primary,
                                ),
                                _MiniPill(
                                  label: 'Đủ: ${item.fullDays}',
                                  color: AttendanceStatus.full.color,
                                ),
                                _MiniPill(
                                  label: 'Tăng ca: ${item.overtimeDays}',
                                  color: AttendanceStatus.overtime.color,
                                ),
                                _MiniPill(
                                  label: 'Nửa: ${item.halfDays}',
                                  color: AttendanceStatus.half.color,
                                ),
                                _MiniPill(
                                  label: 'Nghỉ: ${item.absentDays}',
                                  color: AttendanceStatus.absent.color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: AppTheme.cardBorder),
                              ),
                              child: Column(
                                children: [
                                  _PayRow(
                                    'Đơn giá / ngày công',
                                    AppFormatters.currency(
                                        item.employee.dailyRate),
                                  ),
                                  _PayRow(
                                    'Lương theo công (${AppFormatters.quantity(item.totalWorkUnits)} × ${AppFormatters.compactCurrency(item.employee.dailyRate)})',
                                    AppFormatters.currency(item.baseSalary),
                                  ),
                                  if (item.allowance > 0)
                                    _PayRow(
                                      'Phụ cấp / Thưởng',
                                      '+${AppFormatters.currency(item.allowance)}',
                                      valueColor: const Color(0xFF10B981),
                                    ),
                                  if (item.advance > 0)
                                    _PayRow(
                                      'Đã tạm ứng',
                                      '-${AppFormatters.currency(item.advance)}',
                                      valueColor: Colors.red,
                                    ),
                                  const Divider(height: 14),
                                  _PayRow(
                                    'Thực lãnh cuối tháng',
                                    AppFormatters.currency(item.netSalary),
                                    isBold: true,
                                    valueColor: AppTheme.accent,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _showEmployeeMonthDetail(context, item),
                                    icon: const Icon(
                                        Icons.calendar_view_month_rounded,
                                        size: 17),
                                    label: const Text('Chi tiết công'),
                                  ),
                                  if (appState.canManagePayroll)
                                    FilledButton.icon(
                                      onPressed: () =>
                                          _showAdjustmentDialog(context, item),
                                      icon: const Icon(Icons.tune_rounded,
                                          size: 17),
                                      label: const Text('Chốt / Điều chỉnh'),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showEmployeeMonthDetail(
    BuildContext context,
    EmployeePayrollSummary summary,
  ) async {
    final appState = AppScope.of(context);
    final records = appState.employeeMonthlyRecords(
      summary.employee.id,
      _selectedYear,
      _selectedMonth,
      projectId: _projectFilter,
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Chi tiết công ${AppFormatters.monthYear(_selectedYear, _selectedMonth)}',
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${summary.employee.fullName} • Tổng ${AppFormatters.quantity(summary.totalWorkUnits)} công',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 10),
              if (records.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Không có bản ghi chấm công trong tháng này.'),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final r = records[idx];
                      final proj = appState.projectById(r.projectId);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${AppFormatters.weekdayVi(r.date)}, ${AppFormatters.date(r.date)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${proj?.name ?? ''} • Chấm bởi: ${r.recordedBy}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: StatusBadge(
                          label: '${r.status.label} (${r.status.shortLabel})',
                          color: r.status.color,
                          bgColor: r.status.bgColor,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAdjustmentDialog(
    BuildContext context,
    EmployeePayrollSummary summary,
  ) async {
    final appState = AppScope.of(context);
    final allowanceCtrl =
        TextEditingController(text: summary.allowance.round().toString());
    final advanceCtrl =
        TextEditingController(text: summary.advance.round().toString());
    var isPaid = summary.isPaid;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Điều chỉnh lương: ${summary.employee.fullName}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: allowanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Phụ cấp / Thưởng (VNĐ)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: advanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Đã tạm ứng (VNĐ)',
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Đánh dấu đã thanh toán lương'),
                  value: isPaid,
                  onChanged: (v) => setLocal(() => isPaid = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                final allowance =
                    double.tryParse(allowanceCtrl.text.trim()) ?? 0;
                final advance = double.tryParse(advanceCtrl.text.trim()) ?? 0;
                appState.updateAdjustment(
                  employeeId: summary.employee.id,
                  year: _selectedYear,
                  month: _selectedMonth,
                  allowance: allowance < 0 ? 0 : allowance,
                  advance: advance < 0 ? 0 : advance,
                  isPaid: isPaid,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Lưu bảng lương'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow(
    this.label,
    this.value, {
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 13.5 : 12.5,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppTheme.primary : AppTheme.textMuted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
