// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../design_system/team_task_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/feedback_panel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late var _profileFuture = runAuthenticatedRequest(
    client.auth,
    () => client.modules.serverpod_auth_core.userProfileInfo.get(),
  );
  bool _isSigningOut = false;
  bool _isSavingProfile = false;

  Future<void> _editProfile(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();
    final fullName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Full name'),
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) return 'Enter your name.';
              if (name.length > 100) return 'Use 100 characters or fewer.';
              return null;
            },
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(controller.text.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (fullName == null || !mounted) return;

    setState(() => _isSavingProfile = true);
    try {
      final updated = await runAuthenticatedRequest(
        client.auth,
        () => client.profile.changeFullName(fullName),
      );
      if (mounted) {
        setState(() => _profileFuture = Future.value(updated));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update your profile: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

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
                'Your profile',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Your account details and workspace identity.',
                style: TextStyle(color: TaskColors.muted),
              ),
              const SizedBox(height: 24),
              FutureBuilder(
                future: _profileFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ErrorBanner(
                      message: 'Could not load your profile: ${snapshot.error}',
                      onRetry: () {
                        setState(() {
                          _profileFuture = runAuthenticatedRequest(
                            client.auth,
                            () => client
                                .modules
                                .serverpod_auth_core
                                .userProfileInfo
                                .get(),
                          );
                        });
                      },
                    );
                  }
                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 230,
                      child: LoadingPanel(label: 'Loading your profile…'),
                    );
                  }

                  final profile = snapshot.data!;
                  final name = profile.fullName?.trim().isNotEmpty == true
                      ? profile.fullName!.trim()
                      : profile.userName?.trim().isNotEmpty == true
                      ? profile.userName!.trim()
                      : 'TeamTask member';
                  final initials = name
                      .split(RegExp(r'\s+'))
                      .take(2)
                      .map((part) => part.isEmpty ? '' : part[0].toUpperCase())
                      .join();
                  return Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: TaskColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: TaskColors.line),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: const Color(0xFFE9EBFF),
                          foregroundImage: profile.imageUrl == null
                              ? null
                              : NetworkImage(profile.imageUrl.toString()),
                          child: Text(
                            initials.isEmpty ? 'T' : initials,
                            style: const TextStyle(
                              color: TaskColors.primaryDark,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.email ?? 'Email not provided',
                          style: TextStyle(color: TaskColors.muted),
                        ),
                        const SizedBox(height: 17),
                        OutlinedButton.icon(
                          onPressed: _isSavingProfile
                              ? null
                              : () => _editProfile(name),
                          icon: _isSavingProfile
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.edit_outlined),
                          label: Text(
                            _isSavingProfile ? 'Saving…' : 'Edit profile',
                          ),
                        ),
                        const SizedBox(height: 26),
                        Divider(color: TaskColors.line),
                        const SizedBox(height: 10),
                        _ProfileDetail(
                          label: 'Display name',
                          value: name,
                          icon: Icons.badge_outlined,
                        ),
                        _ProfileDetail(
                          label: 'Email address',
                          value: profile.email ?? 'Not provided',
                          icon: Icons.mail_outline_rounded,
                        ),
                        _ProfileDetail(
                          label: 'Workspace',
                          value: 'Personal workspace',
                          icon: Icons.work_outline_rounded,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isSigningOut ? null : _signOut,
                            icon: _isSigningOut
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded),
                            label: Text(
                              _isSigningOut ? 'Signing out…' : 'Sign out',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: TaskColors.red,
                              side: BorderSide(
                                color: TaskColors.red.withValues(alpha: 0.3),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  BrandMark(compact: true),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your account is protected by TeamTask’s secure sign-in.',
                      style: TextStyle(
                        color: TaskColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 19, color: TaskColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(color: TaskColors.muted)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
