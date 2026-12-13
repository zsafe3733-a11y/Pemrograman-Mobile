import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import 'admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'user_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    final api = context.read<AppState>().api;
    Widget destination = const LoginScreen();
    try {
      final token = await api.getToken();
      if (token != null) {
        final user = await api.getMe();
        destination = user.isAdmin ? const AdminDashboardScreen() : const UserDashboardScreen();
      }
    } catch (_) {
      destination = const LoginScreen();
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, _, _, child) => child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Image.asset(
              'assets/images/luncer_app.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.account_balance_rounded,
                size: 120,
                color: Color(0xFF123B78),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
