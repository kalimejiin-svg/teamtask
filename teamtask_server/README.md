# TeamTask Serverpod backend

The Serverpod 4.2 backend provides email authentication and the authenticated,
owner-scoped task API. Task model definitions are in `lib/src/tasks/`; the
`TaskEndpoint` handles creation, listing, updates, deletion, completion,
search, filtering, and statistics. The task owner is always derived from the
authenticated Serverpod session.

## Run locally

Start the server and Flutter app from the project root:

    cd teamtask
    serverpod start

The runner applies pending migrations and refreshes generated Serverpod code.
Integration tests use the embedded PostgreSQL configured in `config/test.yaml`:

    cd teamtask_server
    dart test -t integration
