import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../state/task_store.dart';
import 'app_shell.dart';
import 'login_screen.dart';
import 'registration_screen.dart';
import 'splash_screen.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _isAuthenticated = false;
  bool _showSplash = true;
  bool _showRegistration = false;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _isAuthenticated = client.auth.isAuthenticated;
    client.auth.authInfoListenable.addListener(_onAuthChanged);
    _splashTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    client.auth.authInfoListenable.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final isAuthenticated = client.auth.isAuthenticated;
    if (!isAuthenticated) taskStore.clear();
    if (mounted) setState(() => _isAuthenticated = isAuthenticated);
  }

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    if (_showSplash) {
      screen = const SplashScreen(key: ValueKey('splash'));
    } else if (_isAuthenticated) {
      screen = const AppShell(key: ValueKey('app'));
    } else if (_showRegistration) {
      screen = RegistrationScreen(
        key: const ValueKey('registration'),
        onLogin: () => setState(() => _showRegistration = false),
      );
    } else {
      screen = LoginScreen(
        key: const ValueKey('login'),
        onRegister: () => setState(() => _showRegistration = true),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: screen,
    );
  }
}
