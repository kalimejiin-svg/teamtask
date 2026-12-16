// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import 'task_presentation.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
    super.key,
  });

  final Task task;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        task.status != TaskStatus.completed;

    return Material(
      color: TaskColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TaskColors.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onToggle,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, right: 12),
                  child: Icon(
                    task.status == TaskStatus.completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: task.status == TaskStatus.completed
                        ? TaskColors.green
                        : TaskColors.muted.withValues(alpha: 0.6),
                    size: 22,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration: task.status == TaskStatus.completed
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.status == TaskStatus.completed
                            ? TaskColors.muted
                            : TaskColors.ink,
                      ),
                    ),
                    if (task.description?.isNotEmpty == true) ...[
                      const SizedBox(height: 5),
                      Text(
                        task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: TaskColors.muted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        TaskPill(
                          label: priorityLabel(task.priority),
                          color: priorityColor(task.priority),
                        ),
                        TaskPill(
                          label: statusLabel(task.status),
                          color: statusColor(task.status),
                        ),
                        TaskPill(
                          label: isOverdue
                              ? 'Overdue · ${formatDueDate(task.dueDate)}'
                              : formatDueDate(task.dueDate),
                          color: isOverdue ? TaskColors.red : TaskColors.muted,
                          icon: Icons.schedule_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Task actions',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: TaskColors.muted,
                ),
                onSelected: (action) {
                  if (action == 'edit') onEdit();
                  if (action == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit task'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.delete_outline_rounded),
                      title: Text('Delete task'),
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
