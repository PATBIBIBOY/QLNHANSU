import 'package:flutter/material.dart';

enum UserRole {
  admin('Giám đốc / Admin', 'Toàn quyền quản lý hệ thống', Color(0xFF0F2942)),
  siteManager('Chỉ huy trưởng', 'Quản lý nhân sự, vật tư & chấm công theo công trình', Color(0xFFEA580C)),
  accountant('Kế toán', 'Quản lý bảng lương, chi phí & thống kê', Color(0xFF0D9488));

  const UserRole(this.label, this.description, this.color);
  final String label;
  final String description;
  final Color color;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
    this.assignedProjectIds = const [],
  });

  final String id;
  final String username;
  final String password;
  final String fullName;
  final UserRole role;
  final List<String> assignedProjectIds;

  AppUser copyWith({
    String? id,
    String? username,
    String? password,
    String? fullName,
    UserRole? role,
    List<String>? assignedProjectIds,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      assignedProjectIds: assignedProjectIds ?? this.assignedProjectIds,
    );
  }
}

enum ProjectStatus {
  active('Đang thi công', Color(0xFF10B981), Color(0xFFECFDF5)),
  paused('Tạm dừng', Color(0xFFF59E0B), Color(0xFFFFFBEB)),
  completed('Hoàn thành', Color(0xFF3B82F6), Color(0xFFEFF6FF));

  const ProjectStatus(this.label, this.color, this.bgColor);
  final String label;
  final Color color;
  final Color bgColor;
}

class Project {
  const Project({
    required this.id,
    required this.code,
    required this.name,
    required this.location,
    required this.startDate,
    required this.status,
    this.description = '',
    this.managerName = '',
  });

  final String id;
  final String code;
  final String name;
  final String location;
  final DateTime startDate;
  final ProjectStatus status;
  final String description;
  final String managerName;

  Project copyWith({
    String? id,
    String? code,
    String? name,
    String? location,
    DateTime? startDate,
    ProjectStatus? status,
    String? description,
    String? managerName,
  }) {
    return Project(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      status: status ?? this.status,
      description: description ?? this.description,
      managerName: managerName ?? this.managerName,
    );
  }
}

class Employee {
  const Employee({
    required this.id,
    required this.code,
    required this.fullName,
    required this.phone,
    required this.position,
    required this.dailyRate,
    this.projectId,
  });

  final String id;
  final String code;
  final String fullName;
  final String phone;
  final String position;
  final double dailyRate;
  final String? projectId;

  Employee copyWith({
    String? id,
    String? code,
    String? fullName,
    String? phone,
    String? position,
    double? dailyRate,
    String? projectId,
    bool clearProject = false,
  }) {
    return Employee(
      id: id ?? this.id,
      code: code ?? this.code,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      dailyRate: dailyRate ?? this.dailyRate,
      projectId: clearProject ? null : (projectId ?? this.projectId),
    );
  }
}

class MaterialItem {
  const MaterialItem({
    required this.id,
    required this.projectId,
    required this.name,
    required this.unit,
    required this.unitPrice,
    required this.totalImported,
    required this.totalUsed,
    this.minThreshold = 10,
  });

  final String id;
  final String projectId;
  final String name;
  final String unit;
  final double unitPrice;
  final double totalImported;
  final double totalUsed;
  final double minThreshold;

  double get remaining => (totalImported - totalUsed).clamp(0, double.infinity);
  bool get isLowStock => remaining <= minThreshold;
  double get remainingValue => remaining * unitPrice;
  double get importedValue => totalImported * unitPrice;
  double get usedValue => totalUsed * unitPrice;

  MaterialItem copyWith({
    String? id,
    String? projectId,
    String? name,
    String? unit,
    double? unitPrice,
    double? totalImported,
    double? totalUsed,
    double? minThreshold,
  }) {
    return MaterialItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      totalImported: totalImported ?? this.totalImported,
      totalUsed: totalUsed ?? this.totalUsed,
      minThreshold: minThreshold ?? this.minThreshold,
    );
  }
}

enum MaterialTransactionType {
  import('Nhập kho', Color(0xFF10B981), Color(0xFFECFDF5), Icons.add_box_rounded),
  use('Sử dụng', Color(0xFFEA580C), Color(0xFFFFF7ED), Icons.outbox_rounded);

  const MaterialTransactionType(this.label, this.color, this.bgColor, this.icon);
  final String label;
  final Color color;
  final Color bgColor;
  final IconData icon;
}

class MaterialTransaction {
  const MaterialTransaction({
    required this.id,
    required this.projectId,
    required this.materialId,
    required this.materialName,
    required this.unit,
    required this.type,
    required this.quantity,
    required this.note,
    required this.timestamp,
    required this.performedBy,
  });

  final String id;
  final String projectId;
  final String materialId;
  final String materialName;
  final String unit;
  final MaterialTransactionType type;
  final double quantity;
  final String note;
  final DateTime timestamp;
  final String performedBy;
}

enum AttendanceStatus {
  full('Đủ công', '1.0', 1.0, Color(0xFF10B981), Color(0xFFECFDF5)),
  half('Nửa công', '0.5', 0.5, Color(0xFFF59E0B), Color(0xFFFFFBEB)),
  overtime('Tăng ca', '1.5', 1.5, Color(0xFF3B82F6), Color(0xFFEFF6FF)),
  absent('Nghỉ', '0', 0.0, Color(0xFFEF4444), Color(0xFFFEF2F2));

  const AttendanceStatus(
    this.label,
    this.shortLabel,
    this.workValue,
    this.color,
    this.bgColor,
  );
  final String label;
  final String shortLabel;
  final double workValue;
  final Color color;
  final Color bgColor;
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.projectId,
    required this.date,
    required this.status,
    required this.recordedBy,
    this.note = '',
  });

  final String id;
  final String employeeId;
  final String projectId;
  final DateTime date;
  final AttendanceStatus status;
  final String recordedBy;
  final String note;

  AttendanceRecord copyWith({
    String? id,
    String? employeeId,
    String? projectId,
    DateTime? date,
    AttendanceStatus? status,
    String? recordedBy,
    String? note,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      projectId: projectId ?? this.projectId,
      date: date ?? this.date,
      status: status ?? this.status,
      recordedBy: recordedBy ?? this.recordedBy,
      note: note ?? this.note,
    );
  }
}

class PayrollAdjustment {
  const PayrollAdjustment({
    required this.employeeId,
    required this.year,
    required this.month,
    this.allowance = 0,
    this.advance = 0,
    this.isPaid = false,
  });

  final String employeeId;
  final int year;
  final int month;
  final double allowance;
  final double advance;
  final bool isPaid;

  String get key => '${employeeId}_${year}_$month';

  PayrollAdjustment copyWith({
    double? allowance,
    double? advance,
    bool? isPaid,
  }) {
    return PayrollAdjustment(
      employeeId: employeeId,
      year: year,
      month: month,
      allowance: allowance ?? this.allowance,
      advance: advance ?? this.advance,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

class EmployeePayrollSummary {
  const EmployeePayrollSummary({
    required this.employee,
    required this.projectName,
    required this.fullDays,
    required this.halfDays,
    required this.overtimeDays,
    required this.absentDays,
    required this.totalWorkUnits,
    required this.baseSalary,
    required this.allowance,
    required this.advance,
    required this.netSalary,
    required this.isPaid,
  });

  final Employee employee;
  final String projectName;
  final int fullDays;
  final int halfDays;
  final int overtimeDays;
  final int absentDays;
  final double totalWorkUnits;
  final double baseSalary;
  final double allowance;
  final double advance;
  final double netSalary;
  final bool isPaid;
}
