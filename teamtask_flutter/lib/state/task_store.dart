import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:teamtask_client/teamtask_client.dart';

import '../client.dart';

class TaskStore extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _visibleTasks = [];
  TaskStatistics? _statistics;
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';
  TaskPriority? _priority;
  TaskStatus? _status;

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Task> get visibleTasks => List.unmodifiable(_visibleTasks);
  TaskStatistics? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tasks = await runAuthenticatedRequest(
        client.auth,
        client.task.getMyTasks,
      );
      final statistics = await runAuthenticatedRequest(
        client.auth,
        client.task.getTaskStatistics,
      );
      _tasks = tasks;
      _visibleTasks = _query.isEmpty && _priority == null && _status == null
          ? tasks
          : await _loadVisibleTasks();
      _statistics = statistics;
    } catch (error) {
      _errorMessage = 'Could not load your tasks: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchAndFilter({
    String query = '',
    TaskPriority? priority,
    TaskStatus? status,
  }) async {
    _query = query.trim();
    _priority = priority;
    _status = status;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _visibleTasks = await _loadVisibleTasks();
    } catch (error) {
      _errorMessage = 'Could not filter tasks: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Task>> _loadVisibleTasks() async {
    if (_query.isEmpty) {
      if (_priority == null && _status == null) {
        return runAuthenticatedRequest(client.auth, client.task.getMyTasks);
      }
      return runAuthenticatedRequest(
        client.auth,
        () => client.task.filterTasks(priority: _priority, status: _status),
      );
    }

    final searchResults = await runAuthenticatedRequest(
      client.auth,
      () => client.task.searchTasks(_query),
    );
    if (_priority == null && _status == null) return searchResults;

    final filterResults = await runAuthenticatedRequest(
      client.auth,
      () => client.task.filterTasks(priority: _priority, status: _status),
    );
    final filteredIds = filterResults.map((task) => task.id).toSet();
    return searchResults
        .where((task) => filteredIds.contains(task.id))
        .toList();
  }

  Future<void> createTask({
    required String title,
    String? description,
    required TaskPriority priority,
    DateTime? dueDate,
  }) async {
    await runAuthenticatedRequest(
      client.auth,
      () => client.task.createTask(title, description, priority, dueDate),
    );
    await refresh();
  }

  Future<void> updateTask({
    required Task task,
    required String title,
    String? description,
    required TaskPriority priority,
    required TaskStatus status,
    DateTime? dueDate,
  }) async {
    await runAuthenticatedRequest(
      client.auth,
      () => client.task.updateTask(
        task.id!,
        title,
        description,
        priority,
        status,
        dueDate,
      ),
    );
    await refresh();
  }

  Future<void> deleteTask(Task task) async {
    await runAuthenticatedRequest(
      client.auth,
      () => client.task.deleteTask(task.id!),
    );
    await refresh();
  }

  Future<void> toggleTaskStatus(Task task) async {
    await runAuthenticatedRequest(
      client.auth,
      () => client.task.toggleTaskStatus(task.id!),
    );
    await refresh();
  }

  void clear() {
    _tasks = [];
    _visibleTasks = [];
    _statistics = null;
    _isLoading = false;
    _errorMessage = null;
    _query = '';
    _priority = null;
    _status = null;
    notifyListeners();
  }
}

final taskStore = TaskStore();
