# TeamTask – Mini Task Management App

TeamTask is a responsive Flutter task manager backed by Serverpod 4.2.0 and PostgreSQL. It demonstrates email-based authentication, owner-scoped task operations, dashboard analytics, and a generated Serverpod client. The initial target is Flutter Web.

> **Deployment status:** This checkout does not include a linked Serverpod Cloud project or a verified production URL. Follow [Cloud deployment](./INSTALLATION.md#serverpod-cloud-deployment) to create and deploy a project; use only the URLs printed by the Serverpod Cloud CLI.

## Features

- Register, sign in, restore an authentication session, and sign out using Serverpod's email identity provider.
- Create, view, edit, delete, and complete personal tasks.
- Set Low, Medium, or High priority and an optional due date.
- Search by title, filter by status, priority, and due-date range, and sort task views.
- See dashboard counts, completion progress, overdue work, upcoming deadlines, recent tasks, and priority summaries.
- Browse tasks in list and calendar views, edit a profile, and switch between light and dark themes.
- Use a responsive interface with desktop and mobile navigation.

Task endpoints require an authenticated session. The server derives the owner from that session; clients do not choose a task's `userId`.

## Technology

| Area | Technology |
| --- | --- |
| Client | Flutter Web, Dart |
| Server | Serverpod 4.2.0 |
| Authentication | `serverpod_auth_idp` email identity provider and Serverpod auth core |
| Database | PostgreSQL; Serverpod's embedded PostgreSQL for local development and tests |
| API | Generated `teamtask_client` calling Serverpod endpoints directly |

The package constraints require Dart 3.12.2 or newer and Flutter 3.44.4 or newer. The original development environment uses Flutter 3.50.3 / Dart 3.14.3.

## Project layout

```text
teamtask/
├── teamtask_server/       # Serverpod server, task endpoints, migrations, config
├── teamtask_client/       # Generated Serverpod client and protocol
└── teamtask_flutter/      # Flutter Web app
```

Serverpod-generated code is maintained by `serverpod generate`; edit the endpoint and `.spy.yaml` source files instead of generated output.

## Architecture

```mermaid
flowchart LR
  Browser[Flutter Web] -->|generated Serverpod client| API[Serverpod API]
  Browser -->|Serverpod auth client| Auth[Email identity provider]
  API --> Task[TaskEndpoint]
  API --> Profile[ProfileEndpoint]
  Task -->|owner-scoped reads and writes| DB[(PostgreSQL)]
  Auth --> AuthDB[(Serverpod auth tables)]
  Profile --> AuthDB
  API -->|serves built app and runtime config| Browser
```

The Flutter app initializes its generated client in `teamtask_flutter/lib/client.dart`. When the built web app is served by Serverpod, `/assets/assets/config.json` is generated from the server's public API configuration. The local `teamtask_flutter/assets/config.json` points to localhost for development.

## Get started

See [INSTALLATION.md](./INSTALLATION.md) for Windows prerequisites, dependency installation, local startup, tests, and Cloud deployment. A quick local run is:

```powershell
# From the repository root
flutter pub get
cd .\teamtask_server
serverpod start
```

The Serverpod runner starts the development server and its configured Flutter app. In development, email verification codes are logged to the server terminal.

## Documentation

- [Windows installation and local development](./INSTALLATION.md)
- [Serverpod API reference](./API_DOCUMENTATION.md)
- [Database schema and migrations](./DATABASE_SCHEMA.md)
- [Architecture and data flow](./ARCHITECTURE.md)
- [Participant / contributor guide](./PARTICIPANT_GUIDE.md)
- [Hackathon demo runbook](./DEMO_GUIDE.md)

## Testing

Run the Serverpod tests from `teamtask_server` and Flutter tests from `teamtask_flutter`; exact commands and scope are in [INSTALLATION.md](./INSTALLATION.md#tests). GitHub Actions also defines test, formatting, analysis, and an optional Cloud deployment workflow. The test workflow uses disposable non-production values for database and auth configuration.

## Publishing checklist

- Keep `teamtask_server/config/passwords.yaml` and all real credentials out of Git. The server package ignores its local password file; never copy CI test values into a real environment.
- Do not commit generated Cloud credentials or tokens. The GitHub deployment workflow expects a repository Actions secret named `SERVERPOD_CLOUD_TOKEN`.
- Link a Cloud project and commit its non-secret `teamtask_server/scloud.yaml` only after creating the project.
- Review the Cloud upload file list (`serverpod cloud deploy --wet-run --show-files`) before deployment.
- Never replace an example host with a guessed URL; obtain actual API and web addresses from the Cloud CLI after launch.

