// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import '../state/task_store.dart';
import '../widgets/task_feedback.dart';
import '../widgets/task_presentation.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    required this.task,
    required this.onEdit,
    super.key,
  });

  final Task task;
  final Future<void> Function() onEdit;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Task _task = widget.task;
  bool _isDeleting = false;

  Future<void> _edit() async {
    await widget.onEdit();
    if (!mounted) return;
    _replaceFromStore();
  }

  void _replaceFromStore() {
    final matches = taskStore.tasks.where((task) => task.id == _task.id);
    if (matches.isNotEmpty) setState(() => _task = matches.first);
  }

  Future<void> _delete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this task?'),
        content: Text('"${_task.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TaskColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete task'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await taskStore.deleteTask(_task);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete task: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overdue =
        _task.dueDate != null &&
        _task.dueDate!.isBefore(DateTime.now()) &&
        _task.status != TaskStatus.completed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        actions: [
          IconButton(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit task',
          ),
          IconButton(
            onPressed: _isDeleting ? null : _delete,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete task',
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: TaskColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: TaskColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 9,
                    runSpacing: 8,
                    children: [
                      TaskPill(
                        label: statusLabel(_task.status),
                        color: statusColor(_task.status),
                      ),
                      TaskPill(
                        label: '${priorityLabel(_task.priority)} priority',
                        color: priorityColor(_task.priority),
                      ),
                      if (overdue)
                        const TaskPill(
                          label: 'Overdue',
                          color: TaskColors.red,
                          icon: Icons.warning_amber_rounded,
                        ),
                    ],
                  ),
                  const SizedBox(height: 21),
                  Text(
                    _task.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _task.description?.isNotEmpty == true
                        ? _task.description!
                        : 'No description has been added.',
                    style: TextStyle(
                      color: _task.description?.isNotEmpty == true
                          ? TaskColors.muted
                          : TaskColors.muted.withValues(alpha: 0.8),
                      height: 1.6,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Divider(color: TaskColors.line),
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.calendar_month_outlined,
                    label: 'Due date',
                    value: formatDueDate(_task.dueDate),
                  ),
                  const SizedBox(height: 18),
                  _DetailRow(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Created',
                    value: _formatTimestamp(_task.createdAt),
                  ),
                  const SizedBox(height: 18),
                  _DetailRow(
                    icon: Icons.update_rounded,
                    label: 'Last updated',
                    value: _formatTimestamp(_task.updatedAt),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => runTaskAction(
                        context,
                        () async {
                          await taskStore.toggleTaskStatus(_task);
                          _replaceFromStore();
                        },
                      ),
                      icon: Icon(
                        _task.status == TaskStatus.completed
                            ? Icons.undo_rounded
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        _task.status == TaskStatus.completed
                            ? 'Reopen task'
                            : 'Mark as completed',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: TaskColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final local = dateTime.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: TaskColors.canvas,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: TaskColors.muted, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: TaskColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
