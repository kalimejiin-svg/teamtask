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

abstract class TaskStatistics
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TaskStatistics._({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.overdue,
  });

  factory TaskStatistics({
    required int total,
    required int pending,
    required int inProgress,
    required int completed,
    required int overdue,
  }) = _TaskStatisticsImpl;

  factory TaskStatistics.fromJson(Map<String, dynamic> jsonSerialization) {
    return TaskStatistics(
      total: jsonSerialization['total'] as int,
      pending: jsonSerialization['pending'] as int,
      inProgress: jsonSerialization['inProgress'] as int,
      completed: jsonSerialization['completed'] as int,
      overdue: jsonSerialization['overdue'] as int,
    );
  }

  int total;

  int pending;

  int inProgress;

  int completed;

  int overdue;

  /// Returns a shallow copy of this [TaskStatistics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TaskStatistics copyWith({
    int? total,
    int? pending,
    int? inProgress,
    int? completed,
    int? overdue,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TaskStatistics',
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'completed': completed,
      'overdue': overdue,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TaskStatistics',
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'completed': completed,
      'overdue': overdue,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TaskStatisticsImpl extends TaskStatistics {
  _TaskStatisticsImpl({
    required int total,
    required int pending,
    required int inProgress,
    required int completed,
    required int overdue,
  }) : super._(
         total: total,
         pending: pending,
         inProgress: inProgress,
         completed: completed,
         overdue: overdue,
       );

  /// Returns a shallow copy of this [TaskStatistics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TaskStatistics copyWith({
    int? total,
    int? pending,
    int? inProgress,
    int? completed,
    int? overdue,
  }) {
    return TaskStatistics(
      total: total ?? this.total,
      pending: pending ?? this.pending,
      inProgress: inProgress ?? this.inProgress,
      completed: completed ?? this.completed,
      overdue: overdue ?? this.overdue,
    );
  }
}
