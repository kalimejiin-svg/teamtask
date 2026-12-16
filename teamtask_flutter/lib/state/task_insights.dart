import 'package:teamtask_client/teamtask_client.dart';

DateTime dateOnly(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

List<Task> overdueTasks(List<Task> tasks, {required DateTime now}) {
  final localNow = now.toLocal();
  return tasks
      .where(
        (task) =>
            task.status != TaskStatus.completed &&
            task.dueDate != null &&
            task.dueDate!.toLocal().isBefore(localNow),
      )
      .toList()
    ..sort((a, b) => a.dueDate!.toLocal().compareTo(b.dueDate!.toLocal()));
}

List<Task> upcomingTasks(
  List<Task> tasks, {
  required DateTime now,
  int days = 7,
}) {
  final localNow = now.toLocal();
  final start = dateOnly(localNow);
  final end = start.add(Duration(days: days + 1));
  return tasks.where((task) {
      final dueDate = task.dueDate;
      return task.status != TaskStatus.completed &&
          dueDate != null &&
          !dueDate.toLocal().isBefore(localNow) &&
          dueDate.toLocal().isBefore(end);
    }).toList()
    ..sort((a, b) => a.dueDate!.toLocal().compareTo(b.dueDate!.toLocal()));
}

List<Task> tasksDueOn(List<Task> tasks, DateTime date) {
  final selectedDate = dateOnly(date);
  return tasks.where((task) {
      final dueDate = task.dueDate;
      return dueDate != null && dateOnly(dueDate) == selectedDate;
    }).toList()
    ..sort((a, b) => a.dueDate!.toLocal().compareTo(b.dueDate!.toLocal()));
}
