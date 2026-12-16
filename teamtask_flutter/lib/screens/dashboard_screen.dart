// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import '../state/task_insights.dart';
import '../state/task_store.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/section_heading.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_feedback.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.onCreateTask,
    required this.onShowAllTasks,
    required this.onShowCalendar,
    required this.onOpenTask,
    required this.onEditTask,
    super.key,
  });

  final VoidCallback onCreateTask;
  final VoidCallback onShowAllTasks;
  final VoidCallback onShowCalendar;
  final ValueChanged<Task> onOpenTask;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: taskStore,
      builder: (context, _) {
        final tasks = taskStore.tasks;
        final statistics = taskStore.statistics;
        final now = DateTime.now();
        final overdue = overdueTasks(tasks, now: now);
        final upcoming = upcomingTasks(tasks, now: now);
        if (taskStore.isLoading && tasks.isEmpty) {
          return const LoadingPanel();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 16, 30, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WelcomeHeader(onCreateTask: onCreateTask),
                  if (taskStore.errorMessage != null) ...[
                    const SizedBox(height: 18),
                    ErrorBanner(
                      message: taskStore.errorMessage!,
                      onRetry: taskStore.refresh,
                    ),
                  ],
                  const SizedBox(height: 26),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final count = constraints.maxWidth >= 1180
                          ? 5
                          : constraints.maxWidth >= 720
                          ? 3
                          : 2;
                      return GridView.count(
                        crossAxisCount: count,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: count == 5 ? 1.23 : 1.43,
                        children: [
                          StatCard(
                            label: 'Total tasks',
                            value: statistics?.total ?? tasks.length,
                            icon: Icons.checklist_rounded,
                            color: TaskColors.primary,
                            caption: 'Across your workspace',
                          ),
                          StatCard(
                            label: 'Completed',
                            value: statistics?.completed ?? 0,
                            icon: Icons.task_alt_rounded,
                            color: TaskColors.green,
                            caption: 'Nicely done',
                          ),
                          StatCard(
                            label: 'In progress',
                            value: statistics?.inProgress ?? 0,
                            icon: Icons.autorenew_rounded,
                            color: TaskColors.indigo,
                            caption: 'Moving forward',
                          ),
                          StatCard(
                            label: 'Pending',
                            value: statistics?.pending ?? 0,
                            icon: Icons.hourglass_bottom_rounded,
                            color: TaskColors.amber,
                            caption: 'Ready when you are',
                          ),
                          StatCard(
                            label: 'Overdue',
                            value: statistics?.overdue ?? 0,
                            icon: Icons.event_busy_rounded,
                            color: TaskColors.red,
                            caption: 'Needs attention',
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth > 760;
                      final completionCard = _CompletionCard(
                        completed: statistics?.completed ?? 0,
                        total: statistics?.total ?? 0,
                      );
                      final priorityCard = _PriorityOverview(tasks: tasks);
                      if (!wide) {
                        return Column(
                          children: [
                            completionCard,
                            const SizedBox(height: 14),
                            priorityCard,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: completionCard),
                          const SizedBox(width: 14),
                          Expanded(flex: 5, child: priorityCard),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  SectionHeading(
                    title: 'Overdue tasks',
                    subtitle: 'Open items that need attention.',
                  ),
                  const SizedBox(height: 14),
                  if (overdue.isEmpty)
                    const _DeadlineEmptyState(
                      message: 'You’re all caught up on overdue tasks.',
                      icon: Icons.check_circle_outline_rounded,
                    )
                  else
                    _DashboardTaskList(
                      tasks: overdue.take(3).toList(),
                      onOpenTask: onOpenTask,
                      onEditTask: onEditTask,
                    ),
                  const SizedBox(height: 26),
                  SectionHeading(
                    title: 'Upcoming deadlines',
                    subtitle: 'Due today or within the next seven days.',
                    actionLabel: 'View calendar',
                    onAction: onShowCalendar,
                  ),
                  const SizedBox(height: 14),
                  if (upcoming.isEmpty)
                    const _DeadlineEmptyState(
                      message: 'No upcoming deadlines in the next seven days.',
                      icon: Icons.event_available_rounded,
                    )
                  else
                    _DashboardTaskList(
                      tasks: upcoming.take(3).toList(),
                      onOpenTask: onOpenTask,
                      onEditTask: onEditTask,
                    ),
                  const SizedBox(height: 30),
                  SectionHeading(
                    title: 'Recent tasks',
                    subtitle: 'A quick look at what’s on your plate.',
                    actionLabel: 'View all',
                    onAction: onShowAllTasks,
                  ),
                  const SizedBox(height: 14),
                  if (tasks.isEmpty)
                    SizedBox(
                      height: 245,
                      child: EmptyPanel(
                        title: 'A fresh start',
                        message:
                            'Create your first task and give your day a little direction.',
                        actionLabel: 'Create your first task',
                        onAction: onCreateTask,
                      ),
                    )
                  else
                    ...tasks
                        .take(4)
                        .map(
                          (task) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TaskCard(
                              task: task,
                              onOpen: () => onOpenTask(task),
                              onEdit: () => onEditTask(task),
                              onDelete: () => confirmDeleteTask(context, task),
                              onToggle: () => runTaskAction(
                                context,
                                () => taskStore.toggleTaskStatus(task),
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashboardTaskList extends StatelessWidget {
  const _DashboardTaskList({
    required this.tasks,
    required this.onOpenTask,
    required this.onEditTask,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onOpenTask;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final task in tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaskCard(
              task: task,
              onOpen: () => onOpenTask(task),
              onEdit: () => onEditTask(task),
              onDelete: () => confirmDeleteTask(context, task),
              onToggle: () => runTaskAction(
                context,
                () => taskStore.toggleTaskStatus(task),
              ),
            ),
          ),
      ],
    );
  }
}

class _DeadlineEmptyState extends StatelessWidget {
  const _DeadlineEmptyState({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: TaskColors.surface,
        border: Border.all(color: TaskColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: TaskColors.green, size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: TaskColors.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.onCreateTask});

  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting 👋',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Here’s what’s happening with your work today.',
                style: TextStyle(color: TaskColors.muted, fontSize: 14),
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: onCreateTask,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New task'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            backgroundColor: TaskColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (completed * 100 / total).round();
    return Container(
      height: 190,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF3445B9), Color(0xFF6975EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Completion rate',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : completed / total,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                '$completed of $total tasks completed',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityOverview extends StatelessWidget {
  const _PriorityOverview({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final counts = {
      TaskPriority.high: tasks
          .where((t) => t.priority == TaskPriority.high)
          .length,
      TaskPriority.medium: tasks
          .where((t) => t.priority == TaskPriority.medium)
          .length,
      TaskPriority.low: tasks
          .where((t) => t.priority == TaskPriority.low)
          .length,
    };

    return Container(
      height: 190,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: TaskColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: TaskColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Priority overview',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 17),
          for (final priority in TaskPriority.values) ...[
            _PriorityRow(
              priority: priority,
              count: counts[priority] ?? 0,
              total: tasks.length,
            ),
            if (priority != TaskPriority.low) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.priority,
    required this.count,
    required this.total,
  });

  final TaskPriority priority;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TaskPriority.low => TaskColors.green,
      TaskPriority.medium => TaskColors.amber,
      TaskPriority.high => TaskColors.red,
    };
    return Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(
            priority.name[0].toUpperCase() + priority.name.substring(1),
            style: TextStyle(
              color: TaskColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 6,
              backgroundColor: TaskColors.canvas,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 20,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
