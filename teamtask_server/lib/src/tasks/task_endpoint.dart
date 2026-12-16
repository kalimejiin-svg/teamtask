import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

class TaskEndpoint extends Endpoint {
  static const _maxTitleLength = 200;
  static const _maxDescriptionLength = 5000;
  static const _maxSearchLength = 200;

  @override
  bool get requireLogin => true;

  Future<Task> createTask(
    Session session,
    String title,
    String? description,
    TaskPriority priority,
    DateTime? dueDate,
  ) async {
    final userId = _userId(session);
    final now = DateTime.now().toUtc();
    final task = Task(
      title: _validateTitle(title),
      description: _validateDescription(description),
      priority: priority,
      status: TaskStatus.pending,
      dueDate: dueDate?.toUtc(),
      createdAt: now,
      updatedAt: now,
      userId: userId,
    );

    return Task.db.insertRow(session, task);
  }

  Future<List<Task>> getMyTasks(Session session) {
    final userId = _userId(session);
    return Task.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  Future<Task> getTaskById(Session session, int taskId) async {
    final userId = _userId(session);
    return _findOwnedTask(session, taskId, userId);
  }

  Future<Task> updateTask(
    Session session,
    int taskId,
    String title,
    String? description,
    TaskPriority priority,
    TaskStatus status,
    DateTime? dueDate,
  ) async {
    final userId = _userId(session);
    final existing = await _findOwnedTask(session, taskId, userId);
    final updated = Task(
      id: existing.id,
      title: _validateTitle(title),
      description: _validateDescription(description),
      priority: priority,
      status: status,
      dueDate: dueDate?.toUtc(),
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      userId: userId,
    );

    return Task.db.updateRow(session, updated);
  }

  Future<void> deleteTask(Session session, int taskId) async {
    final userId = _userId(session);
    final task = await _findOwnedTask(session, taskId, userId);
    await Task.db.deleteRow(session, task);
  }

  Future<Task> toggleTaskStatus(Session session, int taskId) async {
    final userId = _userId(session);
    final existing = await _findOwnedTask(session, taskId, userId);
    final updated = Task(
      id: existing.id,
      title: existing.title,
      description: existing.description,
      priority: existing.priority,
      status: existing.status == TaskStatus.completed
          ? TaskStatus.pending
          : TaskStatus.completed,
      dueDate: existing.dueDate,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      userId: userId,
    );

    return Task.db.updateRow(session, updated);
  }

  Future<List<Task>> searchTasks(Session session, String query) async {
    final userId = _userId(session);
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return getMyTasks(session);
    }
    if (normalizedQuery.length > _maxSearchLength) {
      _throwValidation(
        'Search query must be at most $_maxSearchLength characters.',
      );
    }

    final pattern = '%$normalizedQuery%';
    return Task.db.find(
      session,
      where: (t) => t.userId.equals(userId) & t.title.ilike(pattern),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  Future<List<Task>> filterTasks(
    Session session, {
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDateFrom,
    DateTime? dueDateTo,
  }) async {
    final userId = _userId(session);
    final from = dueDateFrom?.toUtc();
    final to = dueDateTo?.toUtc();
    if (from != null && to != null && from.isAfter(to)) {
      _throwValidation(
        'dueDateFrom must be earlier than or equal to dueDateTo.',
      );
    }

    return Task.db.find(
      session,
      where: (t) {
        var condition = t.userId.equals(userId);
        if (priority != null) {
          condition = condition & t.priority.equals(priority);
        }
        if (status != null) {
          condition = condition & t.status.equals(status);
        }
        if (from != null) {
          condition = condition & (t.dueDate >= from);
        }
        if (to != null) {
          condition = condition & (t.dueDate <= to);
        }
        return condition;
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  Future<TaskStatistics> getTaskStatistics(Session session) async {
    final tasks = await getMyTasks(session);
    final now = DateTime.now().toUtc();
    final completed = tasks
        .where((task) => task.status == TaskStatus.completed)
        .length;

    return TaskStatistics(
      total: tasks.length,
      pending: tasks.where((task) => task.status == TaskStatus.pending).length,
      inProgress: tasks
          .where((task) => task.status == TaskStatus.inProgress)
          .length,
      completed: completed,
      overdue: tasks
          .where(
            (task) =>
                task.status != TaskStatus.completed &&
                task.dueDate != null &&
                task.dueDate!.isBefore(now),
          )
          .length,
    );
  }

  UuidValue _userId(Session session) {
    final userId = session.authenticated?.authUserId;
    if (userId == null) {
      throw TaskException(
        code: 'unauthenticated',
        message: 'Authentication is required to access tasks.',
      );
    }
    return userId;
  }

  Future<Task> _findOwnedTask(
    Session session,
    int taskId,
    UuidValue userId,
  ) async {
    final task = await Task.db.findFirstRow(
      session,
      where: (t) => t.id.equals(taskId) & t.userId.equals(userId),
    );
    if (task == null) {
      throw TaskException(
        code: 'notFound',
        message: 'Task was not found.',
      );
    }
    return task;
  }

  String _validateTitle(String title) {
    final normalized = title.trim();
    if (normalized.isEmpty) {
      _throwValidation('Title must not be empty.');
    }
    if (normalized.length > _maxTitleLength) {
      _throwValidation('Title must be at most $_maxTitleLength characters.');
    }
    return normalized;
  }

  String? _validateDescription(String? description) {
    final normalized = description?.trim();
    if (normalized != null && normalized.length > _maxDescriptionLength) {
      _throwValidation(
        'Description must be at most $_maxDescriptionLength characters.',
      );
    }
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  Never _throwValidation(String message) {
    throw TaskException(code: 'validation', message: message);
  }
}
