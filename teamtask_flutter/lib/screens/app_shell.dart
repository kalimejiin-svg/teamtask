// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../client.dart';
import '../design_system/team_task_theme.dart';
import '../state/task_store.dart';
import '../widgets/brand_mark.dart';
import 'all_tasks_screen.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'task_details_screen.dart';
import 'task_form_screen.dart';

enum _AppSection { dashboard, tasks, calendar, profile, settings }

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  _AppSection _section = _AppSection.dashboard;

  @override
  void initState() {
    super.initState();
    taskStore.refresh();
  }

  Future<void> _openTaskForm({Task? task}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskFormScreen(task: task),
      ),
    );
  }

  Future<void> _openTaskDetails(Task task) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailsScreen(
          task: task,
          onEdit: () => _openTaskForm(task: task),
        ),
      ),
    );
  }

  String get _sectionTitle {
    return switch (_section) {
      _AppSection.dashboard => 'Overview',
      _AppSection.tasks => 'All tasks',
      _AppSection.calendar => 'Calendar',
      _AppSection.profile => 'Your profile',
      _AppSection.settings => 'Settings',
    };
  }

  Widget _buildSection() {
    return switch (_section) {
      _AppSection.dashboard => DashboardScreen(
        onCreateTask: () => _openTaskForm(),
        onShowAllTasks: () => setState(() => _section = _AppSection.tasks),
        onShowCalendar: () => setState(() => _section = _AppSection.calendar),
        onOpenTask: _openTaskDetails,
        onEditTask: (task) => _openTaskForm(task: task),
      ),
      _AppSection.tasks => AllTasksScreen(
        onCreateTask: () => _openTaskForm(),
        onOpenTask: _openTaskDetails,
        onEditTask: (task) => _openTaskForm(task: task),
      ),
      _AppSection.calendar => CalendarScreen(
        onOpenTask: _openTaskDetails,
        onEditTask: (task) => _openTaskForm(task: task),
      ),
      _AppSection.profile => const ProfileScreen(),
      _AppSection.settings => const SettingsScreen(),
    };
  }

  void _selectSection(_AppSection section) {
    setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 980;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isDesktop)
                  _DesktopSidebar(
                    section: _section,
                    onSelect: _selectSection,
                    onCreateTask: () => _openTaskForm(),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        title: _sectionTitle,
                        showMobileMenu: !isDesktop,
                        onProfile: () => _selectSection(_AppSection.profile),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: KeyedSubtree(
                            key: ValueKey(_section),
                            child: _buildSection(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _section.index,
                  onDestinationSelected: (index) =>
                      _selectSection(_AppSection.values[index]),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.space_dashboard_outlined),
                      selectedIcon: Icon(Icons.space_dashboard_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Tasks',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.calendar_month_rounded),
                      label: 'Calendar',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.tune_rounded),
                      selectedIcon: Icon(Icons.tune_rounded),
                      label: 'Settings',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.section,
    required this.onSelect,
    required this.onCreateTask,
  });

  final _AppSection section;
  final ValueChanged<_AppSection> onSelect;
  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      padding: const EdgeInsets.fromLTRB(20, 26, 16, 20),
      decoration: BoxDecoration(
        color: TaskColors.surface,
        border: Border(right: BorderSide(color: TaskColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 8),
            child: BrandMark(),
          ),
          const SizedBox(height: 38),
          FilledButton.icon(
            onPressed: onCreateTask,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create task'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: TaskColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.only(left: 10, bottom: 11),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: TaskColors.muted,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _SidebarItem(
            label: 'Overview',
            icon: Icons.space_dashboard_outlined,
            selected: section == _AppSection.dashboard,
            onTap: () => onSelect(_AppSection.dashboard),
          ),
          _SidebarItem(
            label: 'All tasks',
            icon: Icons.checklist_rounded,
            selected: section == _AppSection.tasks,
            onTap: () => onSelect(_AppSection.tasks),
          ),
          _SidebarItem(
            label: 'Calendar',
            icon: Icons.calendar_month_outlined,
            selected: section == _AppSection.calendar,
            onTap: () => onSelect(_AppSection.calendar),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TaskColors.canvas,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xFFE7E9FF),
                  child: Icon(
                    Icons.person_rounded,
                    size: 19,
                    color: TaskColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My account',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Personal workspace',
                        style: TextStyle(
                          fontSize: 10,
                          color: TaskColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  onSelected: (value) async {
                    if (value == 'profile') {
                      onSelect(_AppSection.profile);
                    } else if (value == 'signOut') {
                      await client.auth.signOutDevice();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'profile', child: Text('Profile')),
                    PopupMenuItem(value: 'signOut', child: Text('Sign out')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SidebarItem(
            label: 'Profile',
            icon: Icons.person_outline_rounded,
            selected: section == _AppSection.profile,
            onTap: () => onSelect(_AppSection.profile),
          ),
          _SidebarItem(
            label: 'Settings',
            icon: Icons.tune_rounded,
            selected: section == _AppSection.settings,
            onTap: () => onSelect(_AppSection.settings),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? TaskColors.primary : TaskColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected ? const Color(0xFFEEF0FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? TaskColors.primaryDark : TaskColors.ink,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.showMobileMenu,
    required this.onProfile,
  });

  final String title;
  final bool showMobileMenu;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(showMobileMenu ? 18 : 32, 16, 24, 14),
      child: Row(
        children: [
          if (showMobileMenu) ...[
            const BrandMark(compact: true),
            const SizedBox(width: 13),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: TaskColors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: TaskColors.line),
            ),
            child: IconButton(
              onPressed: onProfile,
              tooltip: 'Open profile',
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.person_outline_rounded,
                size: 19,
                color: TaskColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
