import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import '../state/task_store.dart';
import '../state/task_sort.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/section_heading.dart';
import '../widgets/task_card.dart';
import '../widgets/task_feedback.dart';

class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({
    required this.onCreateTask,
    required this.onOpenTask,
    required this.onEditTask,
    super.key,
  });

  final VoidCallback onCreateTask;
  final ValueChanged<Task> onOpenTask;
  final ValueChanged<Task> onEditTask;

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  TaskStatus? _status;
  TaskPriority? _priority;
  TaskSortOrder _sortOrder = TaskSortOrder.createdAtDescending;

  @override
  void initState() {
    super.initState();
    taskStore.searchAndFilter();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    taskStore.searchAndFilter(
      query: _searchController.text,
      priority: _priority,
      status: _status,
    );
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 280),
      _applyFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: taskStore,
      builder: (context, _) {
        final tasks = sortTasks(taskStore.visibleTasks, _sortOrder);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 16, 30, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeading(
                    title: 'Your tasks',
                    subtitle: 'Keep the important things moving.',
                    actionLabel: 'Create task',
                    onAction: widget.onCreateTask,
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search tasks by title',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _applyFilters();
                              },
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: TaskColors.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: TaskColors.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: TaskColors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: TaskColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  _FilterGroup<TaskStatus?>(
                    label: 'Status',
                    value: _status,
                    options: const [
                      (null, 'All'),
                      (TaskStatus.pending, 'Pending'),
                      (TaskStatus.inProgress, 'In progress'),
                      (TaskStatus.completed, 'Completed'),
                    ],
                    onChanged: (value) {
                      setState(() => _status = value);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 11),
                  _FilterGroup<TaskPriority?>(
                    label: 'Priority',
                    value: _priority,
                    options: const [
                      (null, 'All'),
                      (TaskPriority.high, 'High'),
                      (TaskPriority.medium, 'Medium'),
                      (TaskPriority.low, 'Low'),
                    ],
                    onChanged: (value) {
                      setState(() => _priority = value);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Sort by',
                        style: TextStyle(
                          color: TaskColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: TaskColors.surface,
                          border: Border.all(color: TaskColors.line),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<TaskSortOrder>(
                            value: _sortOrder,
                            isExpanded: true,
                            items: [
                              for (final order in TaskSortOrder.values)
                                DropdownMenuItem(
                                  value: order,
                                  child: Text(order.label),
                                ),
                            ],
                            onChanged: (order) {
                              if (order != null) {
                                setState(() => _sortOrder = order);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (taskStore.errorMessage != null) ...[
                    ErrorBanner(
                      message: taskStore.errorMessage!,
                      onRetry: _applyFilters,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (taskStore.isLoading && tasks.isEmpty)
                    const SizedBox(height: 260, child: LoadingPanel())
                  else if (tasks.isEmpty)
                    SizedBox(
                      height: 300,
                      child: EmptyPanel(
                        title: _hasFilters
                            ? 'No matching tasks'
                            : 'No tasks yet',
                        message: _hasFilters
                            ? 'Try another search or clear a filter to see more.'
                            : 'Add a task to turn your next idea into progress.',
                        actionLabel: _hasFilters ? null : 'Create a task',
                        onAction: _hasFilters ? null : widget.onCreateTask,
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Text(
                          '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}',
                          style: TextStyle(
                            color: TaskColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (taskStore.isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    ...tasks.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TaskCard(
                          task: task,
                          onOpen: () => widget.onOpenTask(task),
                          onEdit: () => widget.onEditTask(task),
                          onDelete: () => confirmDeleteTask(context, task),
                          onToggle: () => runTaskAction(
                            context,
                            () => taskStore.toggleTaskStatus(task),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _status != null ||
      _priority != null;
}

class _FilterGroup<T> extends StatelessWidget {
  const _FilterGroup({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: TextStyle(
              color: TaskColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final (option, text) in options)
          ChoiceChip(
            label: Text(text),
            selected: option == value,
            onSelected: (_) => onChanged(option),
            showCheckmark: false,
            side: BorderSide(
              color: option == value ? TaskColors.primary : TaskColors.line,
            ),
            selectedColor: const Color(0xFFEAECFF),
            backgroundColor: TaskColors.surface,
            labelStyle: TextStyle(
              color: option == value
                  ? TaskColors.primaryDark
                  : TaskColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
