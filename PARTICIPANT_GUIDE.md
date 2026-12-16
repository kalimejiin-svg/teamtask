# Participant and Contributor Guide

Welcome to TeamTask. This guide helps a hackathon participant or contributor run the app, understand where to make changes, and validate them without changing generated Serverpod output.

## Before you start

1. Install Flutter 3.44.4+ and Serverpod CLI 4.2.0; see [INSTALLATION.md](./INSTALLATION.md).
2. Clone/open the workspace and run `flutter pub get` at the root.
3. Ensure your local ignored Serverpod passwords are configured. Never request or commit another contributor's password file.
4. Start the server with `serverpod start` from `teamtask_server`.

## Using the application

1. Open the Flutter Web app launched by the Serverpod runner.
2. Register with an email address. In development, use the verification code printed in the Serverpod terminal.
3. Sign in and confirm the dashboard loads task counts and recent tasks.
4. Create a task with a title, optional description, priority, and due date.
5. Use the task list to search by title, filter by status/priority/date, sort, open details, edit, complete, or delete.
6. Visit the calendar, profile, and settings views; try both light and dark themes and a narrow browser viewport.
7. Sign out and sign back in to check session behavior.

All task data is associated with the authenticated account. For an authorization check, use a second test account: it should not see the first account's tasks. Do not use real or sensitive data for a public demo.

## Where to make changes

- Flutter screens and app shell: `teamtask_flutter/lib/screens/`.
- Reusable UI: `teamtask_flutter/lib/widgets/`.
- Shared visual design: `teamtask_flutter/lib/design_system/`.
- Client URL and auth session initialization: `teamtask_flutter/lib/client.dart`.
- Server task model source: `teamtask_server/lib/src/tasks/task.spy.yaml`.
- Task endpoint: `teamtask_server/lib/src/tasks/task_endpoint.dart`.
- Server startup and auth/web configuration: `teamtask_server/lib/server.dart`.
- Backend integration tests: `teamtask_server/test/`.
- Flutter tests: `teamtask_flutter/test/`.

Never edit `teamtask_server/lib/src/generated/` or the generated `teamtask_client` package directly. Change the source endpoint/model, run `serverpod generate`, and create a migration for a schema change.

## Contribution workflow

1. Make a focused change and add/update tests for new behavior.
2. For a model change, update the `.spy.yaml` source, generate code, create/review a migration, and run backend tests.
3. Run formatter check, analysis, and the relevant test suite. Commands are in [INSTALLATION.md](./INSTALLATION.md#tests).
4. Check both desktop and mobile layouts for UI changes.
5. Review `git diff` to ensure no passwords, tokens, local database files, generated build outputs, or unrelated changes are included.
6. Document user-visible behavior and any setup changes.

## Demo safety

- Use a dedicated demo account and non-sensitive task data.
- In local development, email verification codes appear in the server terminal; do not project or record terminal output containing unrelated operational details.
- Do not commit a Cloud token, `config/passwords.yaml`, production database credentials, or real user data.
- A Cloud deployment is not assumed to exist. Use the actual Cloud URLs reported by the project owner or the Serverpod CLI.

## Help with common blockers

- For missing local password keys and API URL issues, see [INSTALLATION.md](./INSTALLATION.md#common-issues).
- For endpoint behavior and error codes, see [API_DOCUMENTATION.md](./API_DOCUMENTATION.md).
- For schema and migration conventions, see [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md).

