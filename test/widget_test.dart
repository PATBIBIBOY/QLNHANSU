import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qlnhansu/main.dart';
import 'package:qlnhansu/models/models.dart';
import 'package:qlnhansu/state/app_state.dart';

void main() {
  group('AppState business logic tests', () {
    test('Multi-user login and project visibility scoping', () {
      final state = AppState();
      expect(state.currentUser, isNull);

      final badLogin = state.login('admin', 'wrong');
      expect(badLogin, isNotNull);

      final okLogin = state.login('admin', '123');
      expect(okLogin, isNull);
      expect(state.canManageProjects, isTrue);
      expect(state.visibleProjects.length, 3);

      // Switch to Site Manager 2 (assigned only to p2)
      state.quickLogin('u3');
      expect(state.canManageProjects, isFalse);
      expect(state.visibleProjects.length, 1);
      expect(state.visibleProjects.first.id, 'p2');
    });

    test('Add/delete project and add/remove employee inside project', () {
      final state = AppState();
      state.quickLogin('u1');

      final initialCount = state.allProjects.length;
      state.addProject(
        code: 'CT-099',
        name: 'Cầu vượt Test',
        location: 'Hà Nội',
        startDate: DateTime(2026, 12, 1),
        status: ProjectStatus.active,
      );
      expect(state.allProjects.length, initialCount + 1);
      final created = state.allProjects.first;
      expect(created.name, 'Cầu vượt Test');

      state.addEmployee(
        code: 'NV-99',
        fullName: 'Nguyễn Văn Test',
        phone: '0900000000',
        position: 'Thợ test',
        dailyRate: 500000,
        projectId: created.id,
      );
      expect(state.employeesInProject(created.id).length, 1);

      state.deleteProject(created.id);
      expect(state.allProjects.length, initialCount);
      final testEmp = state.allEmployees.firstWhere((e) => e.code == 'NV-99');
      expect(testEmp.projectId, isNull);
    });

    test('Material import, use, remaining, validation, and per-project history',
        () {
      final state = AppState();
      state.quickLogin('u2'); // Trần Văn Hùng

      state.addMaterial(
        projectId: 'p1',
        name: 'Đá 1x2',
        unit: 'm³',
        unitPrice: 400000,
        initialImport: 50,
        note: 'Nhập thử nghiệm',
      );
      final mat = state.materialsInProject('p1').firstWhere(
            (m) => m.name == 'Đá 1x2',
          );
      expect(mat.remaining, 50);

      final overUseErr = state.useMaterial(materialId: mat.id, quantity: 60);
      expect(overUseErr, isNotNull);

      final useErr = state.useMaterial(
        materialId: mat.id,
        quantity: 20,
        note: 'Đổ móng',
      );
      expect(useErr, isNull);

      final updated =
          state.materialsInProject('p1').firstWhere((m) => m.id == mat.id);
      expect(updated.totalImported, 50);
      expect(updated.totalUsed, 20);
      expect(updated.remaining, 30);

      final p1History = state.transactionsForProject('p1');
      expect(p1History.first.materialName, 'Đá 1x2');
      expect(p1History.first.type, MaterialTransactionType.use);
      expect(p1History.first.performedBy, 'Trần Văn Hùng');
    });

    test('Daily attendance and monthly payroll calculation', () {
      final state = AppState();
      state.quickLogin('u1');

      state.addEmployee(
        code: 'NV-TEST',
        fullName: 'Trần Công Test',
        phone: '0911111111',
        position: 'Thợ chính',
        dailyRate: 500000,
        projectId: 'p1',
      );
      final emp = state.allEmployees.firstWhere((e) => e.code == 'NV-TEST');

      state.setAttendance(
        employeeId: emp.id,
        projectId: 'p1',
        date: DateTime(2025, 1, 2),
        status: AttendanceStatus.full,
      );
      state.setAttendance(
        employeeId: emp.id,
        projectId: 'p1',
        date: DateTime(2025, 1, 3),
        status: AttendanceStatus.overtime,
      );
      state.setAttendance(
        employeeId: emp.id,
        projectId: 'p1',
        date: DateTime(2025, 1, 4),
        status: AttendanceStatus.half,
      );
      state.updateAdjustment(
        employeeId: emp.id,
        year: 2025,
        month: 1,
        allowance: 200000,
        advance: 100000,
        isPaid: true,
      );

      final payroll = state.monthlyPayroll(year: 2025, month: 1, projectId: 'p1');
      final empPay = payroll.firstWhere((p) => p.employee.id == emp.id);
      expect(empPay.totalWorkUnits, 3.0); // 1.0 + 1.5 + 0.5
      expect(empPay.baseSalary, 1500000);
      expect(empPay.netSalary, 1600000); // 1.5M + 200k - 100k
      expect(empPay.isPaid, isTrue);
    });
  });

  testWidgets('Login and navigate main tabs smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const QlNhanSuApp());

    expect(find.text('Đăng nhập hệ thống'), findsOneWidget);
    expect(find.textContaining('Nguyễn Minh Quân'), findsOneWidget);

    // Quick login as Admin
    final adminCard = find.textContaining('Nguyễn Minh Quân');
    await tester.ensureVisible(adminCard);
    await tester.tap(adminCard);
    await tester.pumpAndSettle();

    // Lands on Projects tab
    expect(find.text('Chung cư Sunrise Riverside'), findsOneWidget);

    // Navigate to Vật tư
    await tester.tap(find.text('Vật tư').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Xi măng Hà Tiên'), findsOneWidget);

    // Navigate to Chấm công
    await tester.tap(find.text('Chấm công').first);
    await tester.pumpAndSettle();
    expect(find.text('Chấm công theo ngày'), findsOneWidget);
    expect(find.text('Tính lương cuối tháng'), findsOneWidget);

    // Navigate to Thống kê
    await tester.tap(find.text('Thống kê').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Báo cáo thống kê'), findsOneWidget);
  });

  testWidgets('Mobile viewport (390x844) renders projects and add project dialog without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const QlNhanSuApp());

    final adminCard = find.textContaining('Nguyễn Minh Quân');
    await tester.ensureVisible(adminCard);
    await tester.tap(adminCard);
    await tester.pumpAndSettle();

    // Projects must render cleanly in mobile ListView
    expect(find.text('Chung cư Sunrise Riverside'), findsOneWidget);
    expect(find.text('Nhà máy Logistics Bình Dương'), findsOneWidget);

    // Open Add Project dialog and verify status dropdown does not overflow
    await tester.tap(find.text('Thêm CT'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm công trình mới'), findsOneWidget);
    expect(find.text('Đang thi công'), findsWidgets);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    // Open Project Detail and switch tabs
    await tester.tap(find.text('Chung cư Sunrise Riverside'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nhân sự ('), findsOneWidget);
    await tester.tap(find.textContaining('Nguyên vật liệu ('));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Lịch sử vật tư ('));
    await tester.pumpAndSettle();

    // Go back and check all bottom navigation tabs on mobile
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nhân sự').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vật tư').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Lịch sử nhập / xuất'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chấm công').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tính lương cuối tháng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thống kê').last);
    await tester.pumpAndSettle();
  });
}
