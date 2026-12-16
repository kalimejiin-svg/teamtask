// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../design_system/team_task_theme.dart';
import '../state/task_insights.dart';

class TaskCalendarGrid extends StatelessWidget {
  const TaskCalendarGrid({
    required this.month,
    required this.selectedDate,
    required this.tasks,
    required this.onDateSelected,
    super.key,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<Task> tasks;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final offset = firstOfMonth.weekday - DateTime.monday;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final tasksByDay = <DateTime, int>{};
    for (final task in tasks) {
      final dueDate = task.dueDate;
      if (dueDate != null) {
        final day = dateOnly(dueDate);
        tasksByDay.update(day, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    return Column(
      children: [
        Row(
          children: [
            for (final weekday in [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ])
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      weekday,
                      style: TextStyle(
                        color: TaskColors.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 42,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 44,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            final dayNumber = index - offset + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }
            final date = DateTime(month.year, month.month, dayNumber);
            final selected = dateOnly(date) == dateOnly(selectedDate);
            final count = tasksByDay[dateOnly(date)] ?? 0;
            return Semantics(
              button: true,
              label:
                  'Select ${MaterialLocalizations.of(context).formatMediumDate(date)}',
              child: InkWell(
                key: ValueKey(
                  'calendar-date-${date.year}-${date.month}-$dayNumber',
                ),
                borderRadius: BorderRadius.circular(12),
                onTap: () => onDateSelected(date),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? TaskColors.primary
                        : count > 0
                        ? TaskColors.primary.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : count > 0
                              ? TaskColors.primary
                              : TaskColors.ink,
                          fontWeight: selected || count > 0
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                      if (count > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : TaskColors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
