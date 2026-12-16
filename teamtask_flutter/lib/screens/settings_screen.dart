// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../design_system/team_task_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _taskReminders = true;
  bool _weeklySummary = false;
  bool _reducedMotion = false;
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await client.auth.signOutDevice();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not sign out: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(30, 16, 30, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Make it yours.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'A few preferences to make your workspace feel right.',
                style: TextStyle(color: TaskColors.muted),
              ),
              const SizedBox(height: 24),
              _SettingsSection(
                title: 'Notifications',
                subtitle: 'Choose what you’d like to be reminded about.',
                children: [
                  _PreferenceTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Task reminders',
                    subtitle: 'Keep upcoming due dates on your radar.',
                    value: _taskReminders,
                    onChanged: (value) => setState(
                      () => _taskReminders = value,
                    ),
                  ),
                  Divider(height: 1, color: TaskColors.line),
                  _PreferenceTile(
                    icon: Icons.auto_graph_rounded,
                    title: 'Weekly summary',
                    subtitle: 'A quick recap of your progress.',
                    value: _weeklySummary,
                    onChanged: (value) => setState(
                      () => _weeklySummary = value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: 'Appearance',
                subtitle: 'A comfortable workspace for focused work.',
                children: [
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: teamTaskThemeMode,
                    builder: (context, themeMode, _) => SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      secondary: _SettingsIcon(
                        icon: themeMode == ThemeMode.dark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: TaskColors.amber,
                      ),
                      title: const Text(
                        'Dark theme',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        themeMode == ThemeMode.dark
                            ? 'Dim surfaces for low-light work'
                            : 'Use a clean, light workspace',
                      ),
                      value: themeMode == ThemeMode.dark,
                      activeTrackColor: TaskColors.primary,
                      onChanged: (enabled) {
                        teamTaskThemeMode.value = enabled
                            ? ThemeMode.dark
                            : ThemeMode.light;
                      },
                    ),
                  ),
                  Divider(height: 1, color: TaskColors.line),
                  _PreferenceTile(
                    icon: Icons.animation_rounded,
                    title: 'Reduce motion',
                    subtitle: 'Use simpler transitions throughout the app.',
                    value: _reducedMotion,
                    onChanged: (value) =>
                        setState(() => _reducedMotion = value),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: 'Account',
                subtitle: 'Manage your active TeamTask session.',
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                    leading: const _SettingsIcon(
                      icon: Icons.lock_outline_rounded,
                      color: TaskColors.primary,
                    ),
                    title: const Text(
                      'Secure sign-in',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Your account is managed by Serverpod authentication.',
                    ),
                  ),
                  Divider(height: 1, color: TaskColors.line),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                    leading: const _SettingsIcon(
                      icon: Icons.logout_rounded,
                      color: TaskColors.red,
                    ),
                    title: const Text(
                      'Sign out',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: TaskColors.red,
                      ),
                    ),
                    subtitle: const Text('End this session on this device.'),
                    trailing: _isSigningOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: TaskColors.muted,
                          ),
                    onTap: _isSigningOut ? null : _signOut,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'TeamTask · Made for thoughtful teamwork',
                  style: TextStyle(color: TaskColors.muted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TaskColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: TaskColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: TaskColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18),
      secondary: _SettingsIcon(icon: icon, color: TaskColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      value: value,
      activeTrackColor: TaskColors.primary,
      onChanged: onChanged,
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
