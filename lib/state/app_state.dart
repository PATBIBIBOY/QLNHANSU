import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _users = List.of(MockData.initialUsers());
    _projects = List.of(MockData.initialProjects());
    _employees = List.of(MockData.initialEmployees());
    _materials = List.of(MockData.initialMaterials());
    _transactions = List.of(MockData.initialMaterialTransactions());
    _attendanceRecords = List.of(MockData.initialAttendance(_employees));
    _adjustments = Map.of(MockData.initialPayrollAdjustments());
  }

  late List<AppUser> _users;
  late List<Project> _projects;
  late List<Employee> _employees;
  late List<MaterialItem> _materials;
  late List<MaterialTransaction> _transactions;
  late List<AttendanceRecord> _attendanceRecords;
  late Map<String, PayrollAdjustment> _adjustments;

  AppUser? _currentUser;
  int _idCounter = 1000;

  String _nextId(String prefix) => '${prefix}_${_idCounter++}';

  // Getters
  AppUser? get currentUser => _currentUser;
  List<AppUser> get users => List.unmodifiable(_users);
  List<Project> get allProjects => List.unmodifiable(_projects);
  List<Employee> get allEmployees => List.unmodifiable(_employees);
  List<MaterialItem> get allMaterials => List.unmodifiable(_materials);

  List<Project> get visibleProjects {
    final user = _currentUser;
    if (user == null) return [];
    if (user.role == UserRole.admin || user.role == UserRole.accountant) {
      return List.unmodifiable(_projects);
    }
    return _projects
        .where((p) => user.assignedProjectIds.contains(p.id))
        .toList();
  }

  List<Employee> get visibleEmployees {
    final visibleIds = visibleProjects.map((p) => p.id).toSet();
    final user = _currentUser;
    if (user == null) return [];
    if (user.role == UserRole.admin || user.role == UserRole.accountant) {
      return List.unmodifiable(_employees);
    }
    return _employees
        .where((e) => e.projectId != null && visibleIds.contains(e.projectId))
        .toList();
  }

  // Permissions
  bool get canManageProjects => _currentUser?.role == UserRole.admin;
  bool get canManageUsers => _currentUser?.role == UserRole.admin;
  bool get canManagePayroll =>
      _currentUser?.role == UserRole.admin ||
      _currentUser?.role == UserRole.accountant;

  bool canEditProjectResources(String projectId) {
    final user = _currentUser;
    if (user == null) return false;
    if (user.role == UserRole.admin) return true;
    if (user.role == UserRole.siteManager) {
      return user.assignedProjectIds.contains(projectId);
    }
    return false;
  }

  // Auth & Users
  String? login(String username, String password) {
    final u = username.trim().toLowerCase();
    final idx = _users.indexWhere(
      (user) => user.username.toLowerCase() == u && user.password == password,
    );
    if (idx == -1) {
      return 'Tên đăng nhập hoặc mật khẩu không đúng.';
    }
    _currentUser = _users[idx];
    notifyListeners();
    return null;
  }

  void quickLogin(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _currentUser = _users[idx];
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  String? addUser({
    required String username,
    required String password,
    required String fullName,
    required UserRole role,
    required List<String> assignedProjectIds,
  }) {
    final clean = username.trim().toLowerCase();
    if (_users.any((u) => u.username.toLowerCase() == clean)) {
      return 'Tên đăng nhập "$clean" đã tồn tại.';
    }
    _users.add(
      AppUser(
        id: _nextId('u'),
        username: clean,
        password: password,
        fullName: fullName.trim(),
        role: role,
        assignedProjectIds: assignedProjectIds,
      ),
    );
    notifyListeners();
    return null;
  }

  void updateUser(AppUser updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _users[idx] = updated;
      if (_currentUser?.id == updated.id) {
        _currentUser = updated;
      }
      notifyListeners();
    }
  }

  void deleteUser(String userId) {
    if (_currentUser?.id == userId) return;
    _users.removeWhere((u) => u.id == userId);
    notifyListeners();
  }

  // Projects
  Project? projectById(String? id) {
    if (id == null) return null;
    final idx = _projects.indexWhere((p) => p.id == id);
    return idx == -1 ? null : _projects[idx];
  }

  void addProject({
    required String code,
    required String name,
    required String location,
    required DateTime startDate,
    required ProjectStatus status,
    String description = '',
    String managerName = '',
  }) {
    final project = Project(
      id: _nextId('p'),
      code: code.trim(),
      name: name.trim(),
      location: location.trim(),
      startDate: startDate,
      status: status,
      description: description.trim(),
      managerName: managerName.trim(),
    );
    _projects.insert(0, project);
    notifyListeners();
  }

  void updateProject(Project updated) {
    final idx = _projects.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _projects[idx] = updated;
      notifyListeners();
    }
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _employees = _employees
        .map((e) => e.projectId == projectId ? e.copyWith(clearProject: true) : e)
        .toList();
    _materials.removeWhere((m) => m.projectId == projectId);
    _transactions.removeWhere((t) => t.projectId == projectId);
    _attendanceRecords.removeWhere((a) => a.projectId == projectId);
    _users = _users
        .map(
          (u) => u.copyWith(
            assignedProjectIds:
                u.assignedProjectIds.where((id) => id != projectId).toList(),
          ),
        )
        .toList();
    if (_currentUser != null) {
      _currentUser = _users.firstWhere((u) => u.id == _currentUser!.id);
    }
    notifyListeners();
  }

  // Employees
  List<Employee> employeesInProject(String projectId) {
    return _employees.where((e) => e.projectId == projectId).toList();
  }

  List<Employee> get unassignedEmployees {
    return _employees.where((e) => e.projectId == null).toList();
  }

  Employee? employeeById(String id) {
    final idx = _employees.indexWhere((e) => e.id == id);
    return idx == -1 ? null : _employees[idx];
  }

  void addEmployee({
    required String code,
    required String fullName,
    required String phone,
    required String position,
    required double dailyRate,
    String? projectId,
  }) {
    _employees.insert(
      0,
      Employee(
        id: _nextId('e'),
        code: code.trim(),
        fullName: fullName.trim(),
        phone: phone.trim(),
        position: position.trim(),
        dailyRate: dailyRate,
        projectId: projectId,
      ),
    );
    notifyListeners();
  }

  void updateEmployee(Employee updated) {
    final idx = _employees.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _employees[idx] = updated;
      notifyListeners();
    }
  }

  void assignEmployeeToProject(String employeeId, String? projectId) {
    final idx = _employees.indexWhere((e) => e.id == employeeId);
    if (idx != -1) {
      _employees[idx] = projectId == null
          ? _employees[idx].copyWith(clearProject: true)
          : _employees[idx].copyWith(projectId: projectId);
      notifyListeners();
    }
  }

  void deleteEmployee(String employeeId) {
    _employees.removeWhere((e) => e.id == employeeId);
    _attendanceRecords.removeWhere((a) => a.employeeId == employeeId);
    notifyListeners();
  }

  // Materials
  List<MaterialItem> materialsInProject(String projectId) {
    return _materials.where((m) => m.projectId == projectId).toList();
  }

  List<MaterialItem> get visibleMaterials {
    final visibleIds = visibleProjects.map((p) => p.id).toSet();
    return _materials.where((m) => visibleIds.contains(m.projectId)).toList();
  }

  List<MaterialTransaction> transactionsForProject(String projectId) {
    final list = _transactions.where((t) => t.projectId == projectId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  List<MaterialTransaction> get visibleTransactions {
    final visibleIds = visibleProjects.map((p) => p.id).toSet();
    final list = _transactions
        .where((t) => visibleIds.contains(t.projectId))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  void addMaterial({
    required String projectId,
    required String name,
    required String unit,
    required double unitPrice,
    double initialImport = 0,
    double minThreshold = 10,
    String note = '',
  }) {
    final mat = MaterialItem(
      id: _nextId('m'),
      projectId: projectId,
      name: name.trim(),
      unit: unit.trim(),
      unitPrice: unitPrice,
      totalImported: initialImport,
      totalUsed: 0,
      minThreshold: minThreshold,
    );
    _materials.insert(0, mat);

    if (initialImport > 0) {
      _transactions.insert(
        0,
        MaterialTransaction(
          id: _nextId('tx'),
          projectId: projectId,
          materialId: mat.id,
          materialName: mat.name,
          unit: mat.unit,
          type: MaterialTransactionType.import,
          quantity: initialImport,
          note: note.trim().isEmpty ? 'Khởi tạo tồn kho ban đầu' : note.trim(),
          timestamp: DateTime.now(),
          performedBy: _currentUser?.fullName ?? 'Hệ thống',
        ),
      );
    }
    notifyListeners();
  }

  String? importMaterial({
    required String materialId,
    required double quantity,
    String note = '',
  }) {
    if (quantity <= 0) return 'Số lượng nhập phải lớn hơn 0.';
    final idx = _materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return 'Không tìm thấy vật tư.';

    final mat = _materials[idx];
    _materials[idx] = mat.copyWith(totalImported: mat.totalImported + quantity);
    _transactions.insert(
      0,
      MaterialTransaction(
        id: _nextId('tx'),
        projectId: mat.projectId,
        materialId: mat.id,
        materialName: mat.name,
        unit: mat.unit,
        type: MaterialTransactionType.import,
        quantity: quantity,
        note: note.trim().isEmpty ? 'Nhập thêm vật tư vào kho' : note.trim(),
        timestamp: DateTime.now(),
        performedBy: _currentUser?.fullName ?? 'Hệ thống',
      ),
    );
    notifyListeners();
    return null;
  }

  String? useMaterial({
    required String materialId,
    required double quantity,
    String note = '',
  }) {
    if (quantity <= 0) return 'Số lượng sử dụng phải lớn hơn 0.';
    final idx = _materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return 'Không tìm thấy vật tư.';

    final mat = _materials[idx];
    if (quantity > mat.remaining) {
      return 'Số lượng sử dụng (${AppFormatters.quantity(quantity)} ${mat.unit}) vượt quá tồn kho còn dư (${AppFormatters.quantity(mat.remaining)} ${mat.unit}).';
    }

    _materials[idx] = mat.copyWith(totalUsed: mat.totalUsed + quantity);
    _transactions.insert(
      0,
      MaterialTransaction(
        id: _nextId('tx'),
        projectId: mat.projectId,
        materialId: mat.id,
        materialName: mat.name,
        unit: mat.unit,
        type: MaterialTransactionType.use,
        quantity: quantity,
        note: note.trim().isEmpty ? 'Xuất sử dụng tại công trình' : note.trim(),
        timestamp: DateTime.now(),
        performedBy: _currentUser?.fullName ?? 'Hệ thống',
      ),
    );
    notifyListeners();
    return null;
  }

  void deleteMaterial(String materialId) {
    _materials.removeWhere((m) => m.id == materialId);
    _transactions.removeWhere((t) => t.materialId == materialId);
    notifyListeners();
  }

  // Attendance & Payroll
  AttendanceRecord? getAttendance(String employeeId, DateTime date) {
    final target = AppFormatters.dateOnly(date);
    final idx = _attendanceRecords.indexWhere(
      (r) =>
          r.employeeId == employeeId &&
          r.date.year == target.year &&
          r.date.month == target.month &&
          r.date.day == target.day,
    );
    return idx == -1 ? null : _attendanceRecords[idx];
  }

  void setAttendance({
    required String employeeId,
    required String projectId,
    required DateTime date,
    required AttendanceStatus status,
    String note = '',
  }) {
    final target = AppFormatters.dateOnly(date);
    final idx = _attendanceRecords.indexWhere(
      (r) =>
          r.employeeId == employeeId &&
          r.date.year == target.year &&
          r.date.month == target.month &&
          r.date.day == target.day,
    );
    final recorder = _currentUser?.fullName ?? 'Hệ thống';

    if (idx != -1) {
      _attendanceRecords[idx] = _attendanceRecords[idx].copyWith(
        projectId: projectId,
        status: status,
        recordedBy: recorder,
        note: note,
      );
    } else {
      _attendanceRecords.add(
        AttendanceRecord(
          id: _nextId('att'),
          employeeId: employeeId,
          projectId: projectId,
          date: target,
          status: status,
          recordedBy: recorder,
          note: note,
        ),
      );
    }
    notifyListeners();
  }

  void clearAttendance(String employeeId, DateTime date) {
    final target = AppFormatters.dateOnly(date);
    _attendanceRecords.removeWhere(
      (r) =>
          r.employeeId == employeeId &&
          r.date.year == target.year &&
          r.date.month == target.month &&
          r.date.day == target.day,
    );
    notifyListeners();
  }

  void markAllAttendance({
    required List<Employee> employees,
    required DateTime date,
    required AttendanceStatus status,
  }) {
    for (final emp in employees) {
      if (emp.projectId == null) continue;
      if (!canEditProjectResources(emp.projectId!)) continue;
      final target = AppFormatters.dateOnly(date);
      final idx = _attendanceRecords.indexWhere(
        (r) =>
            r.employeeId == emp.id &&
            r.date.year == target.year &&
            r.date.month == target.month &&
            r.date.day == target.day,
      );
      final recorder = _currentUser?.fullName ?? 'Hệ thống';
      if (idx != -1) {
        _attendanceRecords[idx] = _attendanceRecords[idx].copyWith(
          status: status,
          recordedBy: recorder,
        );
      } else {
        _attendanceRecords.add(
          AttendanceRecord(
            id: _nextId('att'),
            employeeId: emp.id,
            projectId: emp.projectId!,
            date: target,
            status: status,
            recordedBy: recorder,
          ),
        );
      }
    }
    notifyListeners();
  }

  List<AttendanceRecord> employeeMonthlyRecords(
    String employeeId,
    int year,
    int month, {
    String? projectId,
  }) {
    final list = _attendanceRecords.where((r) {
      if (r.employeeId != employeeId) return false;
      if (r.date.year != year || r.date.month != month) return false;
      if (projectId != null && r.projectId != projectId) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  PayrollAdjustment getAdjustment(String employeeId, int year, int month) {
    final key = '${employeeId}_${year}_$month';
    return _adjustments[key] ??
        PayrollAdjustment(employeeId: employeeId, year: year, month: month);
  }

  void updateAdjustment({
    required String employeeId,
    required int year,
    required int month,
    double? allowance,
    double? advance,
    bool? isPaid,
  }) {
    final current = getAdjustment(employeeId, year, month);
    final updated = current.copyWith(
      allowance: allowance,
      advance: advance,
      isPaid: isPaid,
    );
    _adjustments[updated.key] = updated;
    notifyListeners();
  }

  List<EmployeePayrollSummary> monthlyPayroll({
    required int year,
    required int month,
    String? projectId,
  }) {
    final visibleIds = visibleProjects.map((p) => p.id).toSet();
    final summaries = <EmployeePayrollSummary>[];

    for (final emp in _employees) {
      final records = _attendanceRecords.where((r) {
        if (r.employeeId != emp.id) return false;
        if (r.date.year != year || r.date.month != month) return false;
        if (!visibleIds.contains(r.projectId)) return false;
        if (projectId != null && r.projectId != projectId) return false;
        return true;
      }).toList();

      final belongsToScope = projectId != null
          ? emp.projectId == projectId
          : (emp.projectId != null && visibleIds.contains(emp.projectId));

      if (!belongsToScope && records.isEmpty) continue;

      var fullDays = 0;
      var halfDays = 0;
      var overtimeDays = 0;
      var absentDays = 0;
      var totalUnits = 0.0;

      for (final r in records) {
        totalUnits += r.status.workValue;
        switch (r.status) {
          case AttendanceStatus.full:
            fullDays++;
          case AttendanceStatus.half:
            halfDays++;
          case AttendanceStatus.overtime:
            overtimeDays++;
          case AttendanceStatus.absent:
            absentDays++;
        }
      }

      final baseSalary = totalUnits * emp.dailyRate;
      final adj = getAdjustment(emp.id, year, month);
      final netSalary = (baseSalary + adj.allowance - adj.advance)
          .clamp(0.0, double.infinity);

      final proj = projectById(
        projectId ?? emp.projectId ?? (records.isNotEmpty ? records.first.projectId : null),
      );

      summaries.add(
        EmployeePayrollSummary(
          employee: emp,
          projectName: proj?.name ?? 'Chưa phân công',
          fullDays: fullDays,
          halfDays: halfDays,
          overtimeDays: overtimeDays,
          absentDays: absentDays,
          totalWorkUnits: totalUnits,
          baseSalary: baseSalary,
          allowance: adj.allowance,
          advance: adj.advance,
          netSalary: netSalary,
          isPaid: adj.isPaid,
        ),
      );
    }

    summaries.sort((a, b) => b.netSalary.compareTo(a.netSalary));
    return summaries;
  }

  List<AttendanceRecord> monthlyRecordsForScope({
    required int year,
    required int month,
    String? projectId,
  }) {
    final visibleIds = visibleProjects.map((p) => p.id).toSet();
    return _attendanceRecords.where((r) {
      if (r.date.year != year || r.date.month != month) return false;
      if (!visibleIds.contains(r.projectId)) return false;
      if (projectId != null && r.projectId != projectId) return false;
      return true;
    }).toList();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!.notifier!;
  }
}
