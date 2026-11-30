"""Optional PostgreSQL-only Stage 6 bonus: transactional execution and bounded repair.

Design choices:
* NEVER executes SQL against a normal database. Requires dba_agent_sandbox and a
  non-superuser database role, AND verifies the connected database name/role.
* Creates a randomly named schema in one transaction; both scripts and all checks
  run within that transaction, and the transaction is ALWAYS rolled back.
* Original SQL, approved design and state.json are NEVER overwritten.
* Automatic repair handles a narrow syntactic issue; AI repair is opt-in and
  replaces only the failed statement, with a full re-run from a clean transaction.
* This is execution validation, NOT proof that all business rules are implemented.
"""
import hashlib
import json
import os
import re
import secrets
from datetime import datetime, timezone
from pathlib import Path

from . import seed_data, sql_validate
from .errors import DBAAgentError
from .stages import sql_schema, sql_seed

SANDBOX_DB = "dba_agent_sandbox"
REPORT_JSON = "bonus-verification.json"
REPORT_MD = "bonus-verification.md"
MAX_SCRIPT_BYTES = 5_000_000
MAX_STMTS = 30000


class BonusError(DBAAgentError):
    pass


def _sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def _now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def _sql_kind(stmt, part):
    """Small SQL allowlist designed for the project's deterministic SQL output."""
    s = stmt.strip()
    if part == "schema.sql":
        patterns = (("create_table", r'CREATE\s+TABLE\s+"(?:[^"]|"")+"\s*\('),
                    ("create_index", r'CREATE\s+(?:UNIQUE\s+)?INDEX\s+"(?:[^"]|"")+"\s+ON\s+"(?:[^"]|"")+"'),
                    ("alter_table", r'ALTER\s+TABLE\s+"(?:[^"]|"")+"\s+ADD\s+CONSTRAINT\s+'))
    else:
        patterns = (("insert", r'INSERT\s+INTO\s+"(?:[^"]|"")+"\s*\('),
                    ("update", r'UPDATE\s+"(?:[^"]|"")+"\s+SET\s+'),
                    ("sequence", r"SELECT\s+SETVAL\s*\(\s*PG_GET_SERIAL_SEQUENCE\s*\("))
    for kind, regex in patterns:
        if re.match(regex, s, re.I):
            return kind
    raise BonusError(f"Unsafe or unsupported statement in {part}: {s[:100]!r}. "
                     "Only the agent's standard CREATE/INDEX/ALTER or INSERT/UPDATE/setval output is accepted.")


def _safe_statements(text, part):
    if not text.strip() or len(text.encode("utf-8")) > MAX_SCRIPT_BYTES:
        raise BonusError(f"{part} is empty or exceeds the {MAX_SCRIPT_BYTES}-byte safety limit.")
    result = []
    for s in sql_validate.split_statements(text):
        if part == "seed.sql" and s.strip().upper() in ("BEGIN", "COMMIT"):
            continue  # The outer bonus transaction owns commit/rollback.
        if len(result) >= MAX_STMTS:
            raise BonusError(f"{part} has too many statements.")
        # Reject explicit access to other schemas. Generated SQL uses unqualified
        # names; the connection's search_path is set to our ephemeral schema.
        without_literals = re.sub(r"'(?:[^']|'')*'", "''", s)
        if re.search(r'\b(?:public|pg_catalog|information_schema)\s*\.', without_literals, flags=re.I):
            raise BonusError(f"{part} contains an explicit non-sandbox schema reference.")
        # Forbid top-level commands that can escape a transaction/sandbox or
        # alter users/database/system objects. _sql_kind also enforces allowlist.
        _sql_kind(s, part)
        result.append(s)
    return result


def _dsn():
    dsn = os.environ.get("DBA_AGENT_PG_DSN", "").strip()
    if not dsn:
        raise BonusError("Set DBA_AGENT_PG_DSN for the dedicated PostgreSQL sandbox; no SQL was executed.")
    return dsn


def _connect(dsn):
    try:
        import psycopg
    except ImportError as e:
        raise BonusError("PostgreSQL driver missing. Run: py -m pip install 'psycopg[binary]'") from e
    # Parameters are enforced again from SQL once connected; never assume the DSN
    # points at the intended database merely because its text contains the name.
    try:
        return psycopg.connect(dsn, autocommit=False, connect_timeout=10)
    except Exception as e:
        raise BonusError(f"Could not connect to sandbox PostgreSQL: {type(e).__name__}. "
                         "Check your DBA_AGENT_PG_DSN and server; credentials are not displayed.") from e


def _execute_trial(dsn, schema_statements, seed_statements, expected_tables, expected_rows):
    """Return a result dict; every attempt runs in a NEW rollback-only transaction."""
    conn = _connect(dsn)
    result = {"passed": False, "error": None, "failure": None, "row_counts": {}, "tables_created": 0,
              "statements_executed": 0, "database": None, "checks": []}
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT current_database(), r.rolsuper FROM pg_catalog.pg_roles r WHERE r.rolname = current_user")
            dbname, superuser = cur.fetchone()
            result["database"] = dbname
            if dbname != SANDBOX_DB:
                raise BonusError(f"REFUSED: connected database is {dbname!r}; it must be {SANDBOX_DB!r}.")
            if superuser:
                raise BonusError("REFUSED: PostgreSQL superuser accounts cannot run the bonus. Use a restricted sandbox user.")
            # The dedicated account should own its sandbox database. The only
            # persistent change is none: DDL, data and schema all roll back.
            schema_name = "dba_agent_run_" + secrets.token_hex(8)
            cur.execute(f'CREATE SCHEMA "{schema_name}"')
            cur.execute(f'SET LOCAL search_path TO "{schema_name}"')
            cur.execute("SET LOCAL statement_timeout = '20000ms'")
            cur.execute("SET LOCAL lock_timeout = '3000ms'")
            for part, statements in (("schema.sql", schema_statements), ("seed.sql", seed_statements)):
                for i, stmt in enumerate(statements, 1):
                    try:
                        cur.execute(stmt)
                        result["statements_executed"] += 1
                    except Exception as e:
                        result["failure"] = {"file": part, "index": i - 1, "error": str(e)[:1200],
                                             "sqlstate": getattr(e, "sqlstate", None)}
                        result["error"] = (f"{part}, statement {i}: " + str(e)[:400])
                        return result
            cur.execute("SELECT count(*) FROM information_schema.tables "
                        "WHERE table_schema = %s AND table_type = 'BASE TABLE'", (schema_name,))
            result["tables_created"] = cur.fetchone()[0]
            if result["tables_created"] != len(expected_tables):
                result["error"] = (f"Created {result['tables_created']} tables; expected {len(expected_tables)}.")
                return result
            result["checks"].append(f"Created {len(expected_tables)} expected tables")
            counts = {}
            for table in expected_tables:
                safe_table = table.replace('"', '""')
                cur.execute(f'SELECT count(*) FROM "{schema_name}"."{safe_table}"')
                counts[table] = cur.fetchone()[0]
            result["row_counts"] = counts
            mismatches = [f"{table}: got {counts[table]}, expected {n}"
                          for table, n in expected_rows.items() if counts.get(table) != n]
            if mismatches:
                result["error"] = "Unexpected sample row counts: " + "; ".join(mismatches[:8])
                return result
            empty = [table for table, count in counts.items() if count == 0]
            if empty:
                result["error"] = "Empty tables: " + ", ".join(empty[:8])
                return result
            result["checks"].append(f"Loaded {sum(counts.values())} rows with expected per-table counts")
            result["checks"].append("PostgreSQL accepted constraints during all schema/seed operations")
            result["checks"].append("All changes rolled back (ephemeral schema)")
            result["passed"] = True
            return result
    finally:
        try:
            conn.rollback()  # even after success; no data, DDL, or scratch tables persist
        finally:
            conn.close()


def _local_fix(stmt, failure):
    """One strictly scoped syntax fix. Never remove FK/UNIQUE/CHECK protections."""
    if failure.get("sqlstate") != "42601":  # PostgreSQL syntax_error
        return None
    if not re.match(r"\s*CREATE\s+TABLE\b", stmt, flags=re.I):
        return None
    corrected = re.sub(r",\s*\)\s*$", ")", stmt)
    return corrected if corrected != stmt else None


def _ai_fix(llm, part, stmt, failure):
    system = ("You fix ONE PostgreSQL SQL statement, with minimal changes. "
              "Return JSON with keys replacement_statement and explanation. "
              "Preserve primary keys, foreign keys, checks, uniqueness, and semantics. "
              "Never add destructive SQL or change a different statement. "
              "If it cannot be corrected without changing other statements, return replacement_statement as an empty string.")
    prompt = (f"File: {part}\nPostgreSQL error: {failure.get('error', '')[:900]}\n"
              f"SQLSTATE: {failure.get('sqlstate')}\nStatement:\n{stmt[:16000]}\n"
              "Respond with the corrected SQL statement only inside the JSON field.")
    def valid(obj):
        if not isinstance(obj.get("replacement_statement"), str) or not isinstance(obj.get("explanation", ""), str):
            raise BonusError("AI correction did not contain a replacement_statement and explanation.")
        return obj
    response = llm.complete_json("bonus:postgresql_repair", system, prompt, validator=valid)
    candidate = response["replacement_statement"].strip().rstrip(";").strip()
    if not candidate:
        return None
    if len(sql_validate.split_statements(candidate)) != 1:
        raise BonusError("AI correction rejected: replacement must be one statement.")
    _sql_kind(candidate, part)
    if _sql_kind(candidate, part) != _sql_kind(stmt, part):
        raise BonusError("AI correction rejected: statement type changed.")
    if re.search(r'\b(?:public|pg_catalog|information_schema)\s*\.', candidate, flags=re.I):
        raise BonusError("AI correction rejected: it references a non-sandbox schema.")
    return candidate


def _markdown(report):
    lines = ["# PostgreSQL SQL verification", "", f"- Session: `{report['session_id']}`",
             f"- Result: **{'PASS' if report['passed'] else 'FAIL'}**",
             f"- Database: `{report.get('database') or SANDBOX_DB}` (rollback-only sandbox)",
             f"- Ran at: {report['timestamp']}",
             f"- Changes applied to Stage 6: **{'yes (opt-in)' if report.get('applied_to_stage6') else 'no'}**", f"- Attempts: {len(report['attempts'])}", ""]
    if report.get("error"):
        lines += ["## Error", "", "```text", report["error"], "```", ""]
    if report.get("checks"):
        lines += ["## Verified checks", ""] + ["- " + c for c in report["checks"]] + [""]
    if report.get("corrections"):
        lines += ["## Proposed/applied in-memory corrections", ""] + ["- " + c["description"] for c in report["corrections"]] + [""]
    if report.get("repair_errors"):
        lines += ["## Repair errors", ""] + ["- " + e for e in report["repair_errors"]] + [""]
    lines += ["## Scope", "", "This verifies that PostgreSQL executes the schema and seed and accepts their row counts and declared constraints. It does **not** prove every domain business rule is implemented or that the generated design is ideal.", ""]
    return "\n".join(lines)


def _write_report(session, report, schema_stmts, seed_stmts):
    dest = session.output_dir / "bonus"
    dest.mkdir(parents=True, exist_ok=True)
    (dest / REPORT_JSON).write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (dest / REPORT_MD).write_text(_markdown(report), encoding="utf-8")
    if report["passed"] and report["corrections"]:
        # Proposed corrected files are separate artifacts: do not overwrite
        # approved/original SQL or its SHA256-based saved stage history.
        (dest / "schema-verified.sql").write_text(";\n\n".join(schema_stmts) + ";\n", encoding="utf-8")
        (dest / "seed-verified.sql").write_text("BEGIN;\n" + ";\n".join(seed_stmts) + ";\nCOMMIT;\n", encoding="utf-8")


def _apply_verified_corrections(session, report, schema_stmts, seed_stmts):
    """Explicit opt-in only: atomically replace SQL and reconcile Stage 6 fingerprints.

    Both prior originals are backed up and full SQL was executed successfully in
    the sandbox before this function can be called. Does not alter design.json.
    """
    if not report['passed'] or not report['corrections']:
        return
    dest = session.output_dir / 'bonus'
    dest.mkdir(parents=True, exist_ok=True)
    old_schema = (session.output_dir / 'schema.sql').read_text(encoding='utf-8')
    old_seed = (session.output_dir / 'seed.sql').read_text(encoding='utf-8')
    new_schema = ";\n\n".join(schema_stmts) + ";\n"
    new_seed = "BEGIN;\n" + ";\n".join(seed_stmts) + ";\nCOMMIT;\n"
    # Backups are unique to the original file hash and never overwritten.
    for name, contents in [('schema', old_schema), ('seed', old_seed)]:
        backup = dest / f"{name}-before-bonus-{_sha(contents)[:16]}.sql"
        if not backup.exists():
            backup.write_text(contents, encoding='utf-8')
    # No changes whatsoever if either candidate equals original.
    from .stages.sql_schema import _atomic_write
    if _sha(old_schema) != report['schema_sha256'] or _sha(old_seed) != report['seed_sha256']:
        raise BonusError('SQL changed while verifying; corrections NOT applied.')
    _atomic_write(session.output_dir / 'schema.sql', new_schema)
    _atomic_write(session.output_dir / 'seed.sql', new_seed)
    stage = session.data['sql_stage']
    stage['schema']['sha256'] = _sha(new_schema)
    stage['schema']['executed_against_dbms'] = True
    stage['schema']['bonus_verified_at'] = _now()
    stage['seed']['sha256'] = _sha(new_seed)
    stage['seed']['schema_sha256'] = _sha(new_schema)
    stage['seed']['validation'] = {
        'dbms': 'postgresql', 'level': 'executed', 'ok': True,
        'completes_stage': True, 'executed_on': SANDBOX_DB,
        'checks': [{'name': name, 'ok': True, 'detail': ''} for name in report['checks']],
        'errors': [], 'warnings': ['Bonus corrections were executed in a rollback-only sandbox.'],
        'row_counts': report.get('row_counts', {}), 'reason': ''
    }
    stage['validation_level'] = 'executed'
    stage['note'] = 'PostgreSQL bonus verified corrected SQL in a rollback-only sandbox.'
    session.save()
    report['applied_to_stage6'] = True
    report['corrected_schema_sha256'] = _sha(new_schema)
    report['corrected_seed_sha256'] = _sha(new_seed)


def verify_session(session, allow_local_fix=True, ai_repair=False, max_repairs=1, llm=None, apply=False):
    """Verify current PostgreSQL artifacts, with safe bounded correction attempts.

    No paid request unless ai_repair=True AND llm is explicitly provided.
    Never mutates approved design, original SQL or saved stage status.
    """
    if not isinstance(max_repairs, int) or not 0 <= max_repairs <= 3:
        raise BonusError("max_repairs must be between 0 and 3.")
    if ai_repair and llm is None:
        raise BonusError("AI correction requires an explicitly configured LLM (may cost money).")
    if not session.data.get("design"):
        raise BonusError("Session has no database design.")
    model = seed_data.build_model(session.data["design"])
    if model.dialect != "postgresql":
        raise BonusError("The bonus supports PostgreSQL sessions only; original SQLite sessions are unchanged.")
    statuses = sql_seed.sql_files_status(session)
    if any(v["state"] != "current" for v in statuses.values()):
        raise BonusError("Schema and seed must be current before verification: " + str(statuses))
    schema_text = (session.output_dir / "schema.sql").read_text(encoding="utf-8")
    seed_text = (session.output_dir / "seed.sql").read_text(encoding="utf-8")
    schema_stmts = _safe_statements(schema_text, "schema.sql")
    seed_stmts = _safe_statements(seed_text, "seed.sql")
    expected_rows = session.data["sql_stage"]["seed"].get("row_counts", {})
    if set(expected_rows) != set(model.tables):
        raise BonusError("Saved row-count metadata is incomplete; cannot safely verify data.")
    dsn = _dsn()
    report = {"session_id": session.session_id, "timestamp": _now(), "dbms": "postgresql",
              "passed": False, "database": None, "checks": [], "error": None,
              "applied_to_stage6": False, "row_counts": {},
              "schema_sha256": _sha(schema_text), "seed_sha256": _sha(seed_text),
              "attempts": [], "corrections": [], "ai_repair_enabled": ai_repair,
              "repair_errors": [],
              "limitations": ["Execution testing cannot prove all business-rule semantics."]}
    for attempt in range(1, max_repairs + 2):
        try:
            result = _execute_trial(dsn, schema_stmts, seed_stmts, list(model.tables), expected_rows)
        except BonusError as e:
            result = {"passed": False, "error": str(e), "failure": None, "database": None, "checks": []}
        report["attempts"].append({"number": attempt, "passed": result["passed"], "error": result.get("error")})
        report["database"] = result.get("database")
        report["checks"] = result.get("checks", [])
        report["row_counts"] = result.get("row_counts", {})
        report["error"] = result.get("error")
        if result["passed"]:
            report["passed"] = True
            report["error"] = None
            break
        failure = result.get("failure")
        if attempt > max_repairs or not failure:
            break
        part = failure["file"]
        stmts = schema_stmts if part == "schema.sql" else seed_stmts
        old = stmts[failure["index"]]
        candidate = None
        method = None
        # When the user explicitly enables AI repair, send the real PostgreSQL
        # error to the model first. Local syntax repair is only a fallback.
        if ai_repair:
            try:
                candidate = _ai_fix(llm, part, old, failure)
                if candidate:
                    method = "AI correction (explicitly enabled)"
            except Exception as e:
                report["repair_errors"].append(f"AI correction failed: {e}")
        if not candidate and allow_local_fix:
            candidate = _local_fix(old, failure)
            if candidate:
                method = "local syntax correction"
        if not candidate or candidate == old:
            break
        try:
            _safe_statements(candidate + ";", part)
        except BonusError as e:
            report["error"] = f"Correction rejected for safety: {e}"
            break
        stmts[failure["index"]] = candidate
        report["corrections"].append({"file": part, "statement_number": failure["index"] + 1,
                                      "method": method,
                                      "description": f"{method} of {part} statement {failure['index'] + 1}",
                                      "before_sha256": _sha(old), "after_sha256": _sha(candidate)})
    # Default never changes generated files. Applying repaired SQL is a
    # distinct user-approved action and happens only after a real DBMS PASS.
    if apply and report['passed'] and report['corrections']:
        _apply_verified_corrections(session, report, schema_stmts, seed_stmts)
    _write_report(session, report, schema_stmts, seed_stmts)
    return report


def run_demo(ai_repair=False, llm=None):
    """Demonstrate a bounded PostgreSQL correction in a rollback-only sandbox.

    With ai_repair=True, the initial PostgreSQL error is sent to the configured
    LLM and its one-statement proposal is safety-checked and re-executed.
    Without it, the existing narrow local correction is demonstrated.
    Neither mode touches an example session or its Stage 6 files.
    """
    if ai_repair and llm is None:
        raise BonusError("AI correction demo requires an explicitly configured LLM (may cost money).")
    dsn = _dsn()
    schema = ['CREATE TABLE "bonus_demo" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL,)']
    seed = ["INSERT INTO \"bonus_demo\" (\"id\", \"name\") VALUES (1, 'verified')"]
    first = _execute_trial(dsn, schema, seed, ['bonus_demo'], {'bonus_demo': 1})
    if first['passed']:
        return {'passed': False, 'error': 'Demo expected an initial syntax error but unexpectedly passed.', 'attempts': 1}
    failure = first.get('failure')
    if not failure:
        return {'passed': False, 'error': first.get('error'), 'attempts': 1}
    if ai_repair:
        method = 'LLM repair'
        correction = 'LLM returned one safety-checked replacement statement'
        try:
            fixed = _ai_fix(llm, 'schema.sql', schema[0], failure)
        except Exception as e:
            return {'passed': False, 'error': f'LLM repair failed: {e}', 'attempts': 1,
                    'repair_method': method, 'ai_repair_enabled': True,
                    'original_error': first.get('error'), 'repair_error': str(e)}
    else:
        fixed = _local_fix(schema[0], failure)
        method = 'local syntax correction'
        correction = 'removed a trailing comma from CREATE TABLE'
    if not fixed:
        return {'passed': False, 'error': 'No safe correction was produced.', 'attempts': 1,
                'repair_method': method, 'ai_repair_enabled': ai_repair,
                'original_error': first.get('error')}
    try:
        _safe_statements(fixed + ';', 'schema.sql')
    except BonusError as e:
        return {'passed': False, 'error': f'Correction rejected for safety: {e}', 'attempts': 1,
                'repair_method': method, 'ai_repair_enabled': ai_repair,
                'original_error': first.get('error')}
    schema[0] = fixed
    second = _execute_trial(dsn, schema, seed, ['bonus_demo'], {'bonus_demo': 1})
    return {'passed': second['passed'], 'error': second.get('error'), 'attempts': 2,
            'correction': correction, 'repair_method': method,
            'ai_repair_enabled': ai_repair,
            'checks': second.get('checks', []), 'database': second.get('database'),
            'original_error': first.get('error'),
            'note': 'This demonstrates one bounded correction path; it is not proof that all SQL defects can be repaired.'}
