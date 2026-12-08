import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import 'project_detail_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _search = '';
  ProjectStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final projects = appState.visibleProjects.where((p) {
      if (_statusFilter != null && p.status != _statusFilter) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return p.name.toLowerCase().contains(q) ||
            p.code.toLowerCase().contains(q) ||
            p.location.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 480;
              return Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Tìm công trình theo tên, mã, địa điểm...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  if (appState.canManageProjects) ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: () => showProjectFormDialog(context),
                      icon: const Icon(Icons.add_business_rounded, size: 19),
                      label: Text(compact ? 'Thêm CT' : 'Thêm công trình'),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              ChoiceChip(
                label: Text('Tất cả (${appState.visibleProjects.length})'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              const SizedBox(width: 8),
              ...ProjectStatus.values.map((st) {
                final count = appState.visibleProjects
                    .where((p) => p.status == st)
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${st.label} ($count)'),
                    selected: _statusFilter == st,
                    onSelected: (_) => setState(() => _statusFilter = st),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: projects.isEmpty
              ? EmptyState(
                  icon: Icons.apartment_rounded,
                  title: 'Không có công trình nào',
                  subtitle: appState.canManageProjects
                      ? 'Nhấn "Thêm công trình" để khởi tạo công trình mới và phân bổ nhân sự.'
                      : 'Tài khoản của bạn chưa được phân công công trình nào.',
                  action: appState.canManageProjects
                      ? FilledButton.icon(
                          onPressed: () => showProjectFormDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Thêm công trình'),
                        )
                      : null,
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 1100
                        ? 3
                        : constraints.maxWidth >= 760
                            ? 2
                            : 1;
                    if (crossAxisCount == 1) {
                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: projects.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) =>
                            _ProjectCard(project: projects[i]),
                      );
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 255,
                      ),
                      itemCount: projects.length,
                      itemBuilder: (context, i) =>
                          _ProjectCard(project: projects[i]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final staff = appState.employeesInProject(project.id);
    final materials = appState.materialsInProject(project.id);
    final lowStockCount = materials.where((m) => m.isLowStock).length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProjectDetailScreen(projectId: project.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      project.code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: StatusBadge(
                        label: project.status.label,
                        color: project.status.color,
                        bgColor: project.status.bgColor,
                      ),
                    ),
                  ),
                  if (appState.canManageProjects)
                    PopupMenuButton<String>(
                      onSelected: (val) async {
                        if (val == 'edit') {
                          showProjectFormDialog(context, existing: project);
                        } else if (val == 'delete') {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Xóa công trình',
                            message:
                                'Xóa "${project.name}"? Nhân sự thuộc công trình sẽ chuyển sang trạng thái chờ điều động, vật tư và lịch sử của công trình sẽ bị xóa.',
                          );
                          if (ok) appState.deleteProject(project.id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Sửa thông tin'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline,
                                  size: 18, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Xóa công trình',
                                  style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                project.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 15, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      project.location,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppTheme.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 15, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Chỉ huy: ${project.managerName.isEmpty ? 'Chưa gán' : project.managerName} • Bắt đầu: ${AppFormatters.date(project.startDate)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        _MiniChip(
                          icon: Icons.groups_rounded,
                          label: '${staff.length} nhân sự',
                          color: AppTheme.primary,
                        ),
                        _MiniChip(
                          icon: Icons.inventory_2_outlined,
                          label: '${materials.length} vật tư',
                          color: AppTheme.accent,
                        ),
                        if (lowStockCount > 0)
                          _MiniChip(
                            icon: Icons.warning_amber_rounded,
                            label: '$lowStockCount sắp hết',
                            color: Colors.red,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: AppTheme.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

Future<void> showProjectFormDialog(
  BuildContext context, {
  Project? existing,
}) async {
  final appState = AppScope.of(context);
  final codeCtrl = TextEditingController(
    text: existing?.code ?? 'CT-00${appState.allProjects.length + 1}',
  );
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final locationCtrl = TextEditingController(text: existing?.location ?? '');
  final managerCtrl = TextEditingController(text: existing?.managerName ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  var status = existing?.status ?? ProjectStatus.active;
  var startDate = existing?.startDate ?? DateTime.now();
  String? error;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(existing == null ? 'Thêm công trình mới' : 'Cập nhật công trình'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final statusField = DropdownButtonFormField<ProjectStatus>(
                      isExpanded: true,
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Trạng thái'),
                      items: ProjectStatus.values
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setLocal(() => status = v);
                      },
                    );
                    final codeField = TextField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(labelText: 'Mã CT *'),
                    );
                    if (constraints.maxWidth < 320) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          codeField,
                          const SizedBox(height: 12),
                          statusField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(flex: 2, child: codeField),
                        const SizedBox(width: 12),
                        Expanded(flex: 3, child: statusField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên công trình *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Địa điểm *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: managerCtrl,
                  decoration: const InputDecoration(labelText: 'Chỉ huy trưởng'),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: startDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setLocal(() => startDate = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày khởi công',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(AppFormatters.date(startDate)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Mô tả hạng mục'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.red, fontSize: 12.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (codeCtrl.text.trim().isEmpty ||
                  nameCtrl.text.trim().isEmpty ||
                  locationCtrl.text.trim().isEmpty) {
                setLocal(() => error = 'Vui lòng nhập mã, tên và địa điểm công trình.');
                return;
              }
              if (existing == null) {
                appState.addProject(
                  code: codeCtrl.text,
                  name: nameCtrl.text,
                  location: locationCtrl.text,
                  startDate: startDate,
                  status: status,
                  description: descCtrl.text,
                  managerName: managerCtrl.text,
                );
              } else {
                appState.updateProject(
                  existing.copyWith(
                    code: codeCtrl.text.trim(),
                    name: nameCtrl.text.trim(),
                    location: locationCtrl.text.trim(),
                    startDate: startDate,
                    status: status,
                    description: descCtrl.text.trim(),
                    managerName: managerCtrl.text.trim(),
                  ),
                );
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Tạo công trình' : 'Lưu thay đổi'),
          ),
        ],
      ),
    ),
  );
}
