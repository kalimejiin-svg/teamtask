/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:teamtask_client/src/protocol/tasks/task.dart' as _ikxatlop;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'tasks/task.dart' as _i253is06;
import 'tasks/task_exception.dart' as _ima0h3gh;
import 'tasks/task_priority.dart' as _ihh19m3v;
import 'tasks/task_statistics.dart' as _i8hybxe0;
import 'tasks/task_status.dart' as _i65tv1la;
export 'greetings/greeting.dart';
export 'tasks/task.dart';
export 'tasks/task_exception.dart';
export 'tasks/task_priority.dart';
export 'tasks/task_statistics.dart';
export 'tasks/task_status.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i253is06.Task>,
          _isc.getType<_ima0h3gh.TaskException>,
          _isc.getType<_ihh19m3v.TaskPriority>,
          _isc.getType<_i8hybxe0.TaskStatistics>,
          _isc.getType<_i65tv1la.TaskStatus>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i253is06.Task?>,
          _isc.getType<_ima0h3gh.TaskException?>,
          _isc.getType<_ihh19m3v.TaskPriority?>,
          _isc.getType<_i8hybxe0.TaskStatistics?>,
          _isc.getType<_i65tv1la.TaskStatus?>,
          _isc.getType<List<_ikxatlop.Task>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'Task',
          'TaskException',
          'TaskPriority',
          'TaskStatistics',
          'TaskStatus',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i253is06.Task) {
      return _i253is06.Task.fromJson(data) as T;
    }
    if (t == _ima0h3gh.TaskException) {
      return _ima0h3gh.TaskException.fromJson(data) as T;
    }
    if (t == _ihh19m3v.TaskPriority) {
      return _ihh19m3v.TaskPriority.fromJson(data) as T;
    }
    if (t == _i8hybxe0.TaskStatistics) {
      return _i8hybxe0.TaskStatistics.fromJson(data) as T;
    }
    if (t == _i65tv1la.TaskStatus) {
      return _i65tv1la.TaskStatus.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i253is06.Task?>()) {
      return (data != null ? _i253is06.Task.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ima0h3gh.TaskException?>()) {
      return (data != null ? _ima0h3gh.TaskException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihh19m3v.TaskPriority?>()) {
      return (data != null ? _ihh19m3v.TaskPriority.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8hybxe0.TaskStatistics?>()) {
      return (data != null ? _i8hybxe0.TaskStatistics.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i65tv1la.TaskStatus?>()) {
      return (data != null ? _i65tv1la.TaskStatus.fromJson(data) : null) as T;
    }
    if (t == List<_ikxatlop.Task>) {
      return (data as List).map((e) => deserialize<_ikxatlop.Task>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _i253is06.Task => 'Task',
      _ima0h3gh.TaskException => 'TaskException',
      _ihh19m3v.TaskPriority => 'TaskPriority',
      _i8hybxe0.TaskStatistics => 'TaskStatistics',
      _i65tv1la.TaskStatus => 'TaskStatus',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('teamtask.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i253is06.Task():
        return 'Task';
      case _ima0h3gh.TaskException():
        return 'TaskException';
      case _ihh19m3v.TaskPriority():
        return 'TaskPriority';
      case _i8hybxe0.TaskStatistics():
        return 'TaskStatistics';
      case _i65tv1la.TaskStatus():
        return 'TaskStatus';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Task') {
      return deserialize<_i253is06.Task>(data['data']);
    }
    if (dataClassName == 'TaskException') {
      return deserialize<_ima0h3gh.TaskException>(data['data']);
    }
    if (dataClassName == 'TaskPriority') {
      return deserialize<_ihh19m3v.TaskPriority>(data['data']);
    }
    if (dataClassName == 'TaskStatistics') {
      return deserialize<_i8hybxe0.TaskStatistics>(data['data']);
    }
    if (dataClassName == 'TaskStatus') {
      return deserialize<_i65tv1la.TaskStatus>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('teamtask', this);
    _iacc.Protocol().registerHostProtocol('teamtask', this);
  }

  @override
  String getModuleName() => 'teamtask';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
