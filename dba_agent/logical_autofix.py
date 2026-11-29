"""Conservative, deterministic structural repair for *already generated* logical JSON.

Only adds missing conceptual mappings; it cannot prove business rules or real SQL
execution. Its output must still pass design_model.validate_physical and the
normal business-rule validator before being accepted.
"""
import copy
import hashlib

from . import design_model as dm


def _name(prefix, *parts):
    raw = "_".join([prefix] + [str(p) for p in parts])
    if len(raw) <= 63:
        return raw
    return raw[:52] + "_" + hashlib.sha1(raw.encode()).hexdigest()[:10]


def _type(a, dialect):
    choices = {
        "postgresql": {"string": "VARCHAR(255)", "text": "TEXT", "integer": "BIGINT",
                       "decimal": "NUMERIC(14,2)", "boolean": "BOOLEAN", "date": "DATE",
                       "time": "TIME", "datetime": "TIMESTAMPTZ", "uuid": "UUID",
                       "json": "JSONB", "binary": "BYTEA", "enum": "VARCHAR(255)"},
        "sqlite": {"string": "TEXT", "text": "TEXT", "integer": "INTEGER",
                   "decimal": "NUMERIC", "boolean": "INTEGER", "date": "TEXT",
                   "time": "TEXT", "datetime": "TEXT", "uuid": "TEXT",
                   "json": "TEXT", "binary": "BLOB", "enum": "TEXT"},
    }
    fallback = {"string": "VARCHAR(255)", "text": "TEXT", "integer": "BIGINT",
                "decimal": "DECIMAL(14,2)", "boolean": "BOOLEAN", "date": "DATE",
                "time": "TIME", "datetime": "TIMESTAMP", "uuid": "VARCHAR(36)",
                "json": "TEXT", "binary": "BLOB", "enum": "VARCHAR(255)"}
    return choices.get(dialect, fallback).get(a["type"], "TEXT")


def _col(a, dialect):
    return {"name": a["name"], "data_type": _type(a, dialect),
            "nullable": not a["required"], "source_attribute": a["name"],
            "description": a.get("description", ""), "identity": False, "default": None}


def _new_table(name, source, description=""):
    return {"name": name, "description": description, "source": source,
            "columns": [], "primary_key": [], "primary_key_name": _name("pk", name),
            "foreign_keys": [], "unique_constraints": [], "check_constraints": [], "indexes": []}


def _has_key(t, cols):
    wanted = set(cols)
    return (set(t.get("primary_key", [])) == wanted or any(
        set(u.get("columns", [])) == wanted for u in t.get("unique_constraints", [])) or any(
        i.get("unique") and set(i.get("columns", [])) == wanted for i in t.get("indexes", [])))


def _make_entity_table(e, dialect):
    t = _new_table(e["id"], {"type": "entity", "id": e["id"]}, e["description"])
    for a in e["attributes"]:
        if not a.get("derived"):
            t["columns"].append(_col(a, dialect))
    primary = next(k for k in e["identifiers"] if k["primary"])
    t["primary_key"] = list(primary["attributes"])
    for col in t["columns"]:
        if col["name"] in t["primary_key"]:
            col["nullable"] = False
    for i, identifier in enumerate(e["identifiers"]):
        if not identifier["primary"]:
            t["unique_constraints"].append({"name": _name("uq", t["name"], i),
                                             "columns": list(identifier["attributes"])})
    return t


def _ref_pk(t):
    if not t.get("primary_key"):
        return []
    types = {c["name"]: c["data_type"] for c in t["columns"]}
    return [(k, types.get(k)) for k in t["primary_key"]]


def _add_fk(holder, target, relation, mandatory, label, notes):
    existing = [f for f in holder.get("foreign_keys", [])
                if f.get("relationship") == relation and f.get("ref_table") == target["name"]]
    if existing:
        return existing[0]
    ref = _ref_pk(target)
    if not ref or any(not typ for _, typ in ref):
        notes.append(f"Unable to add FK for {relation}: {target['name']} has no usable primary key")
        return None
    existing_cols = {c["name"] for c in holder["columns"]}
    fk_cols = []
    for key, typ in ref:
        preferred = (f"{label}_{key}" if holder["name"] == target["name"] else key)
        col_name = preferred
        if col_name in existing_cols:
            # Preserve existing matching FK columns only when they have the correct type.
            existing = next(c for c in holder["columns"] if c["name"] == col_name)
            if dm._s(existing["data_type"]).lower() != dm._s(typ).lower():
                col_name = _name(label, key)
        if col_name in existing_cols and (col_name in holder.get("primary_key", []) or any(col_name in f["columns"] for f in holder["foreign_keys"])):
            col_name = _name(relation, key)
        if col_name not in existing_cols:
            holder["columns"].append({"name": col_name, "data_type": typ,
                                      "nullable": not mandatory, "identity": False, "default": None,
                                      "source_attribute": None, "description": f"FK for {relation}"})
            existing_cols.add(col_name)
        fk_cols.append(col_name)
    fk = {"name": _name("fk", holder["name"], relation, target["name"]), "columns": fk_cols,
          "ref_table": target["name"], "ref_columns": [key for key, _ in ref],
          "on_delete": "RESTRICT", "on_update": "CASCADE", "relationship": relation}
    holder["foreign_keys"].append(fk)
    notes.append(f"Added missing foreign key for relationship {relation}")
    return fk


def repair_structural_mappings(raw, conceptual, dialect="postgresql"):
    """Return (copy, changes) with missing mappings added; NEVER replace source output.

    This is best-effort; acceptance still requires the canonical validator.
    """
    data = copy.deepcopy(raw)
    changes = []
    if not isinstance(data, dict) or not isinstance(data.get("tables"), list) or not data["tables"]:
        return data, ["No usable logical tables to repair"]
    tables = data["tables"]
    by_source = {((t.get("source") or {}).get("type"), (t.get("source") or {}).get("id")): t
                 for t in tables if isinstance(t, dict)}
    table_names = {t.get("name") for t in tables if isinstance(t, dict)}
    ents = {e["id"]: e for e in conceptual["entities"]}
    ent_table = {}
    for e in conceptual["entities"]:
        t = by_source.get(("entity", e["id"]))
        if t is None:
            name = e["id"]
            if name in table_names:
                name = _name("tbl", name)
            t = _make_entity_table(e, dialect)
            t["name"] = name
            t["primary_key_name"] = _name("pk", name)
            tables.append(t)
            table_names.add(name)
            changes.append(f"Added missing entity table: {name} ({e['id']})")
        ent_table[e["id"]] = t
        attrs = {c.get("source_attribute"): c for c in t.get("columns", [])}
        colnames = {c.get("name") for c in t.get("columns", [])}
        for a in e["attributes"]:
            if a["derived"] or a["name"] in attrs:
                continue
            if a["name"] in colnames:
                continue                   # do not rewrite ambiguous existing column
            t["columns"].append(_col(a, dialect))
            changes.append(f"Added missing attribute {e['id']}.{a['name']}")
        attrs = {c.get("source_attribute"): c for c in t["columns"]}
        for i, identifier in enumerate(e["identifiers"]):
            mapped = [attrs[a]["name"] for a in identifier["attributes"] if a in attrs]
            if len(mapped) == len(identifier["attributes"]) and not _has_key(t, mapped):
                t.setdefault("unique_constraints", []).append({
                    "name": _name("uq", t["name"], "natural", i), "columns": mapped})
                changes.append(f"Added missing natural key on {e['id']}: {', '.join(mapped)}")
    for r in conceptual["relationships"]:
        rid, typ = r["id"], r["type"]
        if typ == "many_to_many":
            j = by_source.get(("relationship", rid))
            if j is None:
                name = rid if rid not in table_names else _name("junction", rid)
                j = _new_table(name, {"type": "relationship", "id": rid}, r["description"])
                for a in r.get("attributes", []):
                    if not a["derived"]:
                        j["columns"].append(_col(a, dialect))
                tables.append(j)
                table_names.add(name)
                changes.append(f"Added missing M:N junction table: {name} ({rid})")
            tagged = [fk for fk in j.get("foreign_keys", []) if fk.get("relationship") == rid]
            for p in r["participants"]:
                target = ent_table[p["entity"]]
                if any(f.get("ref_table") == target["name"] for f in tagged):
                    continue
                fk = _add_fk(j, target, rid, True, p["entity"], changes)
                if fk:
                    tagged.append(fk)
            fk_cols = [c for f in tagged for c in f["columns"]]
            if len(tagged) == 2 and fk_cols and not _has_key(j, fk_cols):
                # Add date to permit repeated historical ownership/assignment pairs.
                extras = [a["name"] for a in r.get("attributes", [])
                          if a["name"] in ("start_date", "effective_from", "valid_from")]
                for a in extras:
                    for col in j["columns"]:
                        if col["name"] == a:
                            col["nullable"] = False
                cols = fk_cols + extras[:1]
                if not j.get("primary_key"):
                    j["primary_key"] = cols
                else:
                    j.setdefault("unique_constraints", []).append({
                        "name": _name("uq", j["name"], "pair"), "columns": cols})
                changes.append(f"Added missing composite key for {rid}")
            existing_attrs = {c.get("source_attribute") for c in j["columns"]}
            for a in r.get("attributes", []):
                if a["name"] not in existing_attrs and not a["derived"] and a["name"] not in {c["name"] for c in j["columns"]}:
                    j["columns"].append(_col(a, dialect))
                    changes.append(f"Added missing junction attribute {rid}.{a['name']}")
        else:
            tagged = [(t, fk) for t in tables for fk in t.get("foreign_keys", [])
                      if fk.get("relationship") == rid]
            if tagged:
                continue
            if typ == "one_to_many":
                holder, target = ent_table[r["many_side"]], ent_table[r["one_side"]]
                ref_part = next(p for p in r["participants"] if p["entity"] == r["one_side"])
                mandatory = ref_part["cardinality"]["min"] == 1
            else:
                a, b = r["participants"]
                # For a self-relationship, create a distinct self-referencing FK.
                holder, target = ent_table[a["entity"]], ent_table[b["entity"]]
                mandatory = b["cardinality"]["min"] == 1
            fk = _add_fk(holder, target, rid, mandatory, rid, changes)
            if fk and typ == "one_to_one" and not _has_key(holder, fk["columns"]):
                holder.setdefault("unique_constraints", []).append({
                    "name": _name("uq", holder["name"], rid), "columns": list(fk["columns"])})
                changes.append(f"Added unique key for 1:1 relationship {rid}")
            if fk and ents.get(r.get("many_side"), {}).get("kind") == "weak" and r.get("many_side") and ents[r["many_side"]].get("identifying_relationship") == rid:
                for c in fk["columns"]:
                    if c not in holder["primary_key"]:
                        holder["primary_key"].append(c)
    # Weak-entity ownership can enlarge a primary key; preserve separately declared identifiers.
    for e in conceptual["entities"]:
        t = ent_table[e["id"]]
        mapping = {c.get("source_attribute"): c["name"] for c in t.get("columns", []) if c.get("source_attribute")}
        for i, identifier in enumerate(e["identifiers"]):
            cols = [mapping[a] for a in identifier["attributes"] if a in mapping]
            if len(cols) == len(identifier["attributes"]) and not _has_key(t, cols):
                t.setdefault("unique_constraints", []).append({
                    "name": _name("uq", t["name"], "identifier", i), "columns": cols})
                changes.append(f"Preserved identifier for {e['id']}: {', '.join(cols)}")
    # Add only the minimal functional dependency required by the validator.
    fds = data.setdefault("functional_dependencies", [])
    for t in tables:
        if not t.get("primary_key"):
            continue
        if any(f.get("table") == t["name"] for f in fds if isinstance(f, dict)):
            continue
        dependent = [c["name"] for c in t["columns"] if c["name"] not in t["primary_key"]]
        if dependent:
            fds.append({"table": t["name"], "determinant": list(t["primary_key"]),
                        "dependent": dependent, "note": "Primary key determines non-key columns"})
            changes.append(f"Added missing functional dependency for {t['name']}")
    return data, changes
