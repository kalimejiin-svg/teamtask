// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../widgets/auth_screen_frame.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({required this.onRegister, super.key});

  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return AuthScreenFrame(
      isRegistration: false,
      onSwitchMode: onRegister,
    );
  }
}
