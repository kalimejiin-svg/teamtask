# Hackathon Demo Guide

This runbook demonstrates the real Flutter-to-Serverpod flow. It does not depend on sample task responses or assume a hosted deployment.

## Before the demo

- Confirm Flutter and Serverpod versions and dependencies using [INSTALLATION.md](./INSTALLATION.md).
- Choose either a local environment or a Cloud deployment whose status and URLs have been verified by the operator.
- For local mode, run the app with `serverpod start` from `teamtask_server`; confirm the API starts and the Flutter app opens.
- Prepare a dedicated demo email account and use only non-sensitive sample task details.
- For local registration, keep the Serverpod terminal available to read the verification code.
- Test browser sizes before presenting: a desktop width and a narrow mobile width.
- If using Cloud, sign in beforehand and verify the actual deployment status and API URL; do not rely on an unverified URL in slides.

## Suggested five-minute presentation

### 1. Introduce the product (30 seconds)

Explain that TeamTask is a Flutter Web app with a Serverpod 4.2 backend, PostgreSQL persistence, and authenticated, per-user task data.

### 2. Register or sign in (45 seconds)

Use the demo account. If registering locally, retrieve the verification code from the development server terminal. Point out that auth/session handling uses Serverpod rather than a mock login.

### 3. Show the dashboard (45 seconds)

Highlight total, pending, in-progress, completed, and overdue counts; completion progress; recent work; and priority overview. Explain that these values come from the backend.

### 4. Create and manage a task (90 seconds)

Create a task with a clear title, description, priority, and due date. Then:

- Find it in the task list.
- Search by part of its title.
- Apply a status or priority filter.
- Edit the task and change its due date or priority.
- Toggle completion and show the refreshed dashboard count.

### 5. Show productivity views (45 seconds)

Open the calendar/upcoming deadline view, then show profile/settings and switch the theme. Resize to a mobile-width viewport to show responsive navigation.

### 6. Close with data ownership (25 seconds)

Explain that the authenticated session determines `userId`; there is no client-supplied owner field. If time allows, sign into a second test account and show that the first account's tasks are not visible.

## Optional technical walkthrough

Show the typed generated client call, then its corresponding Serverpod endpoint and model source:

- API calls: [API_DOCUMENTATION.md](./API_DOCUMENTATION.md)
- Ownership and validation: `teamtask_server/lib/src/tasks/task_endpoint.dart`
- Source schema and migration lifecycle: [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md)
- Client/auth initialization and runtime URL behavior: [ARCHITECTURE.md](./ARCHITECTURE.md)

Avoid modifying source files or generating migrations during a live presentation.

## Recovery plan

| Issue | Demo-safe response |
| --- | --- |
| Registration code is not visible | Check the local Serverpod terminal; in development, codes are logged there. |
| App cannot reach the server | Confirm the server is running and verify the API address used by the app. Switch to the local setup if the Cloud URL is unverified. |
| Dashboard does not refresh | Reload the view or app once; if the request still fails, report the issue rather than claiming success. |
| No task data exists | Create one or two tasks live using the demo account. |
| Cloud deployment is unhealthy | Do not claim it is live; use a verified local run or present the architecture without pretending to demonstrate a live service. |

## After the demo

Sign out of the demo account. Remove any temporary user data according to the event's data-retention expectations. Never add demo credentials, verification codes, or tokens to source control or presentation material.

