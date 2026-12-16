// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import '../state/task_insights.dart';
import '../state/task_store.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/section_heading.dart';
import '../widgets/task_calendar.dart';
import '../widgets/task_card.dart';
import '../widgets/task_feedback.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    required this.onOpenTask,
    required this.onEditTask,
    super.key,
  });

  final ValueChanged<Task> onOpenTask;
  final ValueChanged<Task> onEditTask;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final today = dateOnly(DateTime.now());
    _month = DateTime(today.year, today.month);
    _selectedDate = today;
  }

  void _changeMonth(int offset) {
    setState(() {
      final nextMonth = DateTime(_month.year, _month.month + offset);
      final daysInMonth = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      final selectedDay = _selectedDate.day > daysInMonth
          ? daysInMonth
          : _selectedDate.day;
      _month = nextMonth;
      _selectedDate = DateTime(nextMonth.year, nextMonth.month, selectedDay);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: taskStore,
      builder: (context, _) {
        final tasks = taskStore.tasks;
        final selectedTasks = tasksDueOn(tasks, _selectedDate);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 16, 30, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(
                    title: 'Calendar',
                    subtitle: 'Plan around the deadlines on your schedule.',
                  ),
                  if (taskStore.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(
                      message: taskStore.errorMessage!,
                      onRetry: taskStore.refresh,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: TaskColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: TaskColors.line),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Previous month',
                              onPressed: () => _changeMonth(-1),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Expanded(
                              child: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatMonthYear(_month),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Next month',
                              onPressed: () => _changeMonth(1),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TaskCalendarGrid(
                          month: _month,
                          selectedDate: _selectedDate,
                          tasks: tasks,
                          onDateSelected: (date) {
                            setState(() => _selectedDate = dateOnly(date));
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  SectionHeading(
                    title: MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(_selectedDate),
                    subtitle: selectedTasks.isEmpty
                        ? 'No tasks are due on this day.'
                        : '${selectedTasks.length} ${selectedTasks.length == 1 ? 'task' : 'tasks'} due',
                  ),
                  const SizedBox(height: 13),
                  if (taskStore.isLoading && tasks.isEmpty)
                    const SizedBox(height: 220, child: LoadingPanel())
                  else if (selectedTasks.isEmpty)
                    const SizedBox(
                      height: 190,
                      child: EmptyPanel(
                        title: 'Nothing due this day',
                        message: 'Choose another date to review its deadlines.',
                      ),
                    )
                  else
                    ...selectedTasks.map(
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
              ),
            ),
          ),
        );
      },
    );
  }
}
