import 'package:teamtask_client/teamtask_client.dart';

enum TaskSortOrder {
  dueDateAscending('Due date (earliest)'),
  createdAtDescending('Recently created'),
  dueDateDescending('Due date (latest)'),
  createdAtAscending('Oldest first');

  const TaskSortOrder(this.label);

  final String label;
}

List<Task> sortTasks(List<Task> tasks, TaskSortOrder order) {
  final sorted = List<Task>.of(tasks);
  sorted.sort((a, b) {
    final comparison = switch (order) {
      TaskSortOrder.dueDateAscending => _compareDueDates(
        a,
        b,
        descending: false,
      ),
      TaskSortOrder.dueDateDescending => _compareDueDates(
        a,
        b,
        descending: true,
      ),
      TaskSortOrder.createdAtDescending => b.createdAt.compareTo(a.createdAt),
      TaskSortOrder.createdAtAscending => a.createdAt.compareTo(b.createdAt),
    };
    if (comparison != 0) return comparison;
    return (a.id ?? 0).compareTo(b.id ?? 0);
  });
  return sorted;
}

int _compareDueDates(Task a, Task b, {required bool descending}) {
  final aDue = a.dueDate;
  final bDue = b.dueDate;
  if (aDue == null && bDue == null) return 0;
  if (aDue == null) return 1;
  if (bDue == null) return -1;
  final comparison = aDue.compareTo(bDue);
  return descending ? -comparison : comparison;
}
