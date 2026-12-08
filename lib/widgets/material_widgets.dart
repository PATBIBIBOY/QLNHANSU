import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class MaterialDialogs {
  static Future<void> showAddMaterial(
    BuildContext context, {
    required String projectId,
  }) async {
    final appState = AppScope.of(context);
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'Bao');
    final priceCtrl = TextEditingController(text: '100000');
    final qtyCtrl = TextEditingController(text: '0');
    final thresholdCtrl = TextEditingController(text: '10');
    final noteCtrl = TextEditingController();
    String? error;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Thêm nguyên vật liệu mới'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tên nguyên vật liệu *',
                      hintText: 'VD: Xi măng Hà Tiên PCB40',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Đơn vị tính *',
                            hintText: 'Bao, m³, Tấn...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Đơn giá (đ)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Số lượng nhập ban đầu',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: thresholdCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Mức cảnh báo tồn thấp',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú nhập kho',
                      hintText: 'Nhà cung cấp / số phiếu...',
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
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
                final name = nameCtrl.text.trim();
                final unit = unitCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                final initialQty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                final threshold =
                    double.tryParse(thresholdCtrl.text.trim()) ?? 10;

                if (name.isEmpty || unit.isEmpty) {
                  setLocal(() => error = 'Vui lòng nhập tên vật tư và đơn vị tính.');
                  return;
                }
                if (initialQty < 0 || price < 0) {
                  setLocal(() => error = 'Giá trị không được âm.');
                  return;
                }
                appState.addMaterial(
                  projectId: projectId,
                  name: name,
                  unit: unit,
                  unitPrice: price,
                  initialImport: initialQty,
                  minThreshold: threshold,
                  note: noteCtrl.text,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Thêm vật tư'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showTransactionDialog(
    BuildContext context, {
    required MaterialItem material,
    required MaterialTransactionType type,
  }) async {
    final appState = AppScope.of(context);
    final qtyCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? error;
    final isImport = type == MaterialTransactionType.import;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Row(
            children: [
              Icon(type.icon, color: type.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isImport ? 'Nhập thêm vật tư' : 'Xuất sử dụng vật tư',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  material.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tồn kho hiện tại còn dư: ${AppFormatters.quantity(material.remaining)} ${material.unit}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: qtyCtrl,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Số lượng ${isImport ? 'nhập' : 'sử dụng'} (${material.unit}) *',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: 'Ghi chú',
                    hintText: isImport
                        ? 'VD: Nhập đợt mới từ NCC'
                        : 'VD: Đổ bê tông sàn tầng 5',
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: const TextStyle(color: Colors.red, fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: type.color),
              onPressed: () {
                final qty = double.tryParse(
                  qtyCtrl.text.trim().replaceAll(',', '.'),
                );
                if (qty == null || qty <= 0) {
                  setLocal(() => error = 'Vui lòng nhập số lượng hợp lệ (> 0).');
                  return;
                }
                final err = isImport
                    ? appState.importMaterial(
                        materialId: material.id,
                        quantity: qty,
                        note: noteCtrl.text,
                      )
                    : appState.useMaterial(
                        materialId: material.id,
                        quantity: qty,
                        note: noteCtrl.text,
                      );
                if (err != null) {
                  setLocal(() => error = err);
                  return;
                }
                Navigator.pop(ctx);
              },
              child: Text(isImport ? 'Xác nhận nhập' : 'Xác nhận xuất'),
            ),
          ],
        ),
      ),
    );
  }
}

class MaterialItemCard extends StatelessWidget {
  const MaterialItemCard({
    super.key,
    required this.material,
    this.projectName,
    required this.canEdit,
  });

  final MaterialItem material;
  final String? projectName;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final usedRatio = material.totalImported > 0
        ? (material.totalUsed / material.totalImported).clamp(0.0, 1.0)
        : 0.0;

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (projectName != null) ...[
                        Text(
                          projectName!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        material.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Đơn vị: ${material.unit} • Đơn giá: ${AppFormatters.currency(material.unitPrice)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (material.isLowStock)
                  const StatusBadge(
                    label: 'Sắp hết',
                    color: Color(0xFFDC2626),
                    bgColor: Color(0xFFFEF2F2),
                    icon: Icons.warning_amber_rounded,
                  )
                else
                  const StatusBadge(
                    label: 'Đủ dùng',
                    color: Color(0xFF10B981),
                    bgColor: Color(0xFFECFDF5),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricBox(
                    label: 'Đã nhập',
                    value:
                        '${AppFormatters.quantity(material.totalImported)} ${material.unit}',
                    color: const Color(0xFF0F2942),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricBox(
                    label: 'Đã sử dụng',
                    value:
                        '${AppFormatters.quantity(material.totalUsed)} ${material.unit}',
                    color: const Color(0xFFEA580C),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricBox(
                    label: 'Còn dư',
                    value:
                        '${AppFormatters.quantity(material.remaining)} ${material.unit}',
                    color: material.isLowStock
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: usedRatio,
                minHeight: 7,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(
                  material.isLowStock
                      ? const Color(0xFFEF4444)
                      : AppTheme.accent,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    'Đã dùng ${(usedRatio * 100).toStringAsFixed(0)}% lượng nhập',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppTheme.textMuted),
                  ),
                  Text(
                    'Giá trị tồn: ${AppFormatters.currency(material.remainingValue)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            if (canEdit) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                      ),
                      onPressed: () => MaterialDialogs.showTransactionDialog(
                        context,
                        material: material,
                        type: MaterialTransactionType.import,
                      ),
                      icon: const Icon(Icons.add_circle_outline,
                          size: 17, color: Color(0xFF10B981)),
                      label: const Text(
                        'Nhập thêm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                      ),
                      onPressed: material.remaining <= 0
                          ? null
                          : () => MaterialDialogs.showTransactionDialog(
                                context,
                                material: material,
                                type: MaterialTransactionType.use,
                              ),
                      icon: const Icon(Icons.remove_circle_outline, size: 17),
                      label: const Text(
                        'Sử dụng',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Xóa vật tư',
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Xóa nguyên vật liệu',
                        message:
                            'Xóa "${material.name}" và toàn bộ lịch sử nhập/xuất liên quan?',
                      );
                      if (ok) appState.deleteMaterial(material.id);
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class MaterialTransactionTile extends StatelessWidget {
  const MaterialTransactionTile({
    super.key,
    required this.tx,
    this.projectName,
  });

  final MaterialTransaction tx;
  final String? projectName;

  @override
  Widget build(BuildContext context) {
    final isImport = tx.type == MaterialTransactionType.import;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: tx.type.bgColor,
          child: Icon(tx.type.icon, color: tx.type.color, size: 20),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                tx.materialName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.primary,
                ),
              ),
            ),
            Text(
              '${isImport ? '+' : '-'}${AppFormatters.quantity(tx.quantity)} ${tx.unit}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: tx.type.color,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (projectName != null)
                Text(
                  'Công trình: $projectName',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accent,
                  ),
                ),
              Text(
                tx.note,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 2),
              Text(
                '${AppFormatters.dateTime(tx.timestamp)} • Thực hiện: ${tx.performedBy}',
                style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
