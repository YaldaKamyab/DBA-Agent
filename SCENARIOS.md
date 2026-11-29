# Example sessions

This repository contains a single DBA-Agent codebase and two distinct scenario sessions. **Sessions are independent** and are selected by ID.

| Scenario | Session ID | DBMS | Saved stage | Output |
|---|---|---|---|---|
| Library management | `20261113-192128-c94d` | SQLite | Stage 6 remains in progress (sample-data coverage issue) | 12-table schema and example seed |
| PawCare veterinary network | `20261128-133908-9fff` | PostgreSQL | Stage 6 complete in saved session | 69-table schema and 629 synthetic sample records |

The library example was copied unchanged from its original project, including its incomplete Stage 6 status. PawCare's saved Stage 4 design and Stage 6 sample dataset were also developed with offline assistance; their presence in a session is not evidence they were generated autonomously by the agent. The user separately reported executing PawCare's supplied schema and seed in pgAdmin 4 successfully. Business-rule enforcement has not been comprehensively verified.

## Running the included sessions

Open a terminal in the repository root (next to `dba_agent/`, `config.json`, and `sessions/`):

```powershell
py -m dba_agent list
py -m dba_agent seed 20261128-133908-9fff --status
py -m dba_agent schema 20261113-192128-c94d --status
```

Inspect the SQL in `sessions/<id>/output/schema.sql` and `seed.sql`. To start a brand-new, independent scenario, use `py -m dba_agent new`; this invokes the configured API and can incur charges. The included session data does not get reused by new sessions.

## PostgreSQL bonus (planned; not yet implemented)

The intended bonus is to execute generated `schema.sql` then `seed.sql` in an isolated, disposable PostgreSQL test database, inspect execution errors and produce verification results; if required by the rubric, feed errors through a bounded correction cycle. A PostgreSQL-only bonus can verify PawCare, but **cannot execute the SQLite library schema as PostgreSQL**. SQLite remains a second scenario demonstration, not a PostgreSQL bonus test.

Do not place database passwords or API keys in tracked files. The configured API key is read from `DBA_AGENT_API_KEY` in the current process environment.
