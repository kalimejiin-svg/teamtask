# Installation and Deployment

This guide covers Windows local development and an optional Serverpod Cloud deployment. It does not assume that a Cloud project already exists.

## Prerequisites

- Windows 11 and PowerShell.
- Flutter 3.44.4 or later (the repository's package constraints also require Dart 3.12.2 or later; use the Dart SDK bundled with Flutter).
- Serverpod CLI 4.2.0.
- VS Code is recommended.

For local development and tests, the project uses Serverpod's embedded PostgreSQL; no separate database installation or Docker service is needed. A separately managed PostgreSQL server must be version 16 or newer for Serverpod 4.

Check the installed tools:

```powershell
flutter --version
dart --version
serverpod version
```

If needed, install the Serverpod CLI using the Dart SDK on `PATH`:

```powershell
dart install serverpod_cli
serverpod version
```

Ensure `serverpod version` reports `4.2.0`. Avoid installing a separate Dart SDK that conflicts with the one bundled with Flutter.

## Get dependencies

From the workspace root:

```powershell
cd C:\path\to\teamtask
flutter pub get
```

Open the `teamtask` workspace root in VS Code. The root `pubspec.yaml` defines the Dart workspace containing the server, generated client, and Flutter app.

## Local passwords and configuration

Tracked YAML files under `teamtask_server/config/` define ports and database behavior. `teamtask_server/config/passwords.yaml` is local-only and intentionally ignored by Git. Keep it private; do not paste it into issues, documentation, or commits.

The server's local email-auth configuration requires password entries named `emailSecretHashPepper`, `jwtHmacSha512PrivateKey`, and `jwtRefreshTokenHashPepper`; the database uses `database`. Supply unique local values in the development section of `config/passwords.yaml` or through the corresponding `SERVERPOD_PASSWORD_<name>` environment variables. Use a securely generated value for each key. The fixed CI values are disposable test data, not secrets for development, staging, or production.

For the VS Code launch task and optional Docker Compose services, copy `teamtask_server/.env.example` to `teamtask_server/.env` and replace its placeholder values with unique local passwords. The `.env` file is ignored by Git.

Local development uses `config/development.yaml` (API `8080`, Insights `8081`, web `8082`, embedded PostgreSQL data under `.serverpod/development/pgdata`). Tests use `config/test.yaml`, ephemeral ports, and embedded PostgreSQL. Do not edit generated protocol files to change configuration.

## Run locally

In PowerShell, from the workspace root:

```powershell
cd .\teamtask_server
serverpod generate
serverpod start
```

`serverpod start` generates code as needed, starts the Serverpod stack, and launches the Flutter app configured in the server package. The app can also be started separately:

```powershell
cd ..\teamtask_flutter
flutter run -d chrome
```

The current `teamtask_flutter/assets/config.json` targets `http://localhost:8080/`. If accessing the server from another device, use a reachable computer address as the API URL; `localhost` on the device refers to the device itself.

For development email registration, Serverpod logs the verification code in the server terminal. Use that code in the app. Session restoration is handled by the Flutter auth session manager.

### Build Flutter Web for Serverpod's web server

From `teamtask_server`, run the project script:

```powershell
serverpod run flutter_build
```

It builds the Flutter Web app into `teamtask_server/web/app`. The Serverpod web server serves that build and the dynamic app configuration when the directory exists. A normal `serverpod start` development session can run the app without this release build.

## Tests

From the workspace root, check formatting without rewriting generated output:

```powershell
dart format --set-exit-if-changed .\teamtask_server .\teamtask_client .\teamtask_flutter
```

Run backend analysis and tests:

```powershell
cd .\teamtask_server
dart analyze
dart test
```

Run Flutter analysis and tests:

```powershell
cd ..\teamtask_flutter
flutter analyze
flutter test
```

The backend tests use `config/test.yaml` and embedded PostgreSQL. They do not require Docker. Test output, not this guide, is the source of truth for whether a particular run passed.

## Serverpod Cloud deployment

Cloud launch/deploy commands can create or change hosted resources. Run them only when you are ready to authenticate and deploy. No Cloud launch or deployment has been run for this documentation change, and no deployment URL is known from this checkout.

### Initial launch

1. Install/verify the Serverpod CLI and use an interactive terminal.
2. Authenticate:

   ```powershell
   serverpod cloud auth login
   ```

3. From the server package, launch and follow the CLI prompts:

   ```powershell
   cd C:\path\to\teamtask\teamtask_server
   serverpod cloud launch
   ```

   The CLI guides project creation/linking, resource setup, and initial deployment. The API/web/Insights addresses are assigned by Cloud and printed by the CLI; do not guess them. The project configuration file `scloud.yaml` is created in the server package and should be committed after reviewing it.

4. Confirm the deployment in the CLI or Cloud console, for example:

   ```powershell
   serverpod cloud status deployment show
   ```

   A successful command start is not proof that rollout completed; check the reported deployment status.

The project configures `ServerpodCloudEmailIdpConfig`, which uses console verification codes in development/test and Serverpod Cloud's email service in Cloud staging/production. Cloud also supports the configured cloud-storage providers. Review the Cloud project setup and required resources shown by the current CLI before proceeding.

### Production database and migrations

When enabled for a Cloud project, Serverpod Cloud provisions and manages PostgreSQL and supplies its connection configuration to the server. Do not commit database credentials or copy a local `passwords.yaml` to Cloud. Keep schema changes in `.spy.yaml` model sources and generated migrations:

```powershell
cd C:\path\to\teamtask\teamtask_server
serverpod generate
serverpod create-migration --tag task-change
```

Review the generated migration and definition, commit both, then deploy. Cloud applies pending migrations during deployment. Prefer a forward migration to undo a schema change rather than editing the live database manually. Back up production data and review destructive migration output before deployment.

For a non-Cloud production host, use a managed PostgreSQL 16+ database, enable TLS as required by the provider, configure production connection settings and secrets through that host's secret manager, and do not use the embedded development `dataPath`. The checked-in `production.yaml` and `staging.yaml` host values are examples, not real project addresses; replace them only with values supplied for your own host.

### Flutter production URL

When Serverpod serves the built Flutter app, `AppConfigRoute` generates `/assets/assets/config.json` from the server's configured public API address. `getServerUrl()` reads this at runtime unless the build defines `SERVER_URL`. This means the bundled local `assets/config.json` is not a production Cloud URL.

If hosting Flutter Web separately, provide the actual API URL printed by Cloud at build time:

```powershell
flutter build web --dart-define=SERVER_URL=https://<actual-api-host>/
```

Replace the placeholder with your own assigned HTTPS API address. Never commit an invented or environment-specific production URL.

### GitHub Actions deployment

The existing `.github/workflows/deploy.yml` deploys on pushes to the `deploy` branch or a manual workflow dispatch. It requires:

1. An initial Cloud launch and committed `teamtask_server/scloud.yaml`.
2. A Serverpod Cloud personal access token stored in GitHub **Settings → Secrets and variables → Actions** as `SERVERPOD_CLOUD_TOKEN`.
3. `scloud.yaml` pre-deploy hooks for generation and the Flutter build, as configured for this project.

Create a token interactively with `serverpod cloud auth create-token`, then store it directly as the GitHub secret. The token is shown only once; never put it in workflow YAML or this repository. For the official action requirements, see [Serverpod's GitHub Actions deployment guide](https://docs.serverpod.dev/cloud/guides/deploy-from-ci-with-github-actions) and [personal access token guide](https://docs.serverpod.dev/cloud/concepts/personal-access-tokens).

Before any deployment, inspect the upload set:

```powershell
serverpod cloud deploy --wet-run --show-files
```

`--wet-run` avoids deploying, but the CLI documentation notes that launch can still modify local project setup. Review output and ignored files rather than assuming secrets or build artifacts are excluded.

## Common issues

| Symptom | Check |
| --- | --- |
| `serverpod` command not found | Add Dart's global install directory to `PATH`, open a new terminal, and run `serverpod version`. |
| Missing password exception | Set the named local `SERVERPOD_PASSWORD_<name>` value or add it to the correct environment section in the ignored `config/passwords.yaml`. Never use production values locally. |
| Flutter client cannot reach API | Confirm Serverpod is running on port `8080`; inspect `assets/config.json`; for another device, replace localhost with the development machine's reachable address. |
| Login code not received in local email | In development/test, read the verification code alert/log in the Serverpod terminal. |
| Web root shows the build-instructions page | Build the web app with `serverpod run flutter_build` from `teamtask_server`, then restart the server. |
| Embedded database fails to start | Check that the configured ports are available and that the current user can write to `.serverpod/`; review Serverpod runner output. |
| Cloud CLI says project is not linked | Run `serverpod cloud launch` from `teamtask_server` and complete project linking; verify `scloud.yaml` exists before using the GitHub deploy workflow. |
| GitHub deploy cannot authenticate | Confirm the `SERVERPOD_CLOUD_TOKEN` Actions secret is set and valid; rotate/revoke expired tokens rather than putting a replacement in code. |

