import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  String _search = '';
  String? _projectFilter; // null = all, 'unassigned' = unassigned

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final projects = appState.visibleProjects;

    final baseList = appState.canManageProjects
        ? appState.allEmployees
        : appState.visibleEmployees;

    final filtered = baseList.where((emp) {
      if (_projectFilter == 'unassigned' && emp.projectId != null) {
        return false;
      } else if (_projectFilter != null &&
          _projectFilter != 'unassigned' &&
          emp.projectId != _projectFilter) {
        return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return emp.fullName.toLowerCase().contains(q) ||
            emp.code.toLowerCase().contains(q) ||
            emp.position.toLowerCase().contains(q) ||
            emp.phone.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final canAddGlobal = appState.canManageProjects || projects.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Tìm nhân sự theo tên, mã NV, chức vụ, SĐT...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              if (canAddGlobal && appState.currentUser?.role != UserRole.accountant) ...[
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => showEmployeeFormDialog(context),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Thêm nhân sự'),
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
                label: Text('Tất cả (${baseList.length})'),
                selected: _projectFilter == null,
                onSelected: (_) => setState(() => _projectFilter = null),
              ),
              const SizedBox(width: 8),
              ...projects.map((p) {
                final count = baseList.where((e) => e.projectId == p.id).length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${p.code} ($count)'),
                    selected: _projectFilter == p.id,
                    onSelected: (_) => setState(() => _projectFilter = p.id),
                  ),
                );
              }),
              if (appState.canManageProjects)
                ChoiceChip(
                  label: Text(
                    'Chờ điều động (${baseList.where((e) => e.projectId == null).length})',
                  ),
                  selected: _projectFilter == 'unassigned',
                  onSelected: (_) =>
                      setState(() => _projectFilter = 'unassigned'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'Không tìm thấy nhân sự phù hợp',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final emp = filtered[index];
                    final proj = appState.projectById(emp.projectId);
                    final canEditEmp = emp.projectId == null
                        ? appState.canManageProjects
                        : appState.canEditProjectResources(emp.projectId!);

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
                                '${emp.fullName} • ${emp.code}',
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
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('${emp.position} • ${emp.phone}'),
                              StatusBadge(
                                label: proj?.name ?? 'Chờ điều động',
                                color: proj != null
                                    ? const Color(0xFF0F2942)
                                    : const Color(0xFF64748B),
                              ),
                            ],
                          ),
                        ),
                        trailing: canEditEmp
                            ? PopupMenuButton<String>(
                                onSelected: (val) async {
                                  if (val == 'edit') {
                                    showEmployeeFormDialog(context,
                                        existing: emp);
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
                                    child: Text('Sửa / Điều chuyển công trình'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      'Xóa nhân sự',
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
}

Future<void> showEmployeeFormDialog(
  BuildContext context, {
  Employee? existing,
  String? lockedProjectId,
}) async {
  final appState = AppScope.of(context);
  final codeCtrl = TextEditingController(
    text: existing?.code ?? 'NV-${(appState.allEmployees.length + 1).toString().padLeft(2, '0')}',
  );
  final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
  final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
  final positionCtrl =
      TextEditingController(text: existing?.position ?? 'Thợ chính');
  final rateCtrl = TextEditingController(
    text: existing != null ? existing.dailyRate.round().toString() : '450000',
  );

  final selectableProjects = appState.canManageProjects
      ? appState.allProjects
      : appState.visibleProjects;

  String? selectedProjectId = lockedProjectId ??
      existing?.projectId ??
      (selectableProjects.isNotEmpty && !appState.canManageProjects
          ? selectableProjects.first.id
          : null);
  String? error;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(existing == null ? 'Thêm nhân sự mới' : 'Cập nhật nhân sự'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: TextField(
                        controller: codeCtrl,
                        decoration: const InputDecoration(labelText: 'Mã NV *'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Họ và tên *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: positionCtrl,
                        decoration: const InputDecoration(labelText: 'Chức vụ / Tay nghề *'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: phoneCtrl,
                        decoration: const InputDecoration(labelText: 'Số điện thoại'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tiền công / ngày (VNĐ) *',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: selectedProjectId,
                  decoration: const InputDecoration(labelText: 'Công trình làm việc'),
                  items: [
                    if (appState.canManageProjects)
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text(
                          'Chưa phân công (Chờ điều động)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ...selectableProjects.map(
                      (p) => DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text(
                          '${p.code} - ${p.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: lockedProjectId != null
                      ? null
                      : (v) => setLocal(() => selectedProjectId = v),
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
              final rate = double.tryParse(rateCtrl.text.trim());
              if (codeCtrl.text.trim().isEmpty ||
                  nameCtrl.text.trim().isEmpty ||
                  positionCtrl.text.trim().isEmpty ||
                  rate == null ||
                  rate <= 0) {
                setLocal(() =>
                    error = 'Vui lòng nhập đầy đủ thông tin và tiền công > 0.');
                return;
              }
              if (existing == null) {
                appState.addEmployee(
                  code: codeCtrl.text,
                  fullName: nameCtrl.text,
                  phone: phoneCtrl.text,
                  position: positionCtrl.text,
                  dailyRate: rate,
                  projectId: selectedProjectId,
                );
              } else {
                appState.updateEmployee(
                  existing.copyWith(
                    code: codeCtrl.text.trim(),
                    fullName: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    position: positionCtrl.text.trim(),
                    dailyRate: rate,
                    projectId: selectedProjectId,
                    clearProject: selectedProjectId == null,
                  ),
                );
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Thêm nhân sự' : 'Lưu thay đổi'),
          ),
        ],
      ),
    ),
  );
}
