"""Stage 6B - seed data: model of the physical schema, validation of LLM-proposed records, deterministic INSERTs.

Pipeline (the LLM never writes SQL):
    design.json (approved) --build_model--> SeedModel
    LLM proposes  {"tables": {"<table>": [ {column: value, ...}, ... ]}}
    validate_records(model, proposal)  -> normalised records + findings   (pure Python, no database needed)
    render_seed_sql(model, records)    -> seed.sql in the dialect of the chosen DBMS

validate_records checks, for every table: it is populated, columns exist, NOT NULL, data types / lengths / ranges,
PRIMARY KEY and UNIQUE uniqueness, FOREIGN KEYs (composite, optional/NULL, self-referencing), CHECK constraints
(evaluated in an in-memory SQLite when the expression allows it) and obvious placeholder values ("test1").
*Coverage* requirements (optional relationships, status values, many-to-many links) make the LLM retry; requirements that
are impossible or not applicable for the schema/row count are reported separately (`.coverage_na`) and never block.
Feasible coverage that is still missing on the last attempt keeps Stage 6 from completing (see sql_seed.generate).

HONEST SCOPE: CHECK expressions are evaluated with SQLite semantics; expressions that SQLite cannot evaluate are
reported as "not evaluated" and are only enforced by the real DBMS. Rendering is deterministic but only SQLite output
is executed by this project (see sql_validate.py).
"""
import copy
import datetime as _dt
import decimal
import json
import math
import re
import sqlite3

from .errors import DBAAgentError
from .schema_sql import DIALECT_NAMES, MYSQL, POSTGRESQL, SQL_SERVER, SQLITE, quote, render_check
from .sql_types import _INT_BITS, parse_type

MAX_ROWS_PER_TABLE = 1000


class SeedError(DBAAgentError):
    """The approved schema cannot be seeded safely (reported instead of producing misleading SQL)."""


# ------------------------------------------------------------------ type classification
_FLOAT = {"real", "float", "float4", "float8", "double", "double precision"}
_DECIMAL = {"decimal", "numeric", "dec", "money", "smallmoney"}
_STRING = {"varchar", "char", "character", "character varying", "text", "tinytext", "mediumtext", "longtext", "nvarchar",
           "nchar", "ntext", "clob", "bpchar", "string"}
_NATIONAL = {"nvarchar", "nchar", "ntext"}
_BINARY = {"bytea", "blob", "tinyblob", "mediumblob", "longblob", "binary", "varbinary", "image"}
_TS = {"timestamp", "timestamp without time zone", "datetime", "datetime2", "smalldatetime"}
_TSTZ = {"timestamptz", "timestamp with time zone", "datetimeoffset"}
_INT_RANGE = {8: 127, 16: 32767, 24: 8388607, 32: 2147483647, 64: 9223372036854775807}
_UUID = re.compile(r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
_DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
_CLOCK = r"\d{2}:\d{2}(?::\d{2}(?:\.\d{1,7})?)?"
_TIME = re.compile(r"^" + _CLOCK + r"$")
_TIMESTAMP = re.compile(r"^(\d{4}-\d{2}-\d{2})(?:[ T](" + _CLOCK + r"))?(Z|[+-]\d{2}(?::?\d{2})?)?$")
_ENUM_VALUE = re.compile(r"'((?:[^']|'')*)'")


def type_info(data_type, dialect):
    """-> {"kind", "length", "precision", "scale", "unsigned", "bits", "national", "values"}."""
    base, params, flags = parse_type(data_type)
    info = {"kind": "other", "length": None, "precision": None, "scale": None, "unsigned": "unsigned" in flags,
            "bits": None, "national": base in _NATIONAL, "values": None, "base": base}
    nums = [int(p) for p in params if p.isdigit()]
    if dialect == SQLITE:                                    # SQLite: exact names first, then the affinity rules
        up = base.upper()
        if base in ("boolean", "bool"):
            info["kind"] = "bool"
        elif base == "date":
            info["kind"] = "date"
        elif base in _TS or base in _TSTZ:
            info["kind"] = "timestamp"
        elif base == "time":
            info["kind"] = "time"
        elif base in _DECIMAL or up.startswith("NUM") or up.startswith("DEC"):
            info.update(kind="decimal", precision=nums[0] if nums else None, scale=nums[1] if len(nums) > 1 else 0)
        elif base in _INT_BITS or "INT" in up:
            info.update(kind="int", bits=64)
        elif "CHAR" in up or "CLOB" in up or "TEXT" in up:
            info.update(kind="string", length=nums[0] if nums else None)
        elif "BLOB" in up:
            info["kind"] = "binary"
        elif "REAL" in up or "FLOA" in up or "DOUB" in up:
            info["kind"] = "float"
        return info
    if base in _INT_BITS:
        info.update(kind="int", bits=_INT_BITS[base])
        if base in ("tinyint",) and dialect == SQL_SERVER:
            info["unsigned"] = True                           # SQL Server TINYINT is 0..255
    elif base in ("boolean", "bool") or (base == "bit" and dialect == SQL_SERVER):
        info["kind"] = "bool"
    elif base == "bit":
        info.update(kind="int", bits=64, unsigned=True)
    elif base in _DECIMAL:
        info.update(kind="decimal", precision=nums[0] if nums else None, scale=nums[1] if len(nums) > 1 else 0)
        if base in ("money", "smallmoney"):
            info.update(precision=None, scale=4)
    elif base in _FLOAT:
        info["kind"] = "float"
    elif base in _STRING:
        info.update(kind="string", length=nums[0] if nums else None)
        if base in ("char", "character", "nchar", "bpchar") and not nums:
            info["length"] = 1
    elif base == "date":
        info["kind"] = "date"
    elif base in ("time", "time without time zone", "timetz", "time with time zone"):
        info["kind"] = "time"
    elif base in _TS:
        info["kind"] = "timestamp"
    elif base in _TSTZ:
        info["kind"] = "timestamptz"
    elif base in ("uuid", "uniqueidentifier"):
        info["kind"] = "uuid"
    elif base in ("json", "jsonb"):
        info["kind"] = "json"
    elif base in _BINARY:
        info["kind"] = "binary"
    elif base in ("enum", "set") and dialect == MYSQL:
        m = re.search(r"\((.*)\)", " ".join(str(data_type).split()))
        info.update(kind="enum" if base == "enum" else "set",
                    values=[v.replace("''", "'") for v in _ENUM_VALUE.findall(m.group(1) if m else "")])
    return info


# ------------------------------------------------------------------ model
class SeedModel:
    def __init__(self, dialect, tables, project, description, rules):
        self.dialect, self.tables, self.project, self.description, self.rules = dialect, tables, project, description, rules
        self.order = list(tables)                               # table order chosen by plan_tables()
        self.deferred = []                                      # [(table, fk name)] loaded as NULL, then UPDATEd

    def table(self, name):
        return self.tables[name]


def _literal_default(raw):
    """Python value of a simple DEFAULT (number / 'text' / true / false), else the marker None (unknown/dynamic)."""
    if raw is None:
        return None
    s = str(raw).strip()
    if re.fullmatch(r"[+-]?\d+", s):
        return int(s)
    if re.fullmatch(r"[+-]?\d+\.\d+", s):
        return float(s)
    if re.fullmatch(r"'(?:[^']|'')*'", s):
        return s[1:-1].replace("''", "'")
    if s.lower() in ("true", "false"):
        return s.lower() == "true"
    return None


def build_model(design, description=""):
    """Approved design -> SeedModel. Raises SeedError for schemas that cannot be seeded safely."""
    dialect = design["dbms"]["id"]
    if dialect not in DIALECT_NAMES:
        raise SeedError(f"DBMS '{dialect}' is not supported by the seed generator.")
    tables = {}
    for t in design["physical"]["tables"]:
        cols = {}
        for c in t["columns"]:
            info = type_info(c["data_type"], dialect)
            nn = (not c["nullable"]) or c["name"] in t["primary_key"]
            if c["identity"] and info["kind"] != "int":
                raise SeedError(f"{t['name']}.{c['name']}: identity column must be an integer type to be seeded.")
            if info["kind"] == "binary" and nn and c["default"] is None and not c["identity"]:
                raise SeedError(f"{t['name']}.{c['name']}: NOT NULL binary column ({c['data_type']}) without a DEFAULT "
                                f"cannot be seeded with realistic text data. Make it nullable or give it a default with `revise`.")
            cols[c["name"]] = {"name": c["name"], "type": c["data_type"], "info": info, "not_null": nn,
                               "identity": bool(c["identity"]), "default": c["default"],
                               "default_value": _literal_default(c["default"]), "in_pk": c["name"] in t["primary_key"]}
        uniques = [{"name": u["name"], "columns": list(u["columns"])} for u in t["unique_constraints"]]
        uniques += [{"name": i["name"], "columns": list(i["columns"])} for i in t["indexes"] if i["unique"]]
        tables[t["name"]] = {"name": t["name"], "description": t.get("description", ""), "kind": t.get("kind", ""),
                             "columns": cols, "pk": list(t["primary_key"]), "uniques": uniques,
                             "fks": [dict(f) for f in t["foreign_keys"]],
                             "checks": [{"name": c["name"], "expression": c["expression"]} for c in t["check_constraints"]]}
    model = SeedModel(dialect, tables, design.get("project_name", ""), description,
                      [r.get("description", "") for r in design.get("business_rules", [])])
    plan_tables(model)
    return model


def plan_tables(model):
    """Table insertion order (parents first). A cycle between tables is broken by loading one nullable foreign key as
    NULL and filling it with UPDATE afterwards; a cycle of NOT NULL keys can never hold a first row -> SeedError."""
    deferred = []
    names = list(model.tables)

    def deps(n):
        return {f["ref_table"] for f in model.tables[n]["fks"] if f["ref_table"] != n and (n, f["name"]) not in deferred}

    order, remaining = [], list(names)
    while remaining:
        ready = [n for n in remaining if not (deps(n) & set(remaining))]
        if ready:
            order.append(ready[0])
            remaining.remove(ready[0])
            continue
        broke = False
        for n in remaining:                                     # deterministic: design order
            for f in model.tables[n]["fks"]:
                if f["ref_table"] in remaining and f["ref_table"] != n and (n, f["name"]) not in deferred:
                    cm = model.tables[n]["columns"]
                    if all(not cm[c]["not_null"] for c in f["columns"]) and model.tables[n]["pk"]:
                        deferred.append((n, f["name"]))
                        broke = True
                        break
            if broke:
                break
        if not broke:
            raise SeedError("Circular dependency between tables " + ", ".join(f"`{n}`" for n in remaining) +
                            ": every foreign key in the cycle is NOT NULL (or the table has no primary key), so no first "
                            "row can be inserted. Make one foreign key nullable with `revise`.")
    model.order, model.deferred = order, deferred


# ------------------------------------------------------------------ value coercion
def _num_str(v):
    return str(v).strip()


def _valid_clock(clock):
    """True when HH:MM[:SS[.fff]] is a real clock value (00:00-23:59:59.9999999)."""
    h, mi = int(clock[0:2]), int(clock[3:5])
    sec = int(clock[6:8]) if len(clock) >= 8 else 0
    return h <= 23 and mi <= 59 and sec <= 59


def _valid_offset(tz):
    if not tz or tz == "Z":
        return True
    d = tz[1:].replace(":", "")
    return int(d[:2]) <= 14 and (len(d) < 4 or int(d[2:]) <= 59)


def coerce(v, info, dialect, where):
    """-> (normalised value, error or None)."""
    if v is None:
        return None, None
    k = info["kind"]
    try:
        if k == "int":
            if isinstance(v, bool):
                v = int(v)
            elif isinstance(v, float) and v.is_integer():
                v = int(v)
            elif isinstance(v, str) and re.fullmatch(r"[+-]?\d+", v.strip()):
                v = int(v.strip())
            if not isinstance(v, int):
                return None, f"{where}: {v!r} is not an integer"
            bits = info["bits"] or 64
            hi = _INT_RANGE[bits]
            lo = 0 if info["unsigned"] else -hi - 1
            hi = hi * 2 + 1 if info["unsigned"] else hi
            if not lo <= v <= hi:
                return None, f"{where}: {v} is outside the range of {bits}-bit integers"
            return v, None
        if k in ("decimal", "float"):
            if isinstance(v, bool) or not isinstance(v, (int, float, str)):
                return None, f"{where}: {v!r} is not a number"
            d = decimal.Decimal(_num_str(v))
            if not d.is_finite():
                return None, f"{where}: {v!r} is not a finite number"
            if k == "float":
                return float(d), None
            sc = info["scale"] or 0
            if -d.as_tuple().exponent > sc and d != d.quantize(decimal.Decimal(1).scaleb(-sc)):
                return None, f"{where}: {v} has more than {sc} decimal place(s)"
            if info["precision"] is not None:
                digits = len(d.quantize(decimal.Decimal(1).scaleb(-sc)).as_tuple().digits)
                if digits > info["precision"]:
                    return None, f"{where}: {v} needs more than {info['precision']} significant digits"
            return d.quantize(decimal.Decimal(1).scaleb(-sc)), None
        if k == "bool":
            if isinstance(v, bool):
                return v, None
            if v in (0, 1) and not isinstance(v, str):
                return bool(v), None
            if isinstance(v, str) and v.strip().lower() in ("true", "false"):
                return v.strip().lower() == "true", None
            return None, f"{where}: {v!r} is not a boolean (use true/false)"
        if k == "date":
            if not isinstance(v, str) or not _DATE.match(v.strip()):
                return None, f"{where}: {v!r} is not a date (YYYY-MM-DD)"
            _dt.date.fromisoformat(v.strip())
            return v.strip(), None
        if k == "time":
            if not isinstance(v, str) or not _TIME.match(v.strip()):
                return None, f"{where}: {v!r} is not a time (HH:MM[:SS])"
            t = v.strip()
            if not _valid_clock(t):
                return None, f"{where}: {v!r} is not a valid time (hours 00-23, minutes/seconds 00-59)"
            return t if len(t) >= 8 else t + ":00", None
        if k in ("timestamp", "timestamptz"):
            m = _TIMESTAMP.match(v.strip()) if isinstance(v, str) else None
            if not m:
                return None, f"{where}: {v!r} is not a timestamp (YYYY-MM-DD HH:MM:SS)"
            try:
                _dt.date.fromisoformat(m.group(1))
            except ValueError:
                return None, f"{where}: {v!r} is not a valid calendar date"
            clock = m.group(2) or "00:00:00"
            if not _valid_clock(clock) or not _valid_offset(m.group(3)):
                return None, f"{where}: {v!r} is not a valid timestamp (invalid clock value or time zone offset)"
            clock = clock if len(clock) >= 8 else clock + ":00"
            tz = m.group(3) or ""
            if len(tz) == 3 and tz[0] in "+-":
                tz += ":00"
            elif len(tz) == 5 and tz[0] in "+-":
                tz = tz[:3] + ":" + tz[3:]
            if tz and k == "timestamp":
                return None, f"{where}: {v!r} has a time zone but the column type has none"
            if k == "timestamptz" and not tz:
                tz = "+00:00"
            return f"{m.group(1)} {clock}{tz}", None
        if k == "uuid":
            return (v, None) if isinstance(v, str) and _UUID.match(v) else (None, f"{where}: {v!r} is not a UUID")
        if k == "json":
            if isinstance(v, (dict, list)):
                return json.dumps(v, ensure_ascii=False), None
            if isinstance(v, str):
                json.loads(v)
                return v, None
            return None, f"{where}: {v!r} is not JSON"
        if k == "enum":
            return (v, None) if v in (info["values"] or []) else (None, f"{where}: {v!r} is not one of {info['values']}")
        if k == "binary":
            return None, f"{where}: binary columns are not seeded; leave the value null"
        # strings and unknown types
        if isinstance(v, bool) or not isinstance(v, (str, int, float)):
            return None, f"{where}: {v!r} is not text"
        s = " ".join(str(v).split()) if re.search(r"[\x00-\x1f]", str(v)) else str(v)
        if "\x00" in s:
            return None, f"{where}: contains a NUL character"
        if k == "string" and info["length"] is not None and len(s) > info["length"]:
            return None, f"{where}: {len(s)} characters exceed the column length {info['length']}"
        return s, None
    except (ValueError, decimal.InvalidOperation, json.JSONDecodeError) as e:
        return None, f"{where}: invalid value {v!r} ({e})"


# ------------------------------------------------------------------ placeholders
_ALWAYS = {"test", "testing", "sample", "dummy", "foo", "bar", "baz", "placeholder", "lorem", "ipsum", "string", "xxx",
           "asdf", "todo", "tbd", "abc", "xyz"}
_WITH_NUMBER = {"item", "record", "row", "entry", "data", "value", "name", "text", "example", "user", "field", "string"}


def looks_like_placeholder(value, column):
    s = str(value).strip()
    low = s.lower()
    if "lorem ipsum" in low:
        return True
    m = re.fullmatch(r"([a-z]+)[\s_\-]*#?(\d*)", low)
    if m and (m.group(1) in _ALWAYS or (m.group(2) and m.group(1) in _WITH_NUMBER)):
        return True
    if re.fullmatch(rf"{re.escape(column.lower())}[\s_\-]*#?\d+", low):
        return True
    return bool(re.match(r"(test|sample|dummy|foo|user|name)\d*@", low))


# ------------------------------------------------------------------ validation
class Validated:
    def __init__(self):
        self.records, self.errors, self.warnings, self.coverage, self.coverage_na = {}, [], [], [], []


def _key(row, cols):
    return tuple(row.get(c) for c in cols)


def _norm(v, ci):
    return v.casefold() if ci and isinstance(v, str) else v


def required_rows(model, rows):
    """-> ({table: required row count}, [notes]). Every table must reach the requested target `rows` unless the schema
    makes that impossible, in which case the target is capped at the largest feasible count and a note says why:
      * a UNIQUE/PK made only of foreign-key columns (1:1 and link tables) allows at most the product of the
        parents' row counts;
      * a UNIQUE/PK single column limited by a CHECK ... IN (...) list / ENUM allows at most that many values."""
    req, notes = {}, []
    for name in model.order:
        t = model.tables[name]
        cap, why = rows, ""
        for key in ([t["pk"]] if t["pk"] else []) + [u["columns"] for u in t["uniques"]]:
            cols = set(key)
            fks = [f for f in t["fks"] if set(f["columns"]) <= cols and f["ref_table"] != name]
            if fks and set().union(*(set(f["columns"]) for f in fks)) == cols and all(f["ref_table"] in req for f in fks):
                n = 1
                for f in fks:
                    n *= req[f["ref_table"]]
                if n < cap:
                    cap, why = n, f"its key ({', '.join(key)}) is made of foreign keys, so at most {n} distinct rows exist"
            if len(key) == 1:
                vals = allowed_values(model, t).get(key[0])
                if vals and len(vals) < cap:
                    cap, why = len(vals), f"`{key[0]}` is unique and limited to {len(vals)} allowed values"
        req[name] = max(1, cap)
        if cap < rows:
            notes.append(f"requested {rows} rows for `{name}` cannot be satisfied: {why}; {req[name]} required instead")
    return req, notes


def validate_records(model, proposal, min_rows=3, max_rows=MAX_ROWS_PER_TABLE):
    """Check an LLM proposal against the schema. Never raises for bad data: returns Validated(.errors, .coverage,
    .warnings, .records). `.records` is only meaningful when there are no errors."""
    res = Validated()
    err = res.errors
    if not isinstance(proposal, dict) or not isinstance(proposal.get("tables"), dict):
        err.append('The answer must be a JSON object {"tables": {"<table>": [ {column: value}, ... ]}}.')
        return res
    given = proposal["tables"]
    for n in given:
        if n not in model.tables:
            err.append(f"Unknown table `{n}` (valid tables: {', '.join(model.tables)}).")
    records = {}
    for name, t in model.tables.items():
        rows = given.get(name)
        if not isinstance(rows, list) or not rows:
            err.append(f"Table `{name}` has no rows - every table must be populated.")
            continue
        need = min_rows.get(name, 1) if isinstance(min_rows, dict) else min_rows
        if len(rows) < need:
            err.append(f"Table `{name}` has {len(rows)} row(s); at least {need} are required.")
        if len(rows) > max_rows:
            err.append(f"Table `{name}` has {len(rows)} rows; at most {max_rows} are allowed.")
            continue
        records[name] = _normalise_table(model, t, rows, err)
    if err:
        return res
    for name, t in model.tables.items():
        _check_table(model, t, records, err, res.warnings)
    if not err:
        _check_row_cycles(model, records, err)
    if not err:
        res.coverage, res.coverage_na = coverage_report(model, records)
    res.records = records
    return res


def _normalise_table(model, t, rows, err):
    out, name, cols = [], t["name"], t["columns"]
    ci = {c.lower(): c for c in cols}
    ident = [c for c in cols.values() if c["identity"]]
    have_ids = [bool(isinstance(r, dict) and ident and r.get(ident[0]["name"]) is not None) for r in rows]
    if ident and any(have_ids) and not all(have_ids):
        err.append(f"Table `{name}`: give `{ident[0]['name']}` for every row or for none.")
    for i, r in enumerate(rows, 1):
        if not isinstance(r, dict):
            err.append(f"Table `{name}` row {i} is not an object.")
            continue
        row, where_row = {}, f"{name} row {i}"
        for k in r:
            if k not in cols and k.lower() not in ci:
                err.append(f"{where_row}: unknown column `{k}` (columns: {', '.join(cols)}).")
        for cn, c in cols.items():
            present = cn in r or any(k.lower() == cn.lower() for k in r)
            raw = r[cn] if cn in r else next((r[k] for k in r if k.lower() == cn.lower()), None)
            if c["identity"] and raw is None:
                row[cn] = None                                  # assigned below (1..n)
                continue
            if not present and c["default"] is not None:
                row[cn] = _ABSENT                               # the database applies the DEFAULT
                continue
            v, e = coerce(raw, c["info"], model.dialect, f"{where_row}.{cn}")
            if e:
                err.append(e)
            row[cn] = v
        out.append(row)
    for c in ident:                                             # identity values: given, or 1..n in row order
        vals = [r.get(c["name"]) for r in out]
        if all(v is None for v in vals):
            for i, r in enumerate(out, 1):
                r[c["name"]] = i
        elif any(v is not None and v < 1 for v in vals if isinstance(v, int)):
            err.append(f"Table `{name}`: identity values of `{c['name']}` must be positive.")
    return out


class _Absent:
    def __repr__(self):
        return "<DEFAULT>"


_ABSENT = _Absent()


def _value_for_check(c, v):
    if v is _ABSENT:
        v = c["default_value"]
    if isinstance(v, decimal.Decimal):
        return float(v)
    if isinstance(v, bool):
        return int(v)
    return v


def _check_table(model, t, records, err, warnings):
    name, rows, cols = t["name"], records[t["name"]], t["columns"]
    ci = model.dialect in (MYSQL, SQL_SERVER)                   # default collations compare text case-insensitively
    for i, r in enumerate(rows, 1):
        for cn, c in cols.items():
            v = r[cn]
            if v is None and c["not_null"] and not (c["identity"]):
                err.append(f"{name} row {i}: `{cn}` is NOT NULL but has no value.")
            if isinstance(v, str) and c["info"]["kind"] == "string" and not c["in_pk"] and looks_like_placeholder(v, cn):
                err.append(f"{name} row {i}: `{cn}` = {v!r} looks like a placeholder; use realistic values.")
    if t["pk"]:
        seen = set()
        for i, r in enumerate(rows, 1):
            k = tuple(_norm(r[c], ci) for c in t["pk"])
            if k in seen:
                err.append(f"{name} row {i}: duplicate primary key {dict(zip(t['pk'], _key(r, t['pk'])))}.")
            seen.add(k)
    for u in t["uniques"]:
        seen = set()
        for i, r in enumerate(rows, 1):
            vals = _key(r, u["columns"])
            if any(v is None or v is _ABSENT for v in vals):
                continue
            k = tuple(_norm(v, ci) for v in vals)
            if k in seen:
                err.append(f"{name} row {i}: duplicate value {list(vals)} violates UNIQUE `{u['name']}`.")
            seen.add(k)
    for f in t["fks"]:
        parent = records[f["ref_table"]]
        keys = {tuple(_norm(p[c], ci) for c in f["ref_columns"]) for p in parent}
        for i, r in enumerate(rows, 1):
            vals = _key(r, f["columns"])
            if all(v is None for v in vals):
                continue
            if any(v is None for v in vals):
                err.append(f"{name} row {i}: foreign key `{f['name']}` is only partly NULL {list(vals)}.")
            elif tuple(_norm(v, ci) for v in vals) not in keys:
                err.append(f"{name} row {i}: {f['columns']} = {list(vals)} does not exist in "
                           f"`{f['ref_table']}`.{f['ref_columns']} (foreign key `{f['name']}`).")
    _eval_checks(model, t, rows, err, warnings)


def _eval_checks(model, t, rows, err, warnings):
    if not t["checks"]:
        return
    cols = list(t["columns"])
    con = sqlite3.connect(":memory:")
    try:
        for ck in t["checks"]:
            try:
                expr = render_check(ck["expression"], cols, model.dialect, f"{t['name']}: check {ck['name']}")
            except DBAAgentError as e:
                warnings.append(f"CHECK `{ck['name']}` on `{t['name']}` was not evaluated in Python ({e}); the DBMS enforces it.")
                continue
            sql = f"SELECT ({expr}) FROM (SELECT " + ", ".join(f'? AS "{c}"' for c in cols) + ")"
            for i, r in enumerate(rows, 1):
                vals = [_value_for_check(t["columns"][c], r[c]) for c in cols]
                try:
                    out = con.execute(sql, vals).fetchone()[0]
                except sqlite3.Error as e:
                    warnings.append(f"CHECK `{ck['name']}` on `{t['name']}` was not evaluated in Python ({e}); "
                                    f"the DBMS enforces it.")
                    break
                if out is not None and not out:
                    shown = {c: v for c, v in zip(cols, vals)}
                    err.append(f"{t['name']} row {i}: violates CHECK `{ck['name']}` ({ck['expression']}); values {shown}.")
    finally:
        con.close()


def _check_row_cycles(model, records, err):
    """Rows of one table that reference each other in a loop cannot be inserted in any order."""
    for name, t in model.tables.items():
        selfs = [f for f in t["fks"] if f["ref_table"] == name]
        if not selfs:
            continue
        rows = records[name]
        ci = model.dialect in (MYSQL, SQL_SERVER)
        for f in selfs:
            index = {tuple(_norm(r[c], ci) for c in f["ref_columns"]): n for n, r in enumerate(rows)}
            parent = {}
            for n, r in enumerate(rows):
                vals = _key(r, f["columns"])
                if all(v is not None for v in vals):
                    parent[n] = index.get(tuple(_norm(v, ci) for v in vals))
            for start in parent:
                seen, cur = set(), start
                while cur is not None and cur in parent:
                    if cur in seen:
                        err.append(f"{name}: rows reference each other in a loop through `{f['name']}`; at least one "
                                   f"row must have NULL there (a root).")
                        return
                    seen.add(cur)
                    cur = parent[cur]


# ------------------------------------------------------------------ coverage (optional relations, statuses, M:N)
_IN_LIST = re.compile(r"""["`\[]?(\w+)["`\]]?\s+IN\s*\(([^)]*)\)""", re.I)


def allowed_values(model, t):
    """{column: [allowed literals]} for CHECK (col IN (...)) and MySQL ENUM columns."""
    out = {}
    for ck in t["checks"]:
        for m in _IN_LIST.finditer(ck["expression"]):
            col = next((c for c in t["columns"] if c.lower() == m.group(1).lower()), None)
            vals = [x.replace("''", "'") for x in _ENUM_VALUE.findall(m.group(2))]
            nums = re.findall(r"(?<![\w'])-?\d+(?:\.\d+)?(?![\w'])", re.sub(r"'(?:[^']|'')*'", "", m.group(2)))
            if col and (vals or nums):
                out[col] = vals or nums
    for cn, c in t["columns"].items():
        if c["info"]["kind"] == "enum" and c["info"]["values"]:
            out[cn] = list(c["info"]["values"])
    return out


def _forbids_null(t, cn):
    pat = re.compile(r"\b" + re.escape(cn) + r"\b\s+IS\s+NOT\s+NULL", re.I)
    return any(pat.search(ck["expression"]) for ck in t["checks"])


def coverage_report(model, records):
    """-> (missing, not_applicable). `missing` = feasible coverage the data lacks (the LLM must fix it);
    `not_applicable` = requirements that cannot be met for this schema / row count (informational, never blocking)."""
    findings, na = [], []
    for name, t in model.tables.items():
        rows = records[name]
        n = len(rows)
        fk_cols = {c for f in t["fks"] for c in f["columns"]}
        for cn, c in t["columns"].items():
            if c["not_null"] or c["identity"] or n < 3:
                continue
            if _forbids_null(t, cn):
                na.append(f"{name}.{cn}: optional in the schema but a CHECK requires a value, so NULL coverage is not applicable.")
                continue
            nulls = sum(1 for r in rows if r[cn] is None)
            if nulls == 0:
                what = "optional relationship" if cn in fk_cols else "optional column"
                findings.append(f"{name}.{cn} is an {what} but every row has a value; include at least one row where it is NULL.")
            elif nulls == n:
                findings.append(f"{name}.{cn} is NULL in every row; include rows where it has a value.")
        for cn, vals in allowed_values(model, t).items():
            if len(vals) > 12:
                continue
            used = {str(r[cn]) for r in rows if r[cn] is not None and r[cn] is not _ABSENT}
            missing = [v for v in vals if v not in used]
            if missing and n >= 3:
                if len(vals) > n:
                    na.append(f"{name}.{cn}: {len(vals)} allowed values cannot all appear in {n} rows; use --rows {len(vals)} or more "
                              f"to show every value.")
                else:
                    findings.append(f"{name}.{cn}: allowed value(s) {missing} are never used; show every status/value at least once.")
        if len(t["pk"]) > 1 and t["fks"] and all(c in fk_cols for c in t["pk"]) and n >= 3:
            for f in t["fks"]:
                counts = {}
                for r in rows:
                    k = _key(r, f["columns"])
                    counts[k] = counts.get(k, 0) + 1
                if counts and max(counts.values()) < 2:
                    others = [o for o in t["fks"] if o is not f]
                    partners = max((len(records.get(o["ref_table"], [])) for o in others), default=0)
                    if partners < 2:
                        na.append(f"{name} (many-to-many link table): the other side has fewer than 2 rows, so several partners per "
                                  f"`{f['ref_table']}` are impossible.")
                        continue
                    findings.append(f"{name} (many-to-many link table): each `{f['ref_table']}` appears only once via "
                                    f"{f['columns']}; link some `{f['ref_table']}` rows to several partners.")
    return findings, na


def coverage_findings(model, records):
    return coverage_report(model, records)[0]


def record_stats(model, records):
    """{table: {"rows", "nulls": {col: n}, "values": {col: [distinct used values of IN-list columns]}}}."""
    out = {}
    for name, t in model.tables.items():
        rows = records[name]
        nulls = {cn: sum(1 for r in rows if r[cn] is None) for cn, c in t["columns"].items() if not c["not_null"]}
        vals = {cn: sorted({str(r[cn]) for r in rows if r[cn] is not None}) for cn in allowed_values(model, t)}
        out[name] = {"rows": len(rows), "nulls": nulls, "values": vals}
    return out


# ------------------------------------------------------------------ ordering + rendering
def row_order(model, name, rows):
    """Indices of `rows` with self-referenced parents first (stable)."""
    t = model.tables[name]
    selfs = [f for f in t["fks"] if f["ref_table"] == name and (name, f["name"]) not in model.deferred]
    if not selfs:
        return list(range(len(rows)))
    ci = model.dialect in (MYSQL, SQL_SERVER)
    done, order = set(), []

    def visit(n, stack=()):
        if n in done or n in stack:
            return
        for f in selfs:
            vals = _key(rows[n], f["columns"])
            if all(v is not None for v in vals):
                want = tuple(_norm(v, ci) for v in vals)
                for m, r in enumerate(rows):
                    if m != n and tuple(_norm(r[c], ci) for c in f["ref_columns"]) == want:
                        visit(m, stack + (n,))
        done.add(n)
        order.append(n)
    for n in range(len(rows)):
        visit(n)
    return order


def literal(v, info, dialect):
    if v is None:
        return "NULL"
    k = info["kind"]
    if isinstance(v, bool):
        return ("TRUE" if v else "FALSE") if dialect == POSTGRESQL else ("1" if v else "0")
    if isinstance(v, int):
        return str(v)
    if isinstance(v, decimal.Decimal):
        return format(v, "f")
    if isinstance(v, float):
        if not math.isfinite(v):
            raise SeedError(f"non-finite number {v} cannot be written to SQL")
        return repr(v)
    s = str(v)
    if k == "timestamp" and dialect == SQL_SERVER:
        s = s.replace(" ", "T", 1)                              # ISO 8601 form is language-independent in SQL Server
    s = s.replace("'", "''")
    if dialect == MYSQL:
        s = s.replace("\\", "\\\\")
    prefix = "N" if dialect == SQL_SERVER and (info["national"] or not s.isascii()) else ""
    return f"{prefix}'{s}'"


def _begin(dialect):
    return {POSTGRESQL: "BEGIN;", MYSQL: "START TRANSACTION;", SQLITE: "BEGIN TRANSACTION;",
            SQL_SERVER: "BEGIN TRANSACTION;"}[dialect]


def render_seed_sql(model, records, fingerprint=None):
    """Validated records -> seed.sql text (deterministic). INSERT order: tables parents-first, rows parents-first."""
    d = model.dialect
    q = lambda n: quote(d, n)
    body, updates, total = [], [], 0
    for name in model.order:
        t, rows = model.tables[name], records[name]
        defer = {f["name"]: f for (tn, fn) in model.deferred if tn == name for f in t["fks"] if f["name"] == fn}
        deferred_cols = {c for f in defer.values() for c in f["columns"]}
        ident = [c for c in t["columns"].values() if c["identity"]]
        lines = [f"-- {name}: {len(rows)} row(s)"]
        if d == SQL_SERVER and ident:
            lines.append(f"SET IDENTITY_INSERT {q(name)} ON;")
        for i in row_order(model, name, rows):
            r = rows[i]
            cols = [c for c in t["columns"] if r[c] is not _ABSENT]
            vals = [literal(None if c in deferred_cols else r[c], t["columns"][c]["info"], d) for c in cols]
            lines.append(f"INSERT INTO {q(name)} ({', '.join(q(c) for c in cols)}) VALUES ({', '.join(vals)});")
            for f in defer.values():
                fv = _key(r, f["columns"])
                if all(v is not None for v in fv):
                    sets = ", ".join(f"{q(c)} = {literal(r[c], t['columns'][c]['info'], d)}" for c in f["columns"])
                    where = " AND ".join(f"{q(c)} = {literal(r[c], t['columns'][c]['info'], d)}" for c in t["pk"])
                    updates.append(f"UPDATE {q(name)} SET {sets} WHERE {where};")
            total += 1
        if d == SQL_SERVER and ident:
            lines.append(f"SET IDENTITY_INSERT {q(name)} OFF;")
        if d == POSTGRESQL and ident:
            c = ident[0]["name"]
            lines.append(f"SELECT setval(pg_get_serial_sequence('{q(name)}', '{c}'), (SELECT MAX({q(c)}) FROM {q(name)}));")
        body.append("\n".join(lines))
    head = [f"-- seed.sql - {' '.join(str(model.project).split())} ({DIALECT_NAMES[d]})",
            "-- Generated deterministically by DBA Agent (Stage 6B) from validated sample records; do not edit by hand.",
            f"-- Approved design fingerprint (SHA-256): {fingerprint or 'not recorded'}",
            f"-- Run AFTER schema.sql, on the empty database it created. {total} row(s) in {len(model.order)} table(s).",
            "-- Parents are inserted before children, so all foreign keys hold while loading."]
    if model.deferred:
        head.append("-- Circular foreign key(s) " + ", ".join(f"{t}.{f}" for t, f in model.deferred) +
                    " are loaded as NULL and set by UPDATE at the end.")
    parts = ["\n".join(head)]
    if d == SQLITE:
        parts.append("PRAGMA foreign_keys = ON;")
    parts.append(_begin(d))
    parts += body
    if updates:
        parts.append("-- circular foreign keys\n" + "\n".join(updates))
    parts.append("COMMIT;")
    return "\n\n".join(parts) + "\n"


# ------------------------------------------------------------------ prompt description
def describe_schema(model):
    """Plain-text description of every table (in insertion order) for the LLM prompt."""
    lines = []
    for name in model.order:
        t = model.tables[name]
        fk_of = {c: f for f in t["fks"] for c in f["columns"]}
        lines.append(f"Table {name}" + (f" - {t['description']}" if t["description"] else ""))
        for cn, c in t["columns"].items():
            bits = [c["type"]]
            if c["identity"]:
                bits.append("AUTO-GENERATED identity (give explicit ids 1,2,3,... in row order)")
            if c["in_pk"]:
                bits.append("PRIMARY KEY")
            bits.append("NOT NULL" if c["not_null"] else "optional (NULL allowed)")
            if c["default"] is not None:
                bits.append(f"DEFAULT {c['default']} (may be omitted)")
            if cn in fk_of:
                f = fk_of[cn]
                bits.append(f"FOREIGN KEY -> {f['ref_table']}({', '.join(f['ref_columns'])})")
            lines.append(f"  - {cn}: " + ", ".join(bits))
        for u in t["uniques"]:
            lines.append(f"  UNIQUE ({', '.join(u['columns'])})")
        for ck in t["checks"]:
            lines.append(f"  CHECK {ck['name']}: {ck['expression']}")
        for cn, vals in allowed_values(model, t).items():
            lines.append(f"  allowed values of {cn}: {', '.join(vals)}")
        lines.append("")
    return "\n".join(lines).rstrip()


def deep_records(records):
    """JSON-safe copy of validated records (seed-data.json). Columns left to a DEFAULT are omitted."""
    return {name: [{c: (format(v, "f") if isinstance(v, decimal.Decimal) else v)
                    for c, v in r.items() if v is not _ABSENT} for r in rows] for name, rows in records.items()}
