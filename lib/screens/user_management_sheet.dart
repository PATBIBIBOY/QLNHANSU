import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class UserManagementDialog extends StatefulWidget {
  const UserManagementDialog({super.key});

  @override
  State<UserManagementDialog> createState() => _UserManagementDialogState();
}

class _UserManagementDialogState extends State<UserManagementDialog> {
  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final users = appState.users;
    final currentId = appState.currentUser?.id;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 620),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  const Icon(Icons.manage_accounts_rounded,
                      color: AppTheme.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Quản lý người dùng & Phân quyền',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showUserForm(context),
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text('Thêm tài khoản'),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final u = users[index];
                  final isCurrent = u.id == currentId;
                  final projectLabels = u.role == UserRole.siteManager
                      ? u.assignedProjectIds
                          .map((id) => appState.projectById(id)?.name ?? id)
                          .join(', ')
                      : 'Tất cả công trình';

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? const Color(0xFFF0F9FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrent
                            ? AppTheme.primary.withValues(alpha: 0.4)
                            : AppTheme.cardBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: u.role.color.withValues(alpha: 0.14),
                          child: Text(
                            u.fullName.characters.first.toUpperCase(),
                            style: TextStyle(
                              color: u.role.color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      u.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '@${u.username}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 6),
                                    const StatusBadge(
                                      label: 'Đang dùng',
                                      color: Colors.blue,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusBadge(
                                    label: u.role.label,
                                    color: u.role.color,
                                  ),
                                  Text(
                                    projectLabels.isEmpty
                                        ? 'Chưa gán công trình'
                                        : projectLabels,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Chỉnh sửa',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showUserForm(context, existing: u),
                        ),
                        if (!isCurrent)
                          IconButton(
                            tooltip: 'Xóa tài khoản',
                            icon: const Icon(Icons.delete_outline,
                                size: 20, color: Colors.red),
                            onPressed: () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'Xóa tài khoản',
                                message:
                                    'Bạn có chắc muốn xóa tài khoản "${u.fullName}"?',
                              );
                              if (ok) {
                                appState.deleteUser(u.id);
                              }
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showUserForm(BuildContext context, {AppUser? existing}) async {
    final appState = AppScope.of(context);
    final usernameCtrl = TextEditingController(text: existing?.username ?? '');
    final passwordCtrl =
        TextEditingController(text: existing?.password ?? '123');
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    var role = existing?.role ?? UserRole.siteManager;
    final selectedProjectIds =
        Set<String>.from(existing?.assignedProjectIds ?? []);
    String? error;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Thêm người dùng' : 'Cập nhật người dùng'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Họ và tên'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usernameCtrl,
                    enabled: existing == null,
                    decoration: const InputDecoration(labelText: 'Tên đăng nhập'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordCtrl,
                    decoration: const InputDecoration(labelText: 'Mật khẩu'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserRole>(
                    isExpanded: true,
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Vai trò'),
                    items: UserRole.values
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setLocal(() => role = val);
                    },
                  ),
                  if (role == UserRole.siteManager) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Công trình phụ trách:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...appState.allProjects.map(
                      (p) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${p.code} - ${p.name}',
                            style: const TextStyle(fontSize: 13)),
                        value: selectedProjectIds.contains(p.id),
                        onChanged: (checked) {
                          setLocal(() {
                            if (checked == true) {
                              selectedProjectIds.add(p.id);
                            } else {
                              selectedProjectIds.remove(p.id);
                            }
                          });
                        },
                      ),
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error!,
                        style: const TextStyle(color: Colors.red, fontSize: 12.5)),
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
                if (nameCtrl.text.trim().isEmpty ||
                    usernameCtrl.text.trim().isEmpty ||
                    passwordCtrl.text.isEmpty) {
                  setLocal(() => error = 'Vui lòng nhập đầy đủ thông tin.');
                  return;
                }
                if (existing == null) {
                  final err = appState.addUser(
                    username: usernameCtrl.text,
                    password: passwordCtrl.text,
                    fullName: nameCtrl.text,
                    role: role,
                    assignedProjectIds: selectedProjectIds.toList(),
                  );
                  if (err != null) {
                    setLocal(() => error = err);
                    return;
                  }
                } else {
                  appState.updateUser(
                    existing.copyWith(
                      fullName: nameCtrl.text.trim(),
                      password: passwordCtrl.text,
                      role: role,
                      assignedProjectIds: selectedProjectIds.toList(),
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Tạo tài khoản' : 'Lưu thay đổi'),
            ),
          ],
        ),
      ),
    );
  }
}
