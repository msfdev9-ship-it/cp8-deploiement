# R-FIL Deployment

R-FIL is a small PHP, MariaDB and Docker demonstration application.

## Prerequisites

Use Linux with Git, Docker, Docker Compose and Node.js. The operator can access the Docker daemon and a local port is free.

## Start

From the repository root, run:

```bash
./scripts/deploy.sh sit
```

Create the private environment file from `.env.example`. Do not put passwords in Git or in command output.

## Check

Run:

```bash
./scripts/check.sh sit
R_FIL_ENV=sit node --test --test-concurrency=1 tests/r-fil.test.js tests/injection.test.js
```

A 200 response alone is not enough. Check the contact, database health and injection contract.

## Stop

Stop the project without deleting data:

```bash
docker compose -p r-fil-sit --env-file r-fil/.env.sit -f r-fil/compose.yaml down
```

## Rollback

This procedure does not remove volumes or reverse a migration automatically. Keep the database volume and SQL dump, and restore only after the backup and target are identified.

## Help and limits

Read `procedure-deploiement.md`, `manifeste-deploiement.md` and `journal.md`. The application is a local training environment, not a production system.
