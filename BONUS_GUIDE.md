# DBA-Agent PostgreSQL SQL-Execution Bonus

## What is implemented

- **A new command**: `py -m dba_agent verify-sql SESSION_ID`.
- **Stage 6 integration**: `py -m dba_agent seed SESSION_ID --verify` (automatically verifies after a successful or already-complete seed, without regenerating it or using an LLM).
- **Optional config-based Stage 6 integration**: add `"bonus": {"auto_verify": true, "max_repairs": 1}` to `config.json` to run the bonus following any successful `seed` command. The default is off so original Stage 1–6 behavior is unchanged.
- **Verification**: executes schema and seed in PostgreSQL; checks number of tables and row counts against the approved design and generated seed; checks all constraints actually enforced by PostgreSQL during insertion; writes JSON and Markdown PASS/FAIL reports.
- **Corrections**: one built-in, narrowly scoped local syntax correction (a trailing comma in a `CREATE TABLE` definition), then a full retry in a *new* transaction; an optional targeted **AI repair** can propose a one-statement replacement for other execution failures. `--max-repairs 0..3` caps retries; default is 1.
- **Opt-in changes**: original `schema.sql`, `seed.sql`, approved design and saved stage history remain untouched by default. Corrected proposed scripts appear under `output/bonus/`; `--apply` updates Stage 6 files and hashes only **after** PostgreSQL accepts the corrected SQL, with backups of the old files. **An AI correction can be semantically wrong despite passing SQL execution; inspect it.**

The bonus does **not** automatically solve conceptual/logical design problems or guarantee business-rule completeness. It is designed for PostgreSQL only. The original SQLite library session remains available unchanged.

## Safety rules

1. The program **REFUSES** to run unless PostgreSQL says the connected database is *exactly* `dba_agent_sandbox`.
2. The program **REFUSES** PostgreSQL superuser credentials. You must use a new, non-superuser sandbox login.
3. It creates a temporary working schema within a single transaction; after verification, **ROLLBACK removes the schema, tables and rows**. Successful test data do not persist.
4. It restricts statements to those used by DBA-Agent's deterministic SQL output. Do not use this as a general-purpose SQL runner; don't run adversarial SQL or use a privileged account.
5. No model call is made for normal verification or local fixes. Only `--ai-repair` may call an API and incur a charge.
6. The files in `sessions/` and Stage 1–6 methods are preserved; no need to repeat the two included scenarios.

## One-time setup on your Windows laptop

You already have PostgreSQL and pgAdmin 4. We need a **new empty database**, not `pawcare_test` or your regular `postgres` database.

### A. Create an isolated restricted login using pgAdmin 4

1. Open **pgAdmin 4** and connect to your existing local PostgreSQL server as your usual administrator.
2. Under the server, right-click **Login/Group Roles** → **Create** → **Login/Group Role**.
3. On **General**, enter `dba_agent_tester` as Name.
4. On **Definition**, set a *new strong password* (save it privately).
5. On **Privileges**, set **Can login? Yes** and **Superuser? No**. Leave create roles, create databases, replication, and bypass RLS at No.
6. Save.
7. Right-click **Databases** → **Create** → **Database**. Name it `dba_agent_sandbox`. Set **Owner** to `dba_agent_tester`. Save.
8. Do not use `pawcare_test` for the bonus. The code verifies the exact database name and non-superuser role.

### B. Install the PostgreSQL Python driver

Open PowerShell inside the extracted `DBA_Agent` folder (same folder as `config.json`):

```powershell
py -m pip install "psycopg[binary]"
```

Check that Windows is using the same Python installation for `pip` and `py -m dba_agent`.

### C. Put the sandbox password in this PowerShell session (not in files)

Copy the complete block. When asked, type the **new sandbox user password**, NOT the pgAdmin master password:

```powershell
$secret = Read-Host "Password for dba_agent_tester" -AsSecureString
$plain = (New-Object System.Net.NetworkCredential("", $secret)).Password
$encoded = [Uri]::EscapeDataString($plain)
$env:DBA_AGENT_PG_DSN = "postgresql://dba_agent_tester:$encoded@127.0.0.1:5432/dba_agent_sandbox"
Remove-Variable secret, plain, encoded
Write-Host "Sandbox connection configured for this PowerShell window."
```

If your PostgreSQL uses a non-default port, change `5432` to your port. Don't paste the connection string into chats, screenshots, or GitHub.

## Run the bonus on the existing PawCare session (no API charge)

From the extracted `DBA_Agent` folder, in the same PowerShell window:

```powershell
py -m dba_agent list
py -m dba_agent seed 20261128-133908-9fff --status
py -m dba_agent verify-sql 20261128-133908-9fff
```

- If `PostgreSQL bonus: PASS` appears, it executed and verified the SQL in a rollback-only sandbox.
- If `PostgreSQL bonus: FAIL` appears, read the error and report. **Don't run seed again**; no AI generation is needed.
- Reports will be at `sessions\20261128-133908-9fff\output\bonus\bonus-verification.md` and `.json`.
- The original SQL is unchanged. For a deliberate, verified correction apply with `py -m dba_agent verify-sql 20261128-133908-9fff --apply`. This is optional, only applies if an actual correction was needed and verification passed.

Or run the same check as part of Stage 6 without regenerating seed:

```powershell
py -m dba_agent seed 20261128-133908-9fff --verify
```

This is a bonus check, not a paid AI request. `--force` and `--regenerate` are **not** needed.

## Run a new scenario with the bonus in front of your TA

The original six stages have not been replaced:

```powershell
py -m dba_agent new
# answer the intake, interview, and select DBMS as before
py -m dba_agent resume SESSION_ID
py -m dba_agent review SESSION_ID
py -m dba_agent approve SESSION_ID
py -m dba_agent schema SESSION_ID
py -m dba_agent seed SESSION_ID --verify
```

The prompts and confirmations during Stages 1–4 still happen normally. Use the actual session ID printed by `new`. After Stage 6B, `--verify` performs PostgreSQL verification automatically. A new scenario's AI generation (Stages 1–4 and seed proposals) may still incur API charges or fail; the bonus cannot guarantee their success.

Alternatively, set `"bonus": {"auto_verify": true, "max_repairs": 1}` in the existing `config.json`. After that, the ordinary `seed SESSION_ID` command will automatically perform the bonus for PostgreSQL, provided `DBA_AGENT_PG_DSN` is set. No other stage is changed.

### Optional correction commands

```powershell
# Bounded local repairs only; no API call
py -m dba_agent verify-sql SESSION_ID --max-repairs 2

# AI repair: ONLY if you explicitly consent to a paid model call and set an API key
py -m dba_agent verify-sql SESSION_ID --ai-repair --max-repairs 1

# Apply successfully validated fixes with backups and synchronized Stage 6 checksums
py -m dba_agent verify-sql SESSION_ID --apply
```

AI repairs are **not enabled by default** and can cost money. Only one failed SQL statement is proposed for replacement at a time; every candidate is retested from a clean transaction. If PostgreSQL refuses it, the bonus reports FAIL, not PASS. Corrected SQL is never silently written into original Stage 6 artifacts.

## How to run regression tests before submission

```powershell
py -m unittest discover -s tests -q
py -m dba_agent list
py -m dba_agent seed 20261128-133908-9fff --status
```

You should see both `20261113-192128-c94d` (library SQLite) and `20261128-133908-9fff` (PawCare PostgreSQL). The library session's saved Stage 6 is incomplete from its historical coverage check; we have not silently changed that history. The PostgreSQL bonus is only run for PawCare and later PostgreSQL sessions.

## Limitations and academic integrity

The bonus verifies SQL execution, table presence, row counts, and constraints actually enforced by the emitted schema. It does not prove missing database rules are implemented, replace security testing, or validate query-performance requirements. The preserved PawCare design/seed include offline-assisted artifacts from earlier work; they are examples of testable output, **not evidence that the AI automatically completed that entire scenario**.

## Optional 30-second TA demonstration: automatic correction

Once the sandbox is configured, run:

```powershell
py -m dba_agent bonus-demo
```

This demonstration intentionally creates an invalid `CREATE TABLE` statement (an extra comma), shows PostgreSQL rejecting it, corrects that one statement locally and verifies the corrected version in a new rollback-only transaction. It writes `bonus_reports/demo-report.json`, touches no scenario, and needs no LLM. A passing demo demonstrates the *mechanism*, not that all invalid SQL can be repaired.
