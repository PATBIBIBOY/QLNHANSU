import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/material_widgets.dart';

class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key});

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _projectFilter;
  String _search = '';
  bool _lowStockOnly = false;
  MaterialTransactionType? _txFilter;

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

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final projects = appState.visibleProjects;
    final materials = appState.visibleMaterials.where((m) {
      if (_projectFilter != null && m.projectId != _projectFilter) return false;
      if (_lowStockOnly && !m.isLowStock) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return m.name.toLowerCase().contains(q) ||
            m.unit.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final transactions = appState.visibleTransactions.where((tx) {
      if (_projectFilter != null && tx.projectId != _projectFilter) return false;
      if (_txFilter != null && tx.type != _txFilter) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return tx.materialName.toLowerCase().contains(q) ||
            tx.note.toLowerCase().contains(q) ||
            tx.performedBy.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final editableProjects = projects
        .where((p) => appState.canEditProjectResources(p.id))
        .toList();

    final totalStockVal =
        materials.fold<double>(0, (s, m) => s + m.remainingValue);
    final lowCount = materials.where((m) => m.isLowStock).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Tìm nguyên vật liệu, ghi chú, người thao tác...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              if (editableProjects.isNotEmpty) ...[
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () =>
                      _pickProjectAndAddMaterial(context, editableProjects),
                  icon: const Icon(Icons.add_box_outlined),
                  label: const Text('Thêm vật tư'),
                ),
              ],
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
        Material(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'Tồn kho vật tư (${materials.length})'),
              Tab(text: 'Lịch sử nhập / xuất (${transactions.length})'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Inventory tab
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Tổng giá trị tồn: ${AppFormatters.currency(totalStockVal)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                              if (lowCount > 0)
                                StatusBadge(
                                  label: '$lowCount vật tư sắp hết',
                                  color: Colors.red,
                                ),
                            ],
                          ),
                        ),
                        FilterChip(
                          label: const Text('Chỉ xem sắp hết'),
                          selected: _lowStockOnly,
                          onSelected: (v) => setState(() => _lowStockOnly = v),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: materials.isEmpty
                        ? const EmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: 'Chưa có nguyên vật liệu phù hợp',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: materials.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final mat = materials[index];
                              final proj = appState.projectById(mat.projectId);
                              return MaterialItemCard(
                                material: mat,
                                projectName:
                                    proj != null ? '${proj.code} • ${proj.name}' : null,
                                canEdit: appState
                                    .canEditProjectResources(mat.projectId),
                              );
                            },
                          ),
                  ),
                ],
              ),
              // History tab
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('Tất cả'),
                            selected: _txFilter == null,
                            onSelected: (_) => setState(() => _txFilter = null),
                          ),
                          ChoiceChip(
                            label: const Text('Nhập kho'),
                            selected:
                                _txFilter == MaterialTransactionType.import,
                            onSelected: (_) => setState(() =>
                                _txFilter = MaterialTransactionType.import),
                          ),
                          ChoiceChip(
                            label: const Text('Sử dụng'),
                            selected: _txFilter == MaterialTransactionType.use,
                            onSelected: (_) => setState(
                                () => _txFilter = MaterialTransactionType.use),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: transactions.isEmpty
                        ? const EmptyState(
                            icon: Icons.history_rounded,
                            title: 'Chưa có lịch sử giao dịch vật tư',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: transactions.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final tx = transactions[index];
                              final proj = appState.projectById(tx.projectId);
                              return MaterialTransactionTile(
                                tx: tx,
                                projectName: proj?.name,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickProjectAndAddMaterial(
    BuildContext context,
    List<Project> editableProjects,
  ) async {
    if (_projectFilter != null &&
        editableProjects.any((p) => p.id == _projectFilter)) {
      await MaterialDialogs.showAddMaterial(context,
          projectId: _projectFilter!);
      return;
    }

    if (editableProjects.length == 1) {
      await MaterialDialogs.showAddMaterial(context,
          projectId: editableProjects.first.id);
      return;
    }

    var selectedId = editableProjects.first.id;
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Chọn công trình thêm vật tư'),
          content: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: selectedId,
            decoration: const InputDecoration(labelText: 'Công trình'),
            items: editableProjects
                .map((p) => DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.code} - ${p.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setLocal(() => selectedId = v);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selectedId),
              child: const Text('Tiếp tục'),
            ),
          ],
        ),
      ),
    );

    if (picked != null && context.mounted) {
      await MaterialDialogs.showAddMaterial(context, projectId: picked);
    }
  }
}
