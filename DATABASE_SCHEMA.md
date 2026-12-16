# Database Schema

Serverpod owns connection setup and migrations. The task model source of truth is `teamtask_server/lib/src/tasks/task.spy.yaml`; the generated protocol and migration files are outputs of the Serverpod generator and migration workflow.

## Task table

Logical table name: `task`.

| Column | Model type | Nullable | Notes |
| --- | --- | --- | --- |
| `id` | `int` | No | Serverpod-generated primary key. |
| `title` | `String` | No | Trimmed by the endpoint; maximum 200 characters. |
| `description` | `String` | Yes | Blank values normalize to null; maximum 5,000 characters. |
| `priority` | `TaskPriority` | No | `low`, `medium`, or `high`. |
| `status` | `TaskStatus` | No | `pending`, `inProgress`, or `completed`. |
| `dueDate` | `DateTime` | Yes | Optional deadline, normalized to UTC by the endpoint. |
| `createdAt` | `DateTime` | No | Server-assigned UTC creation time; model default is `now`. |
| `updatedAt` | `DateTime` | No | Server-assigned UTC update time; model default is `now`. |
| `userId` | `UuidValue` | No | Authenticated Serverpod user ID; never accepted from task create/update requests. |

The task model declares these composite indexes:

| Index | Fields | Purpose |
| --- | --- | --- |
| `task_user_id_created_at_idx` | `userId`, `createdAt` | Supports owner-scoped task listing and chronological ordering. |
| `task_user_id_due_date_idx` | `userId`, `dueDate` | Supports owner-scoped due-date views and filtering. |

Ownership is enforced in task endpoint queries by combining the task ID with the authenticated user's ID. The model does not expose a user relationship as a client-settable field. Do not bypass these endpoint checks with direct database queries from application clients.

## Auth and derived data

Serverpod authentication modules manage their own user, identity-provider, and session records. Those schemas are owned by the installed Serverpod modules, not by TeamTask's `Task` model. Review the Serverpod auth migration/schema for the exact module tables when upgrading Serverpod.

`TaskStatistics` is a response model computed from a user's tasks; it is not a persisted table.

## Migrations

The task-management migration is registered as `20261216133716966-task-management`. Migration definitions live under `teamtask_server/migrations/`; the registry records the applied migration order. Keep the migration source and generated definition together in version control.

For a model change:

```powershell
cd C:\path\to\teamtask\teamtask_server
serverpod generate
serverpod create-migration --tag describe-change
```

Review the generated migration, definition, and migration registry before committing. Local development applies pending migrations when the Serverpod server starts. Serverpod Cloud applies pending migrations as part of deployment. Do not edit generated schema files or manually modify a production database as a substitute for a migration.

For data-preserving or destructive changes, inspect the SQL carefully and follow the repository's Serverpod migration guidance in `AGENTS.md`. Prefer reversible forward migrations for rollback scenarios.

## Environments

- Development uses embedded PostgreSQL data under `.serverpod/development/pgdata` and ports from `config/development.yaml`.
- Tests use an ephemeral embedded PostgreSQL instance and zero-selected ports from `config/test.yaml`.
- Cloud production should use its managed PostgreSQL integration and Cloud-provided environment configuration. Do not commit `config/passwords.yaml` or production database credentials.
- A self-managed production database must meet Serverpod 4's PostgreSQL 16+ requirement and should use the provider's recommended TLS and backup settings.

The checked-in staging/production YAML host values are template/example values. They are not deployed addresses or database credentials.

