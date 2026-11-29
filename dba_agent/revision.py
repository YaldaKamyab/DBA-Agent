"""Stage 5A - revision engine.

A natural-language change request is interpreted by the LLM (one call, prompts/revision_*.md), which
returns the complete revised canonical design. Code then:

  1. validates the WHOLE candidate (design_model.validate_design + link_relationships, DBMS id/types, no-op check);
  2. computes what changed by diffing old and new design (the changelog never relies on the LLM's own claims
     about affected items);
  3. re-renders all four Stage 4 documents from the candidate (design_docs.render_all - never edited by hand),
     checks them in memory, writes them atomically, reads them back and runs check_documents again;
  4. writes changelog.md (rendered from the full revision history in session state) and commits
     design / history to session state.

design.json is the single source of truth. Failure at any point before the commit leaves design, documents and
history untouched; a failure while writing files restores the previous files. An interrupted revision is kept in
session.data["revision_pending"] (request + validated candidate) and finished by the next `revise` call.
"""
import copy
import json
import os
from pathlib import Path

from . import design_model as dm, versions
from .approval import design_fingerprint
from .design_docs import DOC_FILES, check_documents, design_warnings, render_all
from .errors import DBAAgentError, InvalidResponseError
from .normalization_analysis import analyze_design
from .stages import dbms as dbms_stage
from .stages.dbms import DBMS_IDS, DBMS_NAMES, dbms_id
from .stages.design import _dialect_notes
from .state import now_iso

CHANGELOG = "changelog.md"
DESIGN_JSON = "design.json"
DBMS_CHOICE_MD = "dbms-choice.md"
REGENERATED = [DESIGN_JSON] + DOC_FILES
CHANGE_TYPES = ("add_entity", "remove_entity", "add_attribute", "remove_attribute", "change_attribute",
                "change_cardinality", "add_relationship", "remove_relationship", "add_business_rule",
                "change_constraint", "switch_dbms", "other")
MAX_PROBLEMS = 15
_SECTIONS = ("conceptual", "physical", "business_rules", "assumptions", "open_questions")


class RevisionRejected(DBAAgentError):
    """The request was understood but cannot / should not be applied (design unchanged)."""


# ------------------------------------------------------------------ interpretation
def _strs(v):
    v = v if isinstance(v, list) else ([] if v in (None, "") else [v])
    return [str(x).strip() for x in v if str(x).strip()]


def build_candidate(current, response):
    """Assemble + validate the revised design from the LLM response. Raises InvalidResponseError
    (fed back to the LLM for a retry) or RevisionRejected (LLM says the request cannot be applied)."""
    if not isinstance(response, dict):
        raise InvalidResponseError("The answer must be a JSON object.")
    rev = response.get("revision")
    if not isinstance(rev, dict):
        raise InvalidResponseError("Missing 'revision' object (applicable, change_types, summary, rationale, ...).")
    if rev.get("applicable") is False:
        raise RevisionRejected("The request cannot be applied: " + (str(rev.get("reason") or "").strip() or "no reason given."))
    summary, rationale = str(rev.get("summary") or "").strip(), str(rev.get("rationale") or "").strip()
    if not summary or not rationale:
        raise InvalidResponseError("'revision.summary' and 'revision.rationale' are required.")
    types = [t for t in _strs(rev.get("change_types"))]
    bad = [t for t in types if t not in CHANGE_TYPES]
    if bad or not types:
        raise InvalidResponseError(f"'revision.change_types' must be a non-empty list of: {', '.join(CHANGE_TYPES)} (got {bad or 'nothing'}).")
    missing = [k for k in _SECTIONS if k not in response]
    if missing:
        raise InvalidResponseError(f"Missing design sections: {', '.join(missing)}. Return the COMPLETE revised design.")
    cand = copy.deepcopy(current)
    for k in _SECTIONS:
        cand[k] = copy.deepcopy(response[k])
    new_dbms = response.get("dbms") or current["dbms"]
    if not isinstance(new_dbms, dict):
        raise InvalidResponseError("'dbms' must be an object {id, name}.")
    new_id = dbms_id(new_dbms.get("id"))                       # InvalidResponseError for unknown ids
    cand["dbms"] = {"id": new_id, "name": DBMS_NAMES[new_id]}
    switched = new_id != current["dbms"]["id"]
    if switched and "switch_dbms" not in types:
        raise InvalidResponseError("'dbms' changed but 'switch_dbms' is not in revision.change_types (or the DBMS changed by mistake).")
    if "switch_dbms" in types and not switched:
        raise InvalidResponseError("'switch_dbms' was reported but 'dbms.id' is unchanged; set the new DBMS and rewrite all types.")
    cand = dm.link_relationships(dm.validate_design(cand))     # whole-design check (types are checked for cand's DBMS)
    if switched:
        _check_dbms_switch(current, cand)
        if cand["physical"] == current["physical"] and cand["assumptions"] == current["assumptions"]:
            raise InvalidResponseError("A DBMS switch must rewrite the physical design (data types, identity/auto-increment, "
                                       "CHECK expressions, indexes) and record dialect assumptions; only the DBMS name changed.")
    if _core(cand) == _core(current):
        raise InvalidResponseError("The returned design is identical to the current design; the requested change was not applied.")
    cand["_revision"] = {"change_types": types, "summary": summary, "rationale": rationale,
                         "assumptions": _strs(rev.get("assumptions")), "warnings": _strs(rev.get("warnings"))}
    return cand


def _core(design):
    return {k: design[k] for k in ("dbms", "conceptual", "physical", "business_rules", "assumptions", "open_questions")}


def _check_dbms_switch(old, new):
    """After a switch no column may keep a type spelled only in ANOTHER supported DBMS (e.g. SERIAL/JSONB left in a
    SQL Server design), and a switch must not silently drop business rules. (Type validity for the new DBMS itself
    and foreign-key type compatibility are already checked by dm.validate_design.)"""
    errs = [f"{t['name']}.{c['name']}: type {c['data_type']!r} is not a {new['dbms']['name']} type."
            for t in new["physical"]["tables"] for c in t["columns"] if _foreign_type(c["data_type"], new["dbms"]["id"])]
    if errs:
        raise InvalidResponseError("DBMS switch is incomplete:\n" + "\n".join(f"- {e}" for e in errs[:MAX_PROBLEMS]))
    lost = {r["id"] for r in old["business_rules"]} - {r["id"] for r in new["business_rules"]}
    if lost:
        raise InvalidResponseError(f"A DBMS switch must not remove business rules (removed: {', '.join(sorted(lost))}).")


# type spellings that exist ONLY in one dialect (not valid in the other supported ones)
_ONLY = {"postgresql": ("serial", "bigserial", "smallserial", "timestamptz", "jsonb", "bytea"),
         "mysql_mariadb": ("mediumint", "longtext", "mediumtext", "enum(", "datetime("),
         "sql_server": ("nvarchar", "nchar", "ntext", "uniqueidentifier", "datetime2", "datetimeoffset")}


def _foreign_type(data_type, dbms):
    """True when the type is spelled the way only a DIFFERENT supported DBMS spells it."""
    t = data_type.strip().lower()
    if dbms == "sqlite":
        return False
    mine = _ONLY.get(dbms, ())
    if any(t.startswith(w) for w in mine):
        return False
    if "unsigned" in t and dbms != "mysql_mariadb":
        return True
    return any(t.startswith(w) for other, ws in _ONLY.items() if other != dbms for w in ws)


# ------------------------------------------------------------------ diff
def _named(items, key="name"):
    return {i[key]: i for i in items}


def _constraints(design):
    out = {}
    for t in design["physical"]["tables"]:
        if t["primary_key"]:
            out[t["primary_key_name"]] = ("primary key", t["name"], t["primary_key"])
        for fk in t["foreign_keys"]:
            out[fk["name"]] = ("foreign key", t["name"], [fk["columns"], fk["ref_table"], fk["ref_columns"],
                                                         fk["on_delete"], fk["on_update"]])
        for u in t["unique_constraints"]:
            out[u["name"]] = ("unique", t["name"], u["columns"])
        for c in t["check_constraints"]:
            out[c["name"]] = ("check", t["name"], c["expression"])
        for i in t["indexes"]:
            out[i["name"]] = ("index", t["name"], [i["columns"], i["unique"]])
    return out


def diff_designs(old, new):
    """Deterministic description of what a revision changed (used for the changelog)."""
    def section(a, b, key="id"):
        am, bm = _named(a, key), _named(b, key)
        return {"added": sorted(set(bm) - set(am)), "removed": sorted(set(am) - set(bm)),
                "modified": sorted(k for k in set(am) & set(bm) if am[k] != bm[k])}
    oe, ne = old["conceptual"]["entities"], new["conceptual"]["entities"]
    ents = section(oe, ne)
    attr_changes = {}
    for eid in ents["modified"]:
        oa, na = _named(next(e for e in oe if e["id"] == eid)["attributes"]), _named(next(e for e in ne if e["id"] == eid)["attributes"])
        attr_changes[eid] = {"added": sorted(set(na) - set(oa)), "removed": sorted(set(oa) - set(na)),
                             "modified": sorted(k for k in set(oa) & set(na) if oa[k] != na[k])}
    rels = section(old["conceptual"]["relationships"], new["conceptual"]["relationships"])
    rel_detail = {}
    orl, nrl = _named(old["conceptual"]["relationships"], "id"), _named(new["conceptual"]["relationships"], "id")
    for rid in rels["modified"]:
        rel_detail[rid] = {"from": _rel_text(orl[rid]), "to": _rel_text(nrl[rid])}
    tabs = section(old["physical"]["tables"], new["physical"]["tables"], "name")
    cols = {}
    ot, nt = _named(old["physical"]["tables"]), _named(new["physical"]["tables"])
    for tn in tabs["modified"]:
        oc, nc = _named(ot[tn]["columns"]), _named(nt[tn]["columns"])
        ch = {"added": sorted(set(nc) - set(oc)), "removed": sorted(set(oc) - set(nc)),
              "modified": sorted(k for k in set(oc) & set(nc) if oc[k] != nc[k])}
        if any(ch.values()):
            cols[tn] = ch
    oc_, nc_ = _constraints(old), _constraints(new)
    cons = {"added": sorted(set(nc_) - set(oc_)), "removed": sorted(set(oc_) - set(nc_)),
            "modified": sorted(k for k in set(oc_) & set(nc_) if oc_[k] != nc_[k])}
    rules = section(old["business_rules"], new["business_rules"])
    return {"entities": ents, "attributes": attr_changes, "relationships": rels, "relationship_detail": rel_detail,
            "tables": tabs, "columns": cols, "constraints": cons, "business_rules": rules,
            "constraint_info": {n: {"kind": (nc_.get(n) or oc_.get(n))[0], "table": (nc_.get(n) or oc_.get(n))[1]}
                                for n in cons["added"] + cons["removed"] + cons["modified"]},
            "assumptions_added": sorted({a["id"] for a in new["assumptions"]} - {a["id"] for a in old["assumptions"]}),
            "dbms": ({"from": old["dbms"]["name"], "to": new["dbms"]["name"]} if old["dbms"]["id"] != new["dbms"]["id"] else None)}


def _rel_text(r):
    return ", ".join(f"{p['entity']}{('/' + p['role']) if p.get('role') else ''} {dm.cardinality_text(p['cardinality'])}"
                     for p in r["participants"]) + f" ({r['type']})"


# ------------------------------------------------------------------ preview (Stage 5B)
ADD_ONLY_TYPES = {"add_entity", "add_attribute", "add_relationship", "add_business_rule", "switch_dbms"}
MAX_PREVIEW_ITEMS = 12


def unexpected_removals(types, diff):
    """Things a revision removed although its declared change types only ADD things (or switch the DBMS).
    Catches e.g. 'add pet weight' that silently drops an owner's phone number."""
    if not set(types) <= ADD_ONLY_TYPES:
        return []
    out = [f"entity `{x}`" for x in diff["entities"]["removed"]]
    out += [f"attribute `{e}.{a}`" for e, ch in diff["attributes"].items() for a in ch["removed"]]
    out += [f"relationship `{x}`" for x in diff["relationships"]["removed"]]
    out += [f"table `{x}`" for x in diff["tables"]["removed"]]
    out += [f"column `{t}.{c}`" for t, ch in diff["columns"].items() for c in ch["removed"]]
    out += [f"business rule `{x}`" for x in diff["business_rules"]["removed"]]
    return out


# What each declared change type is EXPECTED to touch. Anything outside the union of the declared types' scopes is
# reported as "possibly out of scope". This is a heuristic on the declared change types, NOT proof of the user's intent:
# a flagged change may be perfectly legitimate, and an unflagged one may still be unwanted - the user decides.
_ALL_CONSTRAINTS = {"constraint+", "constraint-", "constraint~"}
SCOPE = {
    "add_entity": {"entity+", "relationship+", "rule+", "rule~", "constraint+"},
    "remove_entity": {"entity-", "attribute-", "relationship-", "relationship~", "rule-", "rule~"} | _ALL_CONSTRAINTS,
    "add_attribute": {"attribute+", "rule+", "rule~", "constraint+", "constraint~"},
    "remove_attribute": {"attribute-", "rule-", "rule~", "constraint-", "constraint~"},
    "change_attribute": {"attribute~", "rule~", "constraint~", "constraint+", "constraint-"},
    "change_cardinality": {"relationship~", "rule~"} | _ALL_CONSTRAINTS,
    "add_relationship": {"relationship+", "rule+", "rule~", "constraint+"},
    "remove_relationship": {"relationship-", "rule-", "rule~", "constraint-", "constraint~"},
    "add_business_rule": {"rule+", "rule~", "constraint+", "constraint~"},
    "change_constraint": {"rule~", "rule+", "attribute~"} | _ALL_CONSTRAINTS,
    "switch_dbms": {"dbms", "rule~"} | _ALL_CONSTRAINTS,
}
_VERB = {"+": "added", "-": "removed", "~": "modified"}


def _observed(diff):
    """[(category code, human text)] for every difference the deterministic diff found."""
    out = []
    if diff["dbms"]:
        out.append(("dbms", f"DBMS {diff['dbms']['from']} -> {diff['dbms']['to']}"))
    for k, sign in (("added", "+"), ("removed", "-"), ("modified", "~")):
        out += [(f"entity{sign}", f"{_VERB[sign]} entity `{x}`") for x in diff["entities"][k] if k != "modified"]
        out += [(f"relationship{sign}", f"{_VERB[sign]} relationship `{x}`") for x in diff["relationships"][k]]
        out += [(f"rule{sign}", f"{_VERB[sign]} business rule `{x}`") for x in diff["business_rules"][k]]
        out += [(f"constraint{sign}", f"{_VERB[sign]} {diff['constraint_info'][x]['kind']} `{x}` on `{diff['constraint_info'][x]['table']}`")
                for x in diff["constraints"][k]]
    for e, ch in diff["attributes"].items():
        for k, sign in (("added", "+"), ("removed", "-"), ("modified", "~")):
            out += [(f"attribute{sign}", f"{_VERB[sign]} attribute `{e}.{a}`") for a in ch[k]]
    return out


def suspicious_changes(types, diff, skip_removals=False):
    """Changes outside the likely scope of the declared change types (see SCOPE). [] when no scope can be inferred
    (`other`, unknown types). skip_removals: removals already reported by unexpected_removals()."""
    types = list(types)
    if not types or "other" in types or any(t not in SCOPE for t in types):
        return []
    allowed = set().union(*(SCOPE[t] for t in types))
    found = [text for code, text in _observed(diff) if code not in allowed]
    if skip_removals:
        dup = ("removed entity", "removed attribute", "removed relationship", "removed business rule")
        found = [t for t in found if not t.startswith(dup)]
    return found


def _brief(d, keys):
    return ", ".join(f"{k}: {d.get(k)}" for k in keys if k in d)


def _changed_keys(a, b):
    return "; ".join(f"{k}: {a.get(k)!r} -> {b.get(k)!r}" for k in sorted(set(a) | set(b)) if a.get(k) != b.get(k))[:200]


def detail_lines(old, new, diff):
    """Deterministic, human-readable list of what differs between two designs (no LLM involved)."""
    L = []

    def add(text):
        L.append("  " + text)

    if diff["dbms"]:
        add(f"DBMS: {diff['dbms']['from']} -> {diff['dbms']['to']}")
    for k in ("added", "removed"):
        for x in diff["entities"][k]:
            add(f"{'+' if k == 'added' else '-'} entity {x}")
    oe, ne = _named(old["conceptual"]["entities"], "id"), _named(new["conceptual"]["entities"], "id")
    for eid, ch in diff["attributes"].items():
        oa, na = _named(oe[eid]["attributes"]), _named(ne[eid]["attributes"])
        for a in ch["added"]:
            add(f"+ attribute {eid}.{a} ({_brief(na[a], ('type', 'required', 'unique'))})")
        for a in ch["removed"]:
            add(f"- attribute {eid}.{a} ({_brief(oa[a], ('type', 'required', 'unique'))})")
        for a in ch["modified"]:
            add(f"~ attribute {eid}.{a}: {_changed_keys(oa[a], na[a])}")
    orl, nrl = _named(old["conceptual"]["relationships"], "id"), _named(new["conceptual"]["relationships"], "id")
    for rid in diff["relationships"]["added"]:
        add(f"+ relationship {rid}: {_rel_text(nrl[rid])}")
    for rid in diff["relationships"]["removed"]:
        add(f"- relationship {rid}: {_rel_text(orl[rid])}")
    for rid, ch in diff["relationship_detail"].items():
        add(f"~ relationship {rid}: {ch['from']} -> {ch['to']}")
    ot, nt = _named(old["physical"]["tables"]), _named(new["physical"]["tables"])
    for t in diff["tables"]["added"]:
        add(f"+ table {t} ({len(nt[t]['columns'])} columns)")
    for t in diff["tables"]["removed"]:
        add(f"- table {t}")
    for t, ch in diff["columns"].items():
        oc, nc = _named(ot[t]["columns"]), _named(nt[t]["columns"])
        for c in ch["added"]:
            add(f"+ column {t}.{c} ({nc[c]['data_type']}{'' if nc[c].get('nullable', True) is False else ', nullable'})")
        for c in ch["removed"]:
            add(f"- column {t}.{c} ({oc[c]['data_type']})")
        if diff["dbms"]:
            continue
        for c in ch["modified"]:
            add(f"~ column {t}.{c}: {_changed_keys(oc[c], nc[c])}")
    if diff["dbms"]:
        n = sum(len(ch["modified"]) for ch in diff["columns"].values())
        add(f"~ {n} column definition(s) changed to the new dialect (types, defaults, identity columns)")
    for k, sign in (("added", "+"), ("removed", "-"), ("modified", "~")):
        for c in diff["constraints"][k]:
            info = diff["constraint_info"][c]
            add(f"{sign} {info['kind']} {c} on {info['table']}")
    for k, sign in (("added", "+"), ("removed", "-"), ("modified", "~")):
        for r in diff["business_rules"][k]:
            add(f"{sign} business rule {r}")
    if len(L) > MAX_PREVIEW_ITEMS * 4:
        L = L[:MAX_PREVIEW_ITEMS * 4] + [f"  ... and {len(L) - MAX_PREVIEW_ITEMS * 4} more change(s)"]
    return L


def build_preview(current, cand, record):
    """Proposed-change summary + deterministic diff shown BEFORE anything is committed."""
    a = record["affected"]
    lines = [f"Request: {record['request']}", f"Proposed change: {record['summary']}", f"Why: {record['rationale']}",
             f"Change types: {', '.join(record['change_types'])}", "",
             "Differences between the current design and the proposal (computed by code, not by the LLM):"]
    lines += detail_lines(current, cand, a) or ["  (no structural differences)"]
    if record.get("unexpected_removals"):
        lines += ["", "!! CHECK CAREFULLY: this request only adds things, but the proposal also REMOVES: " +
                  ", ".join(record["unexpected_removals"]) + ". Reject it unless that is what you want."]
    if record.get("suspicious_changes"):
        lines += ["", "!! POSSIBLY OUT OF SCOPE: these changes go beyond what the declared change types "
                  f"({', '.join(record['change_types'])}) normally touch: " + "; ".join(record["suspicious_changes"]) +
                  ". This is a heuristic, not proof of what you intended - accept only if you want all of them."]
    for t in record["assumptions"]:
        lines.append(f"ASSUMPTION: {t}")
    for w in record["warnings"]:
        lines.append(f"WARNING: {w}")
    lines += ["", "Files that would be regenerated: " + ", ".join(record["files_regenerated"] + [CHANGELOG])]
    return "\n".join(lines)


def _make_record(number, request, meta, current, cand, files):
    diff = diff_designs(current, cand)
    old_warn = set(design_warnings(current))
    norm_warn = design_warnings(cand, analyze_design(cand))
    new_norm = [w for w in norm_warn if w not in old_warn]
    unexpected = unexpected_removals(meta["change_types"], diff)
    suspicious = suspicious_changes(meta["change_types"], diff, skip_removals=bool(unexpected))
    warns = list(meta["warnings"]) + new_norm
    if unexpected:
        warns.append("Possible unintended removal(s) for a request that only adds things: " + ", ".join(unexpected))
    if suspicious:
        warns.append("Possibly out-of-scope change(s): " + "; ".join(suspicious))
    return {"number": number, "timestamp": now_iso(), "request": request, "change_types": meta["change_types"],
            "suspicious_changes": suspicious,
            "summary": meta["summary"], "rationale": meta["rationale"], "affected": diff,
            "files_regenerated": list(files), "unexpected_removals": unexpected,
            "assumptions": meta["assumptions"] + [f"{x['id']}: {x['text']}" for x in cand["assumptions"]
                                                  if x["id"] in diff["assumptions_added"]],
            "warnings": warns,
            "checks": {"design_valid": True, "documents_consistent": True, "normalization_warnings": norm_warn}}


# ------------------------------------------------------------------ changelog
def _items(label, d, extra=None):
    parts = []
    for k in ("added", "removed", "modified"):
        if d.get(k):
            parts.append(f"{k}: " + ", ".join(f"`{x}`" for x in d[k]))
    return f"- {label}: " + ("; ".join(parts) if parts else "none")


def render_changelog(revisions):
    out = ["# Changelog", "",
           "Accepted revisions of the design, newest last. Every entry lists what changed (computed by comparing "
           "`design.json` before and after), why, and which files were regenerated.", ""]
    if not revisions:
        out.append("_No revisions yet._")
    for r in revisions:
        a = r["affected"]
        out += [f"## Revision {r['number']} - {r['timestamp']}", "",
                f"**Request:** {r['request']}", "",
                f"**Change types:** {', '.join(r['change_types'])}", "",
                f"**What changed:** {r['summary']}", "", f"**Why:** {r['rationale']}", "",
                "**Affected elements**", ""]
        if a.get("dbms"):
            out.append(f"- DBMS: {a['dbms']['from']} -> {a['dbms']['to']} (all column types and dialect-specific constraints revisited)")
        out.append(_items("Entities", a["entities"]))
        for eid, ch in a["attributes"].items():
            out.append(f"  - attributes of `{eid}`: " + "; ".join(f"{k} " + ", ".join(f"`{x}`" for x in v) for k, v in ch.items() if v))
        out.append(_items("Relationships", a["relationships"]))
        for rid, ch in a["relationship_detail"].items():
            out.append(f"  - `{rid}`: {ch['from']} -> {ch['to']}")
        out.append(_items("Tables", a["tables"]))
        for tn, ch in a["columns"].items():
            out.append(f"  - columns of `{tn}`: " + "; ".join(f"{k} " + ", ".join(f"`{x}`" for x in v) for k, v in ch.items() if v))
        out.append(_items("Constraints and indexes", a["constraints"]))
        out.append(_items("Business rules", a["business_rules"]))
        if r.get("approval_invalidated"):
            out.append("- Earlier approval of the design was invalidated by this revision (approve again after review).")
        out += ["", "**Files regenerated:** " + ", ".join(f"`{f}`" for f in r["files_regenerated"]) + f", `{CHANGELOG}`", ""]
        out.append("**Assumptions introduced:** " + ("; ".join(r["assumptions"]) if r["assumptions"] else "none"))
        out.append("")
        out.append("**Warnings:** " + ("; ".join(r["warnings"]) if r["warnings"] else "none"))
        out.append("")
        chk = r["checks"]
        out.append(f"**Checks:** design validated; documents consistent with design.json: "
                   f"{'yes' if chk['documents_consistent'] else 'NO'}; normalization re-run "
                   f"({len(chk['normalization_warnings'])} warning(s) in total).")
        out.append("")
    return "\n".join(out).rstrip() + "\n"


# ------------------------------------------------------------------ files
def _atomic_write(path, text):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text, encoding="utf-8")
    os.replace(tmp, path)


def _snapshot(out_dir, names):
    return {n: ((out_dir / n).read_text(encoding="utf-8") if (out_dir / n).is_file() else None) for n in names}


def _restore(out_dir, snap):
    for n, text in snap.items():
        p = out_dir / n
        if text is None:
            if p.exists():
                p.unlink()
        else:
            _atomic_write(p, text)


def _public(design):
    return {k: v for k, v in design.items() if k != "_revision"}


def _history(session):
    return session.data.setdefault("revisions", [])


# ------------------------------------------------------------------ commit
def _read(path):
    return path.read_text(encoding="utf-8") if path.is_file() else None


def commit(session, pending):
    """Write all files for the pending revision and commit it to session state. Idempotent: safe to call again
    after an interruption (files are deterministic; the history entry is added only once).

    Stage 5B additions: a DBMS switch also rewrites dbms-choice.md and state["dbms_choice"] (pending["dbms_choice"]);
    a snapshot of the new version is saved; an existing approval is invalidated."""
    d = session.data
    cand = pending["candidate"]
    record = pending["record"]
    new_choice = pending.get("dbms_choice")
    out_dir = session.output_dir
    record["approval_invalidated"] = bool(d.get("approval"))
    history = [r for r in _history(session) if r["number"] != record["number"]] + [record]
    docs = render_all(cand)
    problems = check_documents(cand, docs)               # in-memory check before touching any file
    if problems:
        raise InvalidResponseError("Regenerated documents are not consistent with the revised design:\n" +
                                   "\n".join(f"- {p}" for p in problems[:MAX_PROBLEMS]), retryable=False)
    names = REGENERATED + ([DBMS_CHOICE_MD] if new_choice else []) + [CHANGELOG]
    snap = _snapshot(out_dir, names)
    try:
        texts = {DESIGN_JSON: json.dumps(cand, indent=2, ensure_ascii=False) + "\n", **docs,
                 CHANGELOG: render_changelog(history)}
        if new_choice:
            texts[DBMS_CHOICE_MD] = dbms_stage.render_markdown(
                new_choice, d.get("requirements"), (d.get("intake") or {}).get("project_name") or cand["project_name"])
        for n in names:
            _atomic_write(out_dir / n, texts[n])
        on_disk = _snapshot(out_dir, DOC_FILES)
        problems = check_documents(cand, on_disk)       # and again from disk
        if problems:
            raise InvalidResponseError("Documents written to disk are not consistent with the revised design:\n" +
                                       "\n".join(f"- {p}" for p in problems[:MAX_PROBLEMS]), retryable=False)
        if json.loads((out_dir / DESIGN_JSON).read_text(encoding="utf-8")) != cand:
            raise InvalidResponseError("design.json on disk differs from the revised design.", retryable=False)
        vtexts = dict(texts)
        vtexts.setdefault(DBMS_CHOICE_MD, _read(out_dir / DBMS_CHOICE_MD))
        versions.write_version(session, record["number"], vtexts, {
            "timestamp": record["timestamp"], "request": record["request"], "summary": record["summary"],
            "dbms_choice": new_choice or d.get("dbms_choice"), "design_fingerprint": design_fingerprint(cand)})
    except Exception:
        _restore(out_dir, snap)
        raise
    # commit point: state now matches the files
    d["design"] = cand
    if new_choice:
        d["dbms_choice"] = new_choice
    d["revisions"] = history
    d.pop("revision_pending", None)
    files = d.setdefault("output_files", [])
    for n in names:
        if n not in files:
            files.append(n)
    d["design_docs"] = {"validated_at": now_iso(), "files": list(REGENERATED), "warnings": design_warnings(cand)}
    d["revision_stage"] = {"status": "in_progress", "revisions_accepted": len(history),
                           "note": "Stage 5 stays incomplete until the user approves the design (`approve`)."}
    if d.get("approval"):                                # any accepted revision invalidates the approval
        old = d.pop("approval")
        d.setdefault("approval_history", []).append(dict(old, status="invalidated", invalidated_at=now_iso(),
                                                         invalidated_by_revision=record["number"]))
        for done in ("revision", "sql"):                 # SQL files of the old design must not stay "complete"
            if done in d.get("completed_stages", []):
                d["completed_stages"].remove(done)
        if d.get("sql_stage"):
            d["sql_stage"]["status"] = "stale"
            d["sql_stage"]["note"] = "Invalidated by an accepted revision: regenerate schema.sql and seed.sql after approval."
        d["current_stage"] = "revision"
    d["last_error"] = None
    session.save()
    return record


def finish_pending(session):
    """Complete an interrupted revision (state has a validated candidate but the commit never finished)."""
    pending = session.data.get("revision_pending")
    if not pending:
        return None
    return commit(session, pending)


def ensure_current_version(session):
    """Make sure the CURRENT design has a snapshot (v000 for the original design; also covers sessions revised
    before snapshots existed). Called while state and files agree."""
    d = session.data
    number = len(_history(session))
    if versions.has_version(session, number) or not d.get("design"):
        return
    out = session.output_dir
    texts = {n: _read(out / n) for n in [DESIGN_JSON, CHANGELOG, DBMS_CHOICE_MD] + DOC_FILES}
    versions.write_version(session, number, texts, {
        "timestamp": now_iso(), "request": "", "summary": "Initial design" if number == 0 else f"Revision {number}",
        "dbms_choice": d.get("dbms_choice"), "design_fingerprint": design_fingerprint(d["design"])})


# ------------------------------------------------------------------ main entry
# Three separate steps (Stage 5B, library-level safety):
#   1. propose()          - ask the LLM, validate, diff, build the preview. WRITES NOTHING to design/documents/history.
#   2. accept()/reject()  - the review decision. A proposal flagged as suspicious needs acknowledge_suspicious=True.
#   3. commit_accepted()  - write files + commit. Refuses a proposal that was not accepted (or is stale).
# revise() = all three in one call, for the CLI and for tests; its `confirm` callback is the review step.
class Proposal:
    """A fully validated but NOT yet committed revision."""

    def __init__(self, request, candidate, record, preview, dbms_choice, base_fingerprint):
        self.request, self.candidate, self.record, self.preview = request, candidate, record, preview
        self.dbms_choice, self.base_fingerprint = dbms_choice, base_fingerprint
        self.status = "proposed"                      # proposed -> accepted -> committed   (or rejected)

    @property
    def suspicious(self):
        return list(self.record.get("unexpected_removals") or []) + list(self.record.get("suspicious_changes") or [])

    @property
    def needs_explicit_confirmation(self):
        return bool(self.suspicious)


def _note_failure(session, request, e):
    d = session.data
    pend = d.get("revision_pending")
    if isinstance(e, RevisionRejected) or not pend:
        d.pop("revision_pending", None)
    if isinstance(e, InvalidResponseError) and pend and not isinstance(e, RevisionRejected):
        d.pop("revision_pending", None)             # candidate failed consistency checks: discard, never retry blindly
    d.setdefault("revision_failures", []).append({"timestamp": now_iso(), "request": request, "error": str(e)})
    d["last_error"] = {"stage": "revision", "message": str(e)}
    session.save()


def propose(session, llm, prompts, request):
    """Step 1. Returns a Proposal; the design, documents and history are not touched (an interrupted earlier revision,
    if any, is finished first)."""
    d = session.data
    request = (request or "").strip()
    if not request:
        raise RevisionRejected("Empty change request.")
    if not d.get("design") or not d.get("design_docs"):
        raise InvalidResponseError("Stage 4 must be completed before revisions (no design yet).", retryable=False)
    try:
        if d.get("revision_pending"):                    # resume an interrupted revision first
            finish_pending(session)
        current = d["design"]
        dm.link_relationships(dm.validate_design(current))      # the base must be valid
        ensure_current_version(session)
        number = len(_history(session)) + 1
        shown = {k: v for k, v in current.items() if k not in ("meta", "requirement_gaps")}
        system = prompts.render("revision_system")
        user = prompts.render(
            "revision_user", dbms_ids=", ".join(f"{i} ({DBMS_NAMES[i]})" for i in DBMS_IDS),
            dialects="\n".join(f"### {DBMS_NAMES[i]} ({i})\n{_dialect_notes(prompts, i)}" for i in DBMS_IDS),
            dbms_name=current["dbms"]["name"], design=json.dumps(shown, indent=2, ensure_ascii=False), request=request)
        cand = llm.complete_json(f"revision:{number}", system, user, validator=lambda r: build_candidate(current, r))
        meta = cand.pop("_revision")
        switched = cand["dbms"]["id"] != current["dbms"]["id"]
        files = list(REGENERATED) + ([DBMS_CHOICE_MD] if switched else [])
        record = _make_record(number, request, meta, current, cand, files)
        cand["meta"] = dict(cand.get("meta") or {}, last_revision=number, revised_at=record["timestamp"])
        new_choice = None
        if switched and d.get("dbms_choice"):
            new_choice = dbms_stage.apply_override(d["dbms_choice"], cand["dbms"]["id"], request, meta["rationale"],
                                                   number, record["timestamp"])
        return Proposal(request, cand, record, build_preview(current, cand, record), new_choice, design_fingerprint(current))
    except Exception as e:
        _note_failure(session, request, e)
        raise


def accept(proposal, acknowledge_suspicious=False):
    """Step 2 (yes). A proposal with suspicious/out-of-scope changes can only be accepted with
    acknowledge_suspicious=True, i.e. after a person has seen the preview and explicitly confirmed it."""
    if proposal.status != "proposed":
        raise RevisionRejected(f"Proposal is already {proposal.status}.")
    if proposal.needs_explicit_confirmation and not acknowledge_suspicious:
        raise RevisionRejected("This proposal contains possibly unintended changes (" + "; ".join(proposal.suspicious) +
                               ") and needs explicit confirmation after reviewing the preview.")
    proposal.status = "accepted"
    return proposal


def reject(session, proposal, reason="declined by the user"):
    """Step 2 (no). Nothing was written; only a rejection note is saved."""
    proposal.status = "rejected"
    session.data.setdefault("revision_rejections", []).append(
        {"timestamp": now_iso(), "request": proposal.request, "summary": proposal.record["summary"], "reason": reason})
    session.data["last_error"] = None
    session.save()


def commit_accepted(session, proposal):
    """Step 3. Writes all files and commits. Refuses anything that was not accepted, or whose base design changed."""
    d = session.data
    if proposal.status != "accepted":
        raise RevisionRejected(f"Only an accepted proposal can be committed (this one is {proposal.status}).")
    if not d.get("design") or design_fingerprint(d["design"]) != proposal.base_fingerprint:
        raise RevisionRejected("The design changed after this proposal was made; propose the change again.")
    try:
        d["revision_pending"] = {"candidate": proposal.candidate, "record": proposal.record,
                                 "dbms_choice": proposal.dbms_choice, "accepted": True}   # saved first: resumable
        session.save()
        record = commit(session, d["revision_pending"])
        proposal.status = "committed"
        return record
    except Exception as e:
        _note_failure(session, proposal.request, e)
        raise


def revise(session, llm, prompts, request, confirm=None, allow_suspicious=False):
    """propose -> review -> commit in one call. Returns the revision record, or None if the user declined it.

    confirm: callable(preview_text, record) -> bool; it IS the review step and runs after the proposal is fully
    validated and BEFORE anything is written. False -> proposal discarded, design/documents/history unchanged.
    confirm=None is the unattended/programmatic mode (tests, scripts): ordinary proposals are committed, but a
    proposal flagged as suspicious is refused (RevisionRejected) unless allow_suspicious=True. Interactive use must
    pass a confirm callback (the CLI always does)."""
    d = session.data
    if not (request or "").strip() and d.get("revision_pending"):
        return finish_pending(session)                     # `revise` with no request finishes an interrupted one
    proposal = propose(session, llm, prompts, request)
    if confirm is not None:
        ok = bool(confirm(proposal.preview, proposal.record))
        acknowledged = ok                                  # the callback saw the full preview incl. warnings
    else:
        ok, acknowledged = True, allow_suspicious
    if not ok:
        reject(session, proposal)
        return None                                        # nothing was written; last valid design preserved
    try:
        accept(proposal, acknowledge_suspicious=acknowledged)
    except RevisionRejected as e:
        _note_failure(session, proposal.request, e)
        raise
    return commit_accepted(session, proposal)


# ------------------------------------------------------------------ restore an earlier version
def restore_version(session, number, confirm=None):
    """Make an earlier snapshot the current design again. This is committed as a NEW revision (history, changelog
    and snapshots only grow; an existing approval is invalidated). Returns the record, or None if declined."""
    d = session.data
    if not d.get("design") or not d.get("design_docs"):
        raise InvalidResponseError("Stage 4 must be completed before versions can be restored.", retryable=False)
    if d.get("revision_pending"):
        finish_pending(session)
    ensure_current_version(session)
    current_number = len(_history(session))
    if number == current_number:
        raise RevisionRejected(f"Version {number} is already the current version.")
    vmeta, old_design, old_choice = versions.load_version(session, number)
    cand = dm.link_relationships(dm.validate_design(copy.deepcopy(old_design)))
    new_number = current_number + 1
    meta = {"change_types": ["other"], "summary": f"Restored version {number}",
            "rationale": f"The user restored version {number} ({vmeta.get('summary') or 'no description'}).",
            "assumptions": [], "warnings": []}
    record = _make_record(new_number, f"restore version {number}", meta, d["design"], cand,
                          list(REGENERATED) + ([DBMS_CHOICE_MD] if old_choice else []))
    record["restored_from"] = number
    cand["meta"] = dict(cand.get("meta") or {}, last_revision=new_number, revised_at=record["timestamp"])
    if confirm is not None and not confirm(build_preview(d["design"], cand, record), record):
        return None
    d["revision_pending"] = {"candidate": cand, "record": record, "dbms_choice": old_choice}
    session.save()
    try:
        return commit(session, d["revision_pending"])
    except Exception:
        d.pop("revision_pending", None)
        session.save()
        raise
