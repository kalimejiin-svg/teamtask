# Architecture

## Overview

TeamTask is a Dart workspace with a Flutter Web presentation layer, a generated Serverpod client, and a Serverpod 4.2.0 server. Flutter communicates with Serverpod using the generated protocol; there is no separate REST service or third-party BaaS.

```mermaid
flowchart TB
  subgraph Browser[Browser]
    UI[Flutter screens and reusable widgets]
    State[Auth state, filters, theme, loading/error state]
    Client[Generated teamtask_client]
    UI --> State --> Client
  end

  Client -->|typed endpoint calls| Server[Serverpod API]
  AuthUI[Serverpod email auth UI/client] --> AuthEndpoints[Serverpod auth endpoints]
  AuthEndpoints --> AuthCore[Serverpod auth core and identity-provider modules]
  Server --> TaskEndpoint[TaskEndpoint]
  Server --> ProfileEndpoint[ProfileEndpoint]
  TaskEndpoint -->|session-derived owner scope| DB[(PostgreSQL)]
  AuthCore --> AuthDB[(Serverpod auth tables)]
  ProfileEndpoint --> AuthDB
  WebServer[Serverpod web server] -->|built Flutter app + runtime config| Browser
```

## Workspace responsibilities

| Package | Responsibility |
| --- | --- |
| `teamtask_server` | Serverpod startup/configuration, auth providers, task/profile endpoints, task model sources, migrations, tests, and optional Flutter Web build script. |
| `teamtask_client` | Generated Dart API models, serialization, and endpoint client. Regenerate; do not edit manually. |
| `teamtask_flutter` | App startup, client/auth initialization, splash/login/registration flow, authenticated navigation, dashboard, tasks, calendar, profile/settings, design system, and widget tests. |

The Flutter app starts from `teamtask_flutter/lib/main.dart`. Its `AppRoot` selects the unauthenticated or authenticated UI. The generated client is initialized in `teamtask_flutter/lib/client.dart` with the Serverpod auth session manager and connectivity monitor.

## Request and auth flow

1. Flutter resolves the Serverpod API URL from `SERVER_URL` if defined; otherwise it reads `assets/config.json`.
2. `FlutterAuthSessionManager` restores available credentials when the client initializes.
3. The user signs in or registers through Serverpod's existing email identity provider.
4. A task endpoint requires login and reads `session.authenticated.authUserId` on the server.
5. Every task query scopes by that authenticated ID. Task create/update requests cannot assign ownership.
6. If the client receives an unauthorized response, its auth helper clears the signed-in user and the protected UI returns to the auth flow.

## Task data flow

`TaskEndpoint` validates request fields, maps the session user to `Task.userId`, and performs database operations through the generated Serverpod ORM. `getMyTasks`, search, filters, statistics, and task-by-ID access all stay within the owner's scope. Missing and foreign-owned task IDs share the `notFound` behavior.

The dashboard fetches task statistics and recent tasks from the backend. Create, edit, delete, and completion actions call the task endpoint, then refresh visible data. Search and server-supported filters use backend results; visual sorting and calendar presentation are handled by the Flutter UI.

## Persistence

Development and tests use Serverpod's managed embedded PostgreSQL configuration. Production Cloud deployments use Serverpod Cloud's managed PostgreSQL connection configuration when the database service is enabled. Task schema changes are expressed in `.spy.yaml` models and tracked migrations. See [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md).

## Web hosting and configuration

`serverpod run flutter_build` builds the Flutter Web app into `teamtask_server/web/app`. When that directory exists, the server's web server serves the Flutter app at `/`. The API config route at `/assets/assets/config.json` derives its `apiUrl` from the Serverpod API configuration, allowing a Serverpod-hosted app to discover the correct API URL at runtime.

For a separately hosted Flutter build, use the compile-time `SERVER_URL` define with the actual API URL assigned by the target environment. Do not set or commit a made-up production URL.

## Important source boundaries

- Edit endpoint and model source files; regenerate generated protocol/client code.
- Create schema revisions through Serverpod migrations; don't hand-edit generated migrations except for data-preserving SQL changes allowed by repository guidance.
- Keep local passwords and Cloud access tokens out of source control.
- Continue using Serverpod's auth and generated client rather than introducing a duplicate REST API or another auth/database service.

