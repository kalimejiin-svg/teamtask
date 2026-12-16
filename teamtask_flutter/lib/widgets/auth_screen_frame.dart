// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../design_system/team_task_theme.dart';
import 'brand_mark.dart';

class AuthScreenFrame extends StatelessWidget {
  const AuthScreenFrame({
    required this.isRegistration,
    required this.onSwitchMode,
    super.key,
  });

  final bool isRegistration;
  final VoidCallback onSwitchMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TaskColors.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          return Row(
            children: [
              if (isWide) const Expanded(child: _AuthIntroPanel()),
              Expanded(
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 56 : 24,
                        vertical: 28,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!isWide) ...[
                              const BrandMark(),
                              const SizedBox(height: 40),
                            ],
                            Text(
                              isRegistration
                                  ? 'Start with a clear plan.'
                                  : 'Good to see you again.',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.2,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isRegistration
                                  ? 'Create your account and bring your work together.'
                                  : 'Sign in to pick up where your team left off.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: TaskColors.muted),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: TaskColors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: TaskColors.line),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF1F2A5A,
                                    ).withValues(alpha: 0.07),
                                    blurRadius: 32,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: EmailSignInWidget(
                                client: client,
                                startScreen: isRegistration
                                    ? EmailFlowScreen.startRegistration
                                    : EmailFlowScreen.login,
                                onError: (error) {
                                  if (!context.mounted) return;
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  messenger
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(error.toString()),
                                      ),
                                    );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: TextButton(
                                onPressed: onSwitchMode,
                                child: Text(
                                  isRegistration
                                      ? 'Already have an account? Sign in'
                                      : 'New to TeamTask? Create an account',
                                  style: const TextStyle(
                                    color: TaskColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                'By continuing, you agree to use TeamTask responsibly.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: TaskColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AuthIntroPanel extends StatelessWidget {
  const _AuthIntroPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF25347D), Color(0xFF5262E7), Color(0xFF7869E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -85,
            top: -50,
            child: _GlowCircle(size: 320),
          ),
          Positioned(
            left: -100,
            bottom: -130,
            child: _GlowCircle(size: 360),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(54, 48, 48, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandMark(light: true),
                const Spacer(),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Make room for\nyour best work.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.8,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'A calm, focused place to plan tasks, align priorities, and celebrate progress.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 34),
                const _IntroBenefit(
                  icon: Icons.track_changes_rounded,
                  label: 'Keep every priority in view',
                ),
                const SizedBox(height: 16),
                const _IntroBenefit(
                  icon: Icons.bolt_rounded,
                  label: 'Move from plan to progress',
                ),
                const Spacer(),
                Text(
                  'Thoughtful work starts with a little clarity.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.055),
      ),
    );
  }
}

class _IntroBenefit extends StatelessWidget {
  const _IntroBenefit({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
