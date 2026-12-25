// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'client.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';
import 'state/alerty_state.dart';
import 'theme/alerty_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const AlertyApp());
}

class AlertyApp extends StatelessWidget {
  const AlertyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AlertyState(),
      child: MaterialApp(
        title: 'Alerty — Hazard alerts, near you',
        debugShowCheckedModeBanner: false,
        theme: AlertyTheme.darkTheme(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select<AlertyState, bool>(
      (s) => s.isAuthenticated,
    );
    return isAuthenticated ? const AppShell() : const AuthScreen();
  }
}
