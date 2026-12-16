# TeamTask Flutter app

TeamTask is a responsive Flutter app for managing personal tasks. It includes
Serverpod-backed email login and registration, a task dashboard, search and
filters, task details and editing, profile, and settings screens.

## Run locally

Start the Serverpod stack from the project root:

    serverpod start

The runner launches the Flutter app configured in `teamtask_server/pubspec.yaml`.
For direct Flutter development, run from this directory:

    flutter run -d chrome

The app reads the API URL from `assets/config.json`; override it with the
`SERVER_URL` Dart define when connecting to another server.
