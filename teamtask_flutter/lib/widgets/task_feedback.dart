// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../state/task_store.dart';

Future<void> runTaskAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task action failed: $error')),
    );
  }
}

Future<void> confirmDeleteTask(BuildContext context, Task task) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete this task?'),
      content: Text('"${task.title}" will be permanently removed.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD95D66),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete task'),
        ),
      ],
    ),
  );
  if (shouldDelete == true && context.mounted) {
    await runTaskAction(context, () => taskStore.deleteTask(task));
  }
}
