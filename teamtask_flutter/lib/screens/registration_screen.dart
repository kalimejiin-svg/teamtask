// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../widgets/auth_screen_frame.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({required this.onLogin, super.key});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return AuthScreenFrame(
      isRegistration: true,
      onSwitchMode: onLogin,
    );
  }
}
