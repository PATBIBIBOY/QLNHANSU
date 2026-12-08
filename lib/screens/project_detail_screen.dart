import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/material_widgets.dart';
import 'staff_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  MaterialTransactionType? _historyFilter;
  String _historyQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final project = appState.projectById(widget.projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết công trình')),
        body: const EmptyState(
          icon: Icons.apartment_rounded,
          title: 'Công trình không tồn tại hoặc đã bị xóa',
        ),
      );
    }

    final staff = appState.employeesInProject(project.id);
    final materials = appState.materialsInProject(project.id);
    final transactions = appState.transactionsForProject(project.id);
    final canEdit = appState.canEditProjectResources(project.id);

    final filteredTx = transactions.where((tx) {
      if (_historyFilter != null && tx.type != _historyFilter) return false;
      if (_historyQuery.trim().isNotEmpty) {
        final q = _historyQuery.toLowerCase();
        return tx.materialName.toLowerCase().contains(q) ||
            tx.note.toLowerCase().contains(q) ||
            tx.performedBy.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.name,
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
            ),
            Text(
              '${project.code} • ${project.location}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: StatusBadge(
              label: project.status.label,
              color: project.status.color,
              bgColor: project.status.bgColor,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Nhân sự (${staff.length})'),
            Tab(text: 'Nguyên vật liệu (${materials.length})'),
            Tab(text: 'Lịch sử vật tư (${transactions.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Nhân sự trong công trình
          _buildStaffTab(context, appState, project, staff, canEdit),
          // Tab 2: Nguyên vật liệu của công trình
          _buildMaterialsTab(context, project, materials, canEdit),
          // Tab 3: Lịch sử vật tư riêng của công trình
          _buildProjectHistoryTab(context, filteredTx),
        ],
      ),
    );
  }

  Widget _buildStaffTab(
    BuildContext context,
    AppState appState,
    Project project,
    List<Employee> staff,
    bool canEdit,
  ) {
    final totalDailyPayroll =
        staff.fold<double>(0, (sum, e) => sum + e.dailyRate);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nhân sự đang làm tại công trình: ${staff.length} người',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chi phí công dự kiến/ngày (100% đi làm): ${AppFormatters.currency(totalDailyPayroll)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canEdit)
                    FilledButton.icon(
                      onPressed: () =>
                          _showAddStaffToProjectDialog(context, project.id),
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: const Text('Thêm nhân sự'),
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: staff.isEmpty
              ? EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'Công trình chưa có nhân sự',
                  subtitle: canEdit
                      ? 'Thêm nhân sự mới hoặc điều động nhân sự có sẵn vào công trình này.'
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: staff.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final emp = staff[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primary.withValues(alpha: 0.1),
                          child: Text(
                            emp.fullName.characters.first.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${emp.fullName} (${emp.code})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                            Text(
                              '${AppFormatters.currency(emp.dailyRate)}/công',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppTheme.accent,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${emp.position} • SĐT: ${emp.phone}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        trailing: canEdit
                            ? PopupMenuButton<String>(
                                onSelected: (val) async {
                                  if (val == 'edit') {
                                    showEmployeeFormDialog(
                                      context,
                                      existing: emp,
                                      lockedProjectId: project.id,
                                    );
                                  } else if (val == 'remove') {
                                    appState.assignEmployeeToProject(
                                        emp.id, null);
                                  } else if (val == 'delete') {
                                    final ok = await showConfirmDialog(
                                      context,
                                      title: 'Xóa nhân sự',
                                      message:
                                          'Xóa "${emp.fullName}" khỏi hệ thống?',
                                    );
                                    if (ok) appState.deleteEmployee(emp.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Chỉnh sửa thông tin'),
                                  ),
                                  PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Rút khỏi công trình'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      'Xóa vĩnh viễn',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMaterialsTab(
    BuildContext context,
    Project project,
    List<MaterialItem> materials,
    bool canEdit,
  ) {
    final totalStockValue =
        materials.fold<double>(0, (s, m) => s + m.remainingValue);
    final totalUsedValue = materials.fold<double>(0, (s, m) => s + m.usedValue);
    final lowCount = materials.where((m) => m.isLowStock).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 18,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Số loại: ${materials.length}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Đã dùng: ${AppFormatters.compactCurrency(totalUsedValue)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accent,
                          ),
                        ),
                        Text(
                          'Tồn kho: ${AppFormatters.compactCurrency(totalStockValue)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        if (lowCount > 0)
                          Text(
                            '$lowCount sắp hết',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (canEdit)
                    FilledButton.icon(
                      onPressed: () => MaterialDialogs.showAddMaterial(
                        context,
                        projectId: project.id,
                      ),
                      icon: const Icon(Icons.add_box_outlined, size: 18),
                      label: const Text('Thêm vật tư'),
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: materials.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Công trình chưa có vật tư',
                  subtitle: canEdit
                      ? 'Thêm nguyên vật liệu để theo dõi số lượng nhập, sử dụng và tồn kho còn dư.'
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: materials.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => MaterialItemCard(
                    material: materials[index],
                    canEdit: canEdit,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildProjectHistoryTab(
    BuildContext context,
    List<MaterialTransaction> transactions,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Tìm trong lịch sử công trình (vật tư, ghi chú, người thực hiện)...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _historyQuery = v),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Tất cả'),
                      selected: _historyFilter == null,
                      onSelected: (_) => setState(() => _historyFilter = null),
                    ),
                    ChoiceChip(
                      label: const Text('Nhập kho'),
                      selected:
                          _historyFilter == MaterialTransactionType.import,
                      onSelected: (_) => setState(() =>
                          _historyFilter = MaterialTransactionType.import),
                    ),
                    ChoiceChip(
                      label: const Text('Sử dụng'),
                      selected: _historyFilter == MaterialTransactionType.use,
                      onSelected: (_) => setState(
                          () => _historyFilter = MaterialTransactionType.use),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: transactions.isEmpty
              ? const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'Chưa có lịch sử nhập/xuất vật tư',
                  subtitle:
                      'Mọi thao tác nhập kho hoặc xuất sử dụng tại công trình này sẽ được lưu riêng tại đây.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: transactions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) =>
                      MaterialTransactionTile(tx: transactions[index]),
                ),
        ),
      ],
    );
  }

  Future<void> _showAddStaffToProjectDialog(
    BuildContext context,
    String projectId,
  ) async {
    final appState = AppScope.of(context);
    final availablePool = appState.allEmployees
        .where((e) => e.projectId != projectId)
        .toList();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm nhân sự vào công trình'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  showEmployeeFormDialog(
                    context,
                    lockedProjectId: projectId,
                  );
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Tạo nhân sự mới vào công trình này'),
              ),
              const SizedBox(height: 14),
              const Text(
                'Hoặc điều động nhân sự hiện có:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              if (availablePool.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Không còn nhân sự nào ở ngoài công trình này.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: availablePool.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final emp = availablePool[idx];
                      final currentProj = appState.projectById(emp.projectId);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${emp.fullName} (${emp.position})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          currentProj == null
                              ? 'Chưa phân công • ${AppFormatters.currency(emp.dailyRate)}/công'
                              : 'Đang ở: ${currentProj.name}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: TextButton(
                          onPressed: () {
                            appState.assignEmployeeToProject(emp.id, projectId);
                            Navigator.pop(ctx);
                          },
                          child: const Text('Chọn'),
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
}
