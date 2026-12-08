import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const QlNhanSuApp());
}

class QlNhanSuApp extends StatefulWidget {
  const QlNhanSuApp({super.key});

  @override
  State<QlNhanSuApp> createState() => _QlNhanSuAppState();
}

class _QlNhanSuAppState extends State<QlNhanSuApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _appState,
      child: MaterialApp(
        title: 'Quản Lý Nhân Sự Công Trình',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: AnimatedBuilder(
          animation: _appState,
          builder: (context, _) {
            if (_appState.currentUser == null) {
              return const LoginScreen();
            }
            return const HomeShell();
          },
        ),
      ),
    );
  }
}
