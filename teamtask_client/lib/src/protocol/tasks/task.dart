/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../tasks/task_priority.dart' as _i8wm0pu0;
import '../tasks/task_status.dart' as _i18yar27;

abstract class Task
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Task._({
    this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    this.dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.userId,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Task({
    int? id,
    required String title,
    String? description,
    required _i8wm0pu0.TaskPriority priority,
    required _i18yar27.TaskStatus status,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    required _isc.UuidValue userId,
  }) = _TaskImpl;

  factory Task.fromJson(Map<String, dynamic> jsonSerialization) {
    return Task(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String?,
      priority: _i8wm0pu0.TaskPriority.fromJson(
        (jsonSerialization['priority'] as String),
      ),
      status: _i18yar27.TaskStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String? description;

  _i8wm0pu0.TaskPriority priority;

  _i18yar27.TaskStatus status;

  DateTime? dueDate;

  DateTime createdAt;

  DateTime updatedAt;

  _isc.UuidValue userId;

  /// Returns a shallow copy of this [Task]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Task copyWith({
    int? id,
    String? title,
    String? description,
    _i8wm0pu0.TaskPriority? priority,
    _i18yar27.TaskStatus? status,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? userId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Task',
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'priority': priority.toJson(),
      'status': status.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'userId': userId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Task',
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'priority': priority.toJson(),
      'status': status.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'userId': userId.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TaskImpl extends Task {
  _TaskImpl({
    int? id,
    required String title,
    String? description,
    required _i8wm0pu0.TaskPriority priority,
    required _i18yar27.TaskStatus status,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    required _isc.UuidValue userId,
  }) : super._(
         id: id,
         title: title,
         description: description,
         priority: priority,
         status: status,
         dueDate: dueDate,
         createdAt: createdAt,
         updatedAt: updatedAt,
         userId: userId,
       );

  /// Returns a shallow copy of this [Task]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Task copyWith({
    Object? id = _Undefined,
    String? title,
    Object? description = _Undefined,
    _i8wm0pu0.TaskPriority? priority,
    _i18yar27.TaskStatus? status,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? userId,
  }) {
    return Task(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description is String? ? description : this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate is _isc.UndefinedSentinel ? this.dueDate : dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }
}
