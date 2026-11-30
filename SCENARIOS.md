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

## PostgreSQL bonus (implemented)

The PostgreSQL-only bonus connects to the dedicated `dba_agent_sandbox` database using a non-superuser account, executes the saved PawCare `schema.sql` and `seed.sql` in a temporary schema, checks all 69 expected tables and 629 expected rows, writes JSON/Markdown evidence, and rolls the transaction back. The saved verification report is in `sessions/20261128-133908-9fff/output/bonus/`.

When `--ai-repair` is explicitly enabled, a real PostgreSQL statement error is sent to the configured LLM first. Its one-statement proposal is safety-checked and the complete scripts are retried in a fresh transaction; the local trailing-comma repair is only a fallback. The loop is bounded (0–3 repairs), and each database attempt and LLM call is logged. The new controlled live demonstration is `py -m dba_agent bonus-demo --ai-repair`; it does not modify either saved session. This live LLM demonstration still needs to be run with the owner's API key. The earlier `bonus-demo` without the flag is local-only and is not LLM evidence.

A PostgreSQL-only bonus can verify PawCare, but **cannot execute the SQLite library schema as PostgreSQL**. SQLite remains a second scenario demonstration, not a PostgreSQL bonus test. The library session is preserved with its original incomplete Stage 6 status.

Do not place database passwords or API keys in tracked files. The configured API key is read from `DBA_AGENT_API_KEY` in the current process environment.
