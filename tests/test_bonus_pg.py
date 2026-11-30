"""PostgreSQL bonus tests: safe statement parsing, sandbox behavior and CLI integration.

These tests use fake database cursors; a real-server integration demonstration is
performed separately by the user on their dedicated PostgreSQL sandbox.
"""
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from dba_agent import bonus_pg
from dba_agent.cli import build_parser
from dba_agent.state import Session


class FakeCursor:
    def __init__(self, conn):
        self.conn = conn
        self.result = None

    def __enter__(self):
        return self

    def __exit__(self, *args):
        return False

    def execute(self, sql, params=None):
        self.conn.queries.append((sql, params))
        q = sql.upper()
        if "CURRENT_DATABASE()" in q:
            self.result = (self.conn.dbname, self.conn.superuser)
        elif "INFORMATION_SCHEMA.TABLES" in q:
            self.result = (self.conn.table_count,)
        elif q.startswith('SELECT COUNT(*) FROM "DBA_AGENT_RUN_'):
            name = sql.split('"')[-2]
            self.result = (self.conn.rows[name],)
        else:
            self.result = None

    def fetchone(self):
        return self.result


class FakeConnection:
    def __init__(self, dbname="dba_agent_sandbox", superuser=False, rows=None):
        self.dbname = dbname
        self.superuser = superuser
        self.table_count = len(rows or {"pets": 2})
        self.rows = rows or {"pets": 2}
        self.queries = []
        self.rolled_back = False
        self.closed = False

    def cursor(self):
        return FakeCursor(self)

    def rollback(self):
        self.rolled_back = True

    def close(self):
        self.closed = True


class BonusTests(unittest.TestCase):
    def test_parse_current_pawcare_sql(self):
        root = Path(__file__).resolve().parents[1] / 'sessions' / '20261128-133908-9fff' / 'output'
        if root.is_dir():
            self.assertEqual(len(bonus_pg._safe_statements((root / 'schema.sql').read_text(), 'schema.sql')), 194)
            self.assertEqual(len(bonus_pg._safe_statements((root / 'seed.sql').read_text(), 'seed.sql')), 698)

    def test_prohibit_destructive_sql(self):
        for bad in ['DROP TABLE "pets";', 'CREATE EXTENSION pgcrypto;',
                    'GRANT ALL ON DATABASE x TO PUBLIC;', 'SET ROLE postgres;',
                    'CREATE TABLE public.x (id int);']:
            with self.assertRaises(bonus_pg.BonusError, msg=bad):
                bonus_pg._safe_statements(bad, 'schema.sql')

    def test_seed_transactions_ignored_and_inserts_kept(self):
        sql = 'BEGIN; INSERT INTO "pets" ("id") VALUES (1); COMMIT;'
        self.assertEqual(len(bonus_pg._safe_statements(sql, 'seed.sql')), 1)

    def test_local_repair_only_known_syntax_error(self):
        stmt = 'CREATE TABLE "pets" ("id" INT,)'
        self.assertEqual(bonus_pg._local_fix(stmt, {'sqlstate': '42601'}),
                         'CREATE TABLE "pets" ("id" INT)')
        self.assertIsNone(bonus_pg._local_fix(stmt, {'sqlstate': '23505'}))
        self.assertIsNone(bonus_pg._local_fix('DROP TABLE x', {'sqlstate': '42601'}))

    def test_sandbox_rollback_on_success(self):
        conn = FakeConnection(rows={'pets': 2})
        with patch.object(bonus_pg, '_connect', return_value=conn):
            r = bonus_pg._execute_trial('dummy', ['CREATE TABLE "pets" (id INT)'],
                                        ['INSERT INTO "pets" VALUES (1)'], ['pets'], {'pets': 2})
        self.assertTrue(r['passed'])
        self.assertTrue(conn.rolled_back)
        self.assertTrue(conn.closed)
        self.assertTrue(any('CREATE SCHEMA' in q for q, _ in conn.queries))

    def test_refuse_superuser(self):
        conn = FakeConnection(superuser=True)
        with patch.object(bonus_pg, '_connect', return_value=conn):
            with self.assertRaisesRegex(bonus_pg.BonusError, 'superuser'):
                bonus_pg._execute_trial('dummy', [], [], ['pets'], {'pets': 2})
        self.assertTrue(conn.rolled_back)
        self.assertTrue(conn.closed)

    def test_refuse_other_database(self):
        conn = FakeConnection(dbname='pawcare_test')
        with patch.object(bonus_pg, '_connect', return_value=conn):
            with self.assertRaisesRegex(bonus_pg.BonusError, 'REFUSED'):
                bonus_pg._execute_trial('dummy', [], [], ['pets'], {'pets': 2})
        self.assertTrue(conn.rolled_back)

    def test_failure_and_rollback(self):
        conn = FakeConnection(rows={'pets': 2})
        conn.table_count = 0
        with patch.object(bonus_pg, '_connect', return_value=conn):
            r = bonus_pg._execute_trial('dummy', ['CREATE TABLE "pets" (id INT)'],
                                        ['INSERT INTO "pets" VALUES (1)'], ['pets'], {'pets': 2})
        self.assertFalse(r['passed'])
        self.assertTrue(conn.rolled_back)

    def test_reports_and_original_files_unchanged(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            (root / 'output').mkdir()
            (root / 'output' / 'schema.sql').write_text('CREATE TABLE "pets" (id INT);')
            (root / 'output' / 'seed.sql').write_text('INSERT INTO "pets" VALUES (1);')
            session = Session(root, {'session_id': 'sample'})
            report = {'session_id': 'sample', 'timestamp': '2026', 'passed': True,
                      'database': 'dba_agent_sandbox', 'checks': ['ok'], 'error': None,
                      'attempts': [{'number': 1}], 'corrections': []}
            bonus_pg._write_report(session, report, [], [])
            self.assertTrue((root / 'output' / 'bonus' / 'bonus-verification.md').exists())
            self.assertEqual((root / 'output' / 'schema.sql').read_text(), 'CREATE TABLE "pets" (id INT);')
            self.assertEqual((root / 'output' / 'seed.sql').read_text(), 'INSERT INTO "pets" VALUES (1);')

    def test_cli_both_commands_and_default_flags(self):
        parser = build_parser()
        a = parser.parse_args(['verify-sql', 'session-1'])
        self.assertFalse(a.ai_repair)
        self.assertEqual(a.max_repairs, 1)
        b = parser.parse_args(['seed', 'session-1', '--verify'])
        self.assertTrue(b.verify)
        c = parser.parse_args(['bonus-demo', '--ai-repair'])
        self.assertTrue(c.ai_repair)


if __name__ == '__main__':
    unittest.main()

# Explicit regression: a successful optional correction updates only the copied
# sample session's two generated files, retains back-ups and makes Stage 6 hashes
# match again. No paid API call or PostgreSQL server is used in this test.
class ApplyAndSessionTests(unittest.TestCase):
    def test_apply_preserves_stage6_integrity(self):
        from shutil import copytree
        from dba_agent.state import load_session
        from dba_agent.stages.sql_seed import sql_files_status
        with tempfile.TemporaryDirectory() as d:
            source = Path(__file__).resolve().parents[1] / 'sessions' / '20261128-133908-9fff'
            target = Path(d) / 'p'
            copytree(source, target)
            session = load_session(Path(d), 'p')
            initial_schema = (target / 'output' / 'schema.sql').read_text()
            initial_seed = (target / 'output' / 'seed.sql').read_text()
            self.assertEqual(sql_files_status(session)['seed']['state'], 'current')
            fail = {'passed': False, 'error': 'syntax error',
                    'database': 'dba_agent_sandbox', 'checks': [],
                    'failure': {'file':'schema.sql', 'index':0, 'sqlstate':'42601', 'error':'syntax error'}}
            pass_ = {'passed': True, 'error': None, 'database': 'dba_agent_sandbox',
                     'checks': ['all tables verified'], 'row_counts': session.data['sql_stage']['seed']['row_counts'],
                     'failure': None}
            with patch.dict(os.environ, {'DBA_AGENT_PG_DSN': 'test-only'}), \
                 patch.object(bonus_pg, '_execute_trial', side_effect=[fail, pass_]) as trial, \
                 patch.object(bonus_pg, '_local_fix', side_effect=lambda s, failure: s + '\n'):
                report = bonus_pg.verify_session(session, apply=True)
            self.assertTrue(report['passed'])
            self.assertTrue(report['applied_to_stage6'])
            self.assertEqual(trial.call_count, 2)
            self.assertEqual(sql_files_status(session)['seed']['state'], 'current')
            backup = target / 'output' / 'bonus'
            self.assertTrue(list(backup.glob('schema-before-bonus-*.sql')))
            self.assertTrue(list(backup.glob('seed-before-bonus-*.sql')))
            self.assertIn(initial_schema[:100], (backup / next(p.name for p in backup.glob('schema-before-bonus-*.sql'))).read_text())
            self.assertEqual(initial_seed, (backup / next(p.name for p in backup.glob('seed-before-bonus-*.sql'))).read_text())
            self.assertTrue((backup / 'bonus-verification.md').is_file())

class DemoTests(unittest.TestCase):
    def test_demo_repairs_one_local_error(self):
        err = {'passed': False, 'error': 'syntax error',
               'failure': {'file': 'schema.sql', 'index': 0, 'sqlstate': '42601', 'error':'syntax error'}}
        ok = {'passed': True, 'error': None, 'checks': ['verified'], 'database':'dba_agent_sandbox'}
        with patch.dict(os.environ, {'DBA_AGENT_PG_DSN':'test'}), \
             patch.object(bonus_pg, '_execute_trial', side_effect=[err,ok]) as trial:
            rep = bonus_pg.run_demo()
        self.assertTrue(rep['passed'])
        self.assertEqual(trial.call_count, 2)
        self.assertNotIn(',)', trial.call_args_list[1].args[1][0])


class LLMRepairTests(unittest.TestCase):
    class FakeLLM:
        def __init__(self, replacement):
            self.replacement = replacement
            self.calls = []

        def complete_json(self, stage, system, prompt, validator=None):
            self.calls.append((stage, prompt))
            response = {
                'replacement_statement': self.replacement,
                'explanation': 'Removed the invalid trailing comma.',
            }
            return validator(response) if validator else response

    def test_ai_demo_sends_postgres_error_to_llm_and_retries(self):
        err = {'passed': False, 'error': 'syntax error',
               'failure': {'file': 'schema.sql', 'index': 0, 'sqlstate': '42601', 'error': 'syntax error'}}
        ok = {'passed': True, 'error': None, 'checks': ['verified'], 'database': 'dba_agent_sandbox'}
        fixed = 'CREATE TABLE "bonus_demo" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL)'
        llm = self.FakeLLM(fixed)
        with patch.dict(os.environ, {'DBA_AGENT_PG_DSN': 'test'}), \
             patch.object(bonus_pg, '_execute_trial', side_effect=[err, ok]) as trial:
            report = bonus_pg.run_demo(ai_repair=True, llm=llm)
        self.assertTrue(report['passed'])
        self.assertEqual(report['repair_method'], 'LLM repair')
        self.assertTrue(report['ai_repair_enabled'])
        self.assertEqual(trial.call_count, 2)
        self.assertEqual(len(llm.calls), 1)
        self.assertEqual(llm.calls[0][0], 'bonus:postgresql_repair')
        self.assertIn('syntax error', llm.calls[0][1])

    def test_ai_demo_records_model_failure_after_real_database_error(self):
        from dba_agent.errors import LLMError
        err = {'passed': False, 'error': 'syntax error',
               'failure': {'file': 'schema.sql', 'index': 0, 'sqlstate': '42601', 'error': 'syntax error'}}

        class BrokenLLM:
            def complete_json(self, *args, **kwargs):
                raise LLMError('provider unavailable', retryable=False)

        with patch.dict(os.environ, {'DBA_AGENT_PG_DSN': 'test'}), \
             patch.object(bonus_pg, '_execute_trial', return_value=err) as trial:
            report = bonus_pg.run_demo(ai_repair=True, llm=BrokenLLM())
        self.assertFalse(report['passed'])
        self.assertEqual(report['attempts'], 1)
        self.assertIn('LLM repair failed', report['error'])
        trial.assert_called_once()

    def test_ai_repair_is_attempted_before_local_repair(self):
        from shutil import copytree
        from dba_agent.state import load_session
        with tempfile.TemporaryDirectory() as d:
            source = Path(__file__).resolve().parents[1] / 'sessions' / '20261128-133908-9fff'
            target = Path(d) / '20261128-133908-9fff'
            copytree(source, target)
            session = load_session(Path(d), '20261128-133908-9fff')
            original = (target / 'output' / 'schema.sql').read_text(encoding='utf-8')
            first_stmt = bonus_pg._safe_statements(original, 'schema.sql')[0]
            fixed = first_stmt + ' \n'
            fail = {'passed': False, 'error': 'syntax error', 'database': 'dba_agent_sandbox',
                    'checks': [], 'row_counts': {},
                    'failure': {'file': 'schema.sql', 'index': 0, 'sqlstate': '42601', 'error': 'syntax error'}}
            passed = {'passed': True, 'error': None, 'database': 'dba_agent_sandbox',
                      'checks': ['verified'], 'row_counts': session.data['sql_stage']['seed']['row_counts'],
                      'failure': None}
            with patch.dict(os.environ, {'DBA_AGENT_PG_DSN': 'test'}), \
                 patch.object(bonus_pg, '_execute_trial', side_effect=[fail, passed]) as trial, \
                 patch.object(bonus_pg, '_ai_fix', return_value=fixed) as ai_fix, \
                 patch.object(bonus_pg, '_local_fix') as local_fix:
                report = bonus_pg.verify_session(session, ai_repair=True, llm=object(), max_repairs=1)
            self.assertTrue(report['passed'])
            self.assertEqual(trial.call_count, 2)
            ai_fix.assert_called_once()
            local_fix.assert_not_called()
            self.assertEqual(report['corrections'][0]['method'], 'AI correction (explicitly enabled)')
            self.assertTrue(report['ai_repair_enabled'])

