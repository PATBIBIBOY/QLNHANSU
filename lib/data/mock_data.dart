import '../models/models.dart';
import '../utils/formatters.dart';

class MockData {
  static List<AppUser> initialUsers() => [
        const AppUser(
          id: 'u1',
          username: 'admin',
          password: '123',
          fullName: 'Nguyễn Minh Quân',
          role: UserRole.admin,
          assignedProjectIds: ['p1', 'p2', 'p3'],
        ),
        const AppUser(
          id: 'u2',
          username: 'chihuy1',
          password: '123',
          fullName: 'Trần Văn Hùng',
          role: UserRole.siteManager,
          assignedProjectIds: ['p1', 'p3'],
        ),
        const AppUser(
          id: 'u3',
          username: 'chihuy2',
          password: '123',
          fullName: 'Lê Hoàng Nam',
          role: UserRole.siteManager,
          assignedProjectIds: ['p2'],
        ),
        const AppUser(
          id: 'u4',
          username: 'ketoan',
          password: '123',
          fullName: 'Phạm Thị Lan Anh',
          role: UserRole.accountant,
          assignedProjectIds: [],
        ),
      ];

  static List<Project> initialProjects() {
    final now = DateTime.now();
    return [
      Project(
        id: 'p1',
        code: 'CT-001',
        name: 'Chung cư Sunrise Riverside',
        location: 'Quận 7, TP. Hồ Chí Minh',
        startDate: DateTime(now.year, now.month - 4, 10),
        status: ProjectStatus.active,
        description: 'Thi công phần thô và hoàn thiện Block B1 - 18 tầng.',
        managerName: 'Trần Văn Hùng',
      ),
      Project(
        id: 'p2',
        code: 'CT-002',
        name: 'Nhà máy Logistics Bình Dương',
        location: 'KCN VSIP II, Bình Dương',
        startDate: DateTime(now.year, now.month - 2, 5),
        status: ProjectStatus.active,
        description: 'Kết cấu thép nhà xưởng 12.000m² và hệ thống M&E.',
        managerName: 'Lê Hoàng Nam',
      ),
      Project(
        id: 'p3',
        code: 'CT-003',
        name: 'Biệt thự Thảo Điền Villa',
        location: 'TP. Thủ Đức, TP. Hồ Chí Minh',
        startDate: DateTime(now.year, now.month - 6, 15),
        status: ProjectStatus.paused,
        description: 'Hoàn thiện nội ngoại thất và cảnh quan sân vườn.',
        managerName: 'Trần Văn Hùng',
      ),
    ];
  }

  static List<Employee> initialEmployees() => const [
        Employee(
          id: 'e1',
          code: 'NV-01',
          fullName: 'Nguyễn Văn Tùng',
          phone: '0903 112 233',
          position: 'Đốc công',
          dailyRate: 650000,
          projectId: 'p1',
        ),
        Employee(
          id: 'e2',
          code: 'NV-02',
          fullName: 'Lê Thanh Bình',
          phone: '0918 445 566',
          position: 'Thợ chính xây tô',
          dailyRate: 520000,
          projectId: 'p1',
        ),
        Employee(
          id: 'e3',
          code: 'NV-03',
          fullName: 'Phạm Quốc Bảo',
          phone: '0932 778 899',
          position: 'Thợ sắt',
          dailyRate: 500000,
          projectId: 'p1',
        ),
        Employee(
          id: 'e4',
          code: 'NV-04',
          fullName: 'Võ Văn Hậu',
          phone: '0977 334 455',
          position: 'Thợ phụ',
          dailyRate: 380000,
          projectId: 'p1',
        ),
        Employee(
          id: 'e5',
          code: 'NV-05',
          fullName: 'Đỗ Minh Khoa',
          phone: '0909 667 788',
          position: 'Kỹ sư giám sát',
          dailyRate: 750000,
          projectId: 'p2',
        ),
        Employee(
          id: 'e6',
          code: 'NV-06',
          fullName: 'Huỳnh Tấn Phát',
          phone: '0912 889 900',
          position: 'Thợ hàn kết cấu',
          dailyRate: 550000,
          projectId: 'p2',
        ),
        Employee(
          id: 'e7',
          code: 'NV-07',
          fullName: 'Trương Công Minh',
          phone: '0988 221 144',
          position: 'Thợ điện nước M&E',
          dailyRate: 530000,
          projectId: 'p2',
        ),
        Employee(
          id: 'e8',
          code: 'NV-08',
          fullName: 'Bùi Văn Thắng',
          phone: '0965 554 433',
          position: 'Thợ phụ',
          dailyRate: 380000,
          projectId: 'p2',
        ),
        Employee(
          id: 'e9',
          code: 'NV-09',
          fullName: 'Nguyễn Thị Hoa',
          phone: '0937 998 877',
          position: 'Thợ sơn nước',
          dailyRate: 460000,
          projectId: 'p3',
        ),
        Employee(
          id: 'e10',
          code: 'NV-10',
          fullName: 'Phan Văn Tài',
          phone: '0944 123 789',
          position: 'Thợ mộc hoàn thiện',
          dailyRate: 540000,
          projectId: 'p3',
        ),
        Employee(
          id: 'e11',
          code: 'NV-11',
          fullName: 'Đặng Hoàng Long',
          phone: '0905 456 321',
          position: 'Lái máy xúc',
          dailyRate: 600000,
          projectId: null, // Nhân sự tự do chờ điều động
        ),
      ];

  static List<MaterialItem> initialMaterials() => const [
        MaterialItem(
          id: 'm1',
          projectId: 'p1',
          name: 'Xi măng Hà Tiên PCB40',
          unit: 'Bao',
          unitPrice: 92000,
          totalImported: 850,
          totalUsed: 620,
          minThreshold: 100,
        ),
        MaterialItem(
          id: 'm2',
          projectId: 'p1',
          name: 'Thép Hòa Phát Ø16',
          unit: 'Cây',
          unitPrice: 245000,
          totalImported: 400,
          totalUsed: 345,
          minThreshold: 60,
        ),
        MaterialItem(
          id: 'm3',
          projectId: 'p1',
          name: 'Cát vàng xây dựng',
          unit: 'm³',
          unitPrice: 360000,
          totalImported: 180,
          totalUsed: 115,
          minThreshold: 25,
        ),
        MaterialItem(
          id: 'm4',
          projectId: 'p1',
          name: 'Gạch ống Tuynel 4 lỗ',
          unit: 'Viên',
          unitPrice: 1400,
          totalImported: 45000,
          totalUsed: 32000,
          minThreshold: 5000,
        ),
        MaterialItem(
          id: 'm5',
          projectId: 'p2',
          name: 'Thép hình I300',
          unit: 'Tấn',
          unitPrice: 18500000,
          totalImported: 32,
          totalUsed: 24,
          minThreshold: 5,
        ),
        MaterialItem(
          id: 'm6',
          projectId: 'p2',
          name: 'Tôn lạnh Hoa Sen 0.45mm',
          unit: 'm²',
          unitPrice: 115000,
          totalImported: 3200,
          totalUsed: 2100,
          minThreshold: 400,
        ),
        MaterialItem(
          id: 'm7',
          projectId: 'p2',
          name: 'Ống luồn dây điện PVC Ø25',
          unit: 'Mét',
          unitPrice: 18000,
          totalImported: 1500,
          totalUsed: 1380,
          minThreshold: 150,
        ),
        MaterialItem(
          id: 'm8',
          projectId: 'p3',
          name: 'Sơn ngoại thất Jotun',
          unit: 'Thùng 18L',
          unitPrice: 2850000,
          totalImported: 24,
          totalUsed: 18,
          minThreshold: 5,
        ),
        MaterialItem(
          id: 'm9',
          projectId: 'p3',
          name: 'Gỗ sồi tự nhiên ốp trần',
          unit: 'm²',
          unitPrice: 950000,
          totalImported: 140,
          totalUsed: 95,
          minThreshold: 20,
        ),
      ];

  static List<MaterialTransaction> initialMaterialTransactions() {
    final now = DateTime.now();
    return [
      MaterialTransaction(
        id: 'tx1',
        projectId: 'p1',
        materialId: 'm1',
        materialName: 'Xi măng Hà Tiên PCB40',
        unit: 'Bao',
        type: MaterialTransactionType.import,
        quantity: 500,
        note: 'Nhập đợt 1 - NCC VLXD Miền Nam',
        timestamp: now.subtract(const Duration(days: 12, hours: 3)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx2',
        projectId: 'p1',
        materialId: 'm1',
        materialName: 'Xi măng Hà Tiên PCB40',
        unit: 'Bao',
        type: MaterialTransactionType.use,
        quantity: 380,
        note: 'Đổ bê tông sàn tầng 6',
        timestamp: now.subtract(const Duration(days: 9, hours: 5)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx3',
        projectId: 'p1',
        materialId: 'm1',
        materialName: 'Xi măng Hà Tiên PCB40',
        unit: 'Bao',
        type: MaterialTransactionType.import,
        quantity: 350,
        note: 'Nhập bổ sung đợt 2',
        timestamp: now.subtract(const Duration(days: 5, hours: 2)),
        performedBy: 'Nguyễn Minh Quân',
      ),
      MaterialTransaction(
        id: 'tx4',
        projectId: 'p1',
        materialId: 'm1',
        materialName: 'Xi măng Hà Tiên PCB40',
        unit: 'Bao',
        type: MaterialTransactionType.use,
        quantity: 240,
        note: 'Xây tường bao trục A-C',
        timestamp: now.subtract(const Duration(days: 2, hours: 4)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx5',
        projectId: 'p1',
        materialId: 'm2',
        materialName: 'Thép Hòa Phát Ø16',
        unit: 'Cây',
        type: MaterialTransactionType.import,
        quantity: 400,
        note: 'Nhập lô thép dầm sàn tầng 7',
        timestamp: now.subtract(const Duration(days: 7, hours: 1)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx6',
        projectId: 'p1',
        materialId: 'm2',
        materialName: 'Thép Hòa Phát Ø16',
        unit: 'Cây',
        type: MaterialTransactionType.use,
        quantity: 345,
        note: 'Gia công cốt thép cột & dầm',
        timestamp: now.subtract(const Duration(days: 1, hours: 6)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx7',
        projectId: 'p2',
        materialId: 'm5',
        materialName: 'Thép hình I300',
        unit: 'Tấn',
        type: MaterialTransactionType.import,
        quantity: 32,
        note: 'Nhập khung kèo xưởng khu B',
        timestamp: now.subtract(const Duration(days: 10, hours: 2)),
        performedBy: 'Lê Hoàng Nam',
      ),
      MaterialTransaction(
        id: 'tx8',
        projectId: 'p2',
        materialId: 'm5',
        materialName: 'Thép hình I300',
        unit: 'Tấn',
        type: MaterialTransactionType.use,
        quantity: 24,
        note: 'Lắp dựng khung cột chính',
        timestamp: now.subtract(const Duration(days: 3, hours: 3)),
        performedBy: 'Lê Hoàng Nam',
      ),
      MaterialTransaction(
        id: 'tx9',
        projectId: 'p2',
        materialId: 'm7',
        materialName: 'Ống luồn dây điện PVC Ø25',
        unit: 'Mét',
        type: MaterialTransactionType.use,
        quantity: 480,
        note: 'Đi âm hệ thống điện chiếu sáng',
        timestamp: now.subtract(const Duration(hours: 18)),
        performedBy: 'Lê Hoàng Nam',
      ),
      MaterialTransaction(
        id: 'tx10',
        projectId: 'p3',
        materialId: 'm8',
        materialName: 'Sơn ngoại thất Jotun',
        unit: 'Thùng 18L',
        type: MaterialTransactionType.import,
        quantity: 24,
        note: 'Nhập sơn mặt tiền biệt thự',
        timestamp: now.subtract(const Duration(days: 14)),
        performedBy: 'Trần Văn Hùng',
      ),
      MaterialTransaction(
        id: 'tx11',
        projectId: 'p3',
        materialId: 'm8',
        materialName: 'Sơn ngoại thất Jotun',
        unit: 'Thùng 18L',
        type: MaterialTransactionType.use,
        quantity: 18,
        note: 'Sơn lót và phủ 2 lớp mặt ngoài',
        timestamp: now.subtract(const Duration(days: 6)),
        performedBy: 'Trần Văn Hùng',
      ),
    ];
  }

  static List<AttendanceRecord> initialAttendance(List<Employee> employees) {
    final now = DateTime.now();
    final today = AppFormatters.dateOnly(now);
    final records = <AttendanceRecord>[];
    var counter = 1;

    // Generate attendance for current month up to today, and previous month
    final currentMonthStart = DateTime(now.year, now.month, 1);
    final prevMonthStart = DateTime(now.year, now.month - 1, 1);

    void populateRange(DateTime start, DateTime end) {
      for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
        if (d.weekday == DateTime.sunday) continue; // Chủ nhật nghỉ mặc định
        for (var i = 0; i < employees.length; i++) {
          final emp = employees[i];
          if (emp.projectId == null) continue;

          final seed = (d.day * 7 + i * 13 + d.month * 3) % 20;
          AttendanceStatus status;
          if (seed == 0) {
            status = AttendanceStatus.absent;
          } else if (seed == 1 || seed == 2) {
            status = AttendanceStatus.half;
          } else if (seed == 3 || seed == 4 || seed == 5) {
            status = AttendanceStatus.overtime;
          } else {
            status = AttendanceStatus.full;
          }

          records.add(
            AttendanceRecord(
              id: 'att_${counter++}',
              employeeId: emp.id,
              projectId: emp.projectId!,
              date: d,
              status: status,
              recordedBy: emp.projectId == 'p2' ? 'Lê Hoàng Nam' : 'Trần Văn Hùng',
            ),
          );
        }
      }
    }

    populateRange(prevMonthStart, currentMonthStart.subtract(const Duration(days: 1)));
    // For current month, populate up to yesterday so today can be interactively marked,
    // or include today for first few employees so screen looks active right away.
    final yesterday = today.subtract(const Duration(days: 1));
    if (!yesterday.isBefore(currentMonthStart)) {
      populateRange(currentMonthStart, yesterday);
    }

    // Mark today for first project employees so today's attendance has sample data
    if (today.weekday != DateTime.sunday) {
      for (final emp in employees.where((e) => e.projectId == 'p1')) {
        records.add(
          AttendanceRecord(
            id: 'att_${counter++}',
            employeeId: emp.id,
            projectId: emp.projectId!,
            date: today,
            status: emp.id == 'e3' ? AttendanceStatus.overtime : AttendanceStatus.full,
            recordedBy: 'Trần Văn Hùng',
          ),
        );
      }
    }

    return records;
  }

  static Map<String, PayrollAdjustment> initialPayrollAdjustments() {
    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1, 1);
    return {
      'e1_${now.year}_${now.month}': PayrollAdjustment(
        employeeId: 'e1',
        year: now.year,
        month: now.month,
        allowance: 500000,
        advance: 1000000,
        isPaid: false,
      ),
      'e5_${now.year}_${now.month}': PayrollAdjustment(
        employeeId: 'e5',
        year: now.year,
        month: now.month,
        allowance: 800000,
        advance: 0,
        isPaid: false,
      ),
      'e1_${prevMonth.year}_${prevMonth.month}': PayrollAdjustment(
        employeeId: 'e1',
        year: prevMonth.year,
        month: prevMonth.month,
        allowance: 500000,
        advance: 0,
        isPaid: true,
      ),
      'e2_${prevMonth.year}_${prevMonth.month}': PayrollAdjustment(
        employeeId: 'e2',
        year: prevMonth.year,
        month: prevMonth.month,
        allowance: 300000,
        advance: 500000,
        isPaid: true,
      ),
    };
  }
}
