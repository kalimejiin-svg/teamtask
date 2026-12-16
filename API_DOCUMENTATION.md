# API Documentation

TeamTask uses the generated Serverpod Dart client to call server endpoints. It does not expose a separate REST API. Endpoint source is in `teamtask_server/lib/src/`; regenerate client/server protocol code with `serverpod generate` rather than editing generated files.

## Connection and authentication

The Flutter app initializes a generated `Client` with `getServerUrl()`, `FlutterConnectivityMonitor`, and `FlutterAuthSessionManager`, then calls `client.auth.initialize()` to restore a saved session. The email identity provider supports registration, sign-in, and verification through Serverpod's supported auth flow.

Every `TaskEndpoint` method requires an authenticated session. The endpoint derives `userId` from `session.authenticated.authUserId`; task methods never accept an owner ID from the client. A task that does not belong to the caller is reported as not found.

## Task model

```text
Task
  id: int
  title: String
  description: String?
  priority: TaskPriority
  status: TaskStatus
  dueDate: DateTime?
  createdAt: DateTime
  updatedAt: DateTime
  userId: UuidValue
```

Enums:

- `TaskPriority`: `low`, `medium`, `high`
- `TaskStatus`: `pending`, `inProgress`, `completed`

The server stores timestamps in UTC. `createdAt` and `updatedAt` are server-managed; clients cannot choose the owner. See [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md) for persistence details.

## Endpoint methods

All methods below are called through the generated `client.task` endpoint proxy.

| Method | Parameters | Result | Behavior |
| --- | --- | --- | --- |
| `createTask` | `title`, nullable `description`, `priority`, nullable `dueDate` | `Task` | Creates a Pending task for the authenticated user. Server sets owner and timestamps. |
| `getMyTasks` | none | `List<Task>` | Returns only the caller's tasks, newest first. |
| `getTaskById` | `taskId` | `Task` | Returns an owned task; foreign or missing IDs return `notFound`. |
| `updateTask` | `taskId`, `title`, nullable `description`, `priority`, `status`, nullable `dueDate` | `Task` | Updates an owned task and server-updates `updatedAt`; preserves original `createdAt`. |
| `deleteTask` | `taskId` | `void` | Deletes an owned task. |
| `toggleTaskStatus` | `taskId` | `Task` | Toggles Completed to Pending; any other status becomes Completed. |
| `searchTasks` | `query` | `List<Task>` | Case-insensitive substring search over title, scoped to the caller. Empty query returns the caller's task list. |
| `filterTasks` | optional `priority`, `status`, `dueDateFrom`, `dueDateTo` | `List<Task>` | Applies the supplied filters together; due-date bounds are inclusive. |
| `getTaskStatistics` | none | `TaskStatistics` | Returns per-user `total`, `pending`, `inProgress`, `completed`, and `overdue` counts. |

Search and list results are ordered by `createdAt` descending and then ID descending. Date sorting for the calendar/list UI is performed as part of the client experience; the endpoint does not accept a sort argument.

## Example calls

```dart
final task = await client.task.createTask(
  'Prepare the demo',
  'Confirm the account and task flow.',
  TaskPriority.high,
  DateTime.now().toUtc().add(const Duration(days: 1)),
);

final highPriorityPending = await client.task.filterTasks(
  priority: TaskPriority.high,
  status: TaskStatus.pending,
);

final matches = await client.task.searchTasks('demo');
final statistics = await client.task.getTaskStatistics();
```

The generated protocol handles serialization. Do not hand-construct transport payloads or call private database methods from Flutter.

## Validation and errors

The server trims titles and descriptions, converts supplied due dates to UTC, and validates:

- Title must not be blank and may contain at most 200 characters.
- Description may contain at most 5,000 characters; a blank description is stored as null.
- Search query may contain at most 200 characters.
- `dueDateFrom` must be earlier than or equal to `dueDateTo` when both are supplied.

The endpoint reports task errors with these codes:

| Code | Meaning |
| --- | --- |
| `unauthenticated` | No authenticated user is available. |
| `notFound` | The ID does not identify a task owned by this user. |
| `validation` | A supplied value failed validation. |

The Flutter app should surface network/authorization errors and clear invalid session state when Serverpod returns unauthorized. Authentication expiration is handled by Serverpod auth/session support rather than a custom REST token flow.

## Statistics semantics

- `total`: all tasks owned by the caller.
- `pending`, `inProgress`, `completed`: counts for each status.
- `overdue`: a task is not Completed, has a due date, and that date is before the server's current UTC time.

Statistics are computed from the caller's tasks and are not stored in a separate analytics table.

