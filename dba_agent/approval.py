"""Stage 5B - explicit final approval.

Stage 5 is never completed automatically: only `python -m dba_agent approve` (after the checks below pass and the
user says yes) marks it complete and moves the session to the `sql` stage. The approval is bound to a fingerprint of
the design, so Stage 6 can verify it is generating SQL for exactly the approved design (require_approved_design).
Any later accepted revision invalidates the approval (done in revision.commit).
"""
import copy
import hashlib
import json

from . import design_model as dm
from .design_docs import DOC_FILES, LIMITATIONS, check_documents
from .errors import DBAAgentError
from .normalization_analysis import analyze_design
from .state import now_iso

MAX_LISTED = 15


class ApprovalError(DBAAgentError):
    """The design cannot be approved (or is not approved) - nothing was changed."""


def design_fingerprint(design):
    """SHA-256 of the design content. `meta` (timestamps/revision counter) is excluded on purpose, so restoring an
    earlier version gives the same fingerprint as that version had."""
    payload = {k: v for k, v in design.items() if k not in ("meta", "_revision")}
    return hashlib.sha256(json.dumps(payload, sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()


def _read(path):
    try:
        return path.read_text(encoding="utf-8")
    except OSError:
        return None


def check_approvable(session):
    """-> {"problems": [...] (block approval), "warnings": [...] (do not), "limitations": [...]}. No LLM, no writes."""
    d, problems, warnings = session.data, [], []
    design = d.get("design")
    if not design or not d.get("design_docs"):
        return {"problems": ["Stage 4 is not complete: there is no design to approve (run `resume`)."],
                "warnings": [], "limitations": list(LIMITATIONS)}
    if d.get("revision_pending"):
        problems.append("An interrupted revision is pending; run `revise` to finish it before approving.")
    try:
        dm.link_relationships(dm.validate_design(copy.deepcopy(design)))
    except DBAAgentError as e:
        problems.append(f"The design is not valid: {e}")
    out = session.output_dir
    on_disk = _read(out / "design.json")
    try:
        if on_disk is None or json.loads(on_disk) != design:
            problems.append("output/design.json is missing or differs from the saved design.")
    except json.JSONDecodeError:
        problems.append("output/design.json is not valid JSON.")
    docs = {n: _read(out / n) for n in DOC_FILES}
    missing = [n for n, t in docs.items() if t is None]
    if missing:
        problems.append("Missing documents: " + ", ".join(missing))
    elif not problems:
        problems += [f"Document check: {p}" for p in check_documents(design, docs)[:MAX_LISTED]]
    choice = d.get("dbms_choice") or {}
    if choice.get("selected_id") != design["dbms"]["id"]:
        problems.append(f"Saved DBMS selection ({choice.get('selected_id')}) differs from the design's DBMS "
                        f"({design['dbms']['id']}).")
    text = _read(out / "dbms-choice.md")
    if text is None:
        problems.append("dbms-choice.md is missing.")
    elif f"## Selected DBMS: {design['dbms']['name']}" not in text:
        problems.append(f"dbms-choice.md does not name {design['dbms']['name']} as the selected DBMS.")
    analysis = analyze_design(design)
    for name, a in analysis.items():
        if a["unjustified"]:
            problems.append(f"Table `{name}` is below 3NF according to the declared dependencies and has no "
                            f"justification in the design (add a justified denormalization or fix the table).")
        for f in a["findings"]:
            if f["form"] == "KEY":
                warnings.append(f"Table `{name}`: {f['message']}")
    if design["open_questions"]:
        warnings.append(f"{len(design['open_questions'])} open question(s) remain in assumptions.md.")
    return {"problems": problems, "warnings": warnings, "limitations": list(LIMITATIONS)}


def design_summary(session):
    """Short human-readable overview of the current design (used by `review` and `approve`)."""
    d = session.data
    design = d["design"]
    ents = [e["name"] for e in design["conceptual"]["entities"]]
    tabs = design["physical"]["tables"]
    lines = [f"Project: {design['project_name']}", f"DBMS: {design['dbms']['name']}",
             f"Entities ({len(ents)}): {', '.join(ents)}",
             f"Relationships: {len(design['conceptual']['relationships'])}",
             f"Tables ({len(tabs)}): {', '.join(t['name'] for t in tabs)}",
             f"Business rules: {len(design['business_rules'])}",
             f"Accepted revisions: {len(d.get('revisions', []))}",
             f"Fingerprint: {design_fingerprint(design)[:12]}",
             "Documents: " + ", ".join(DOC_FILES + ['dbms-choice.md', 'changelog.md']) + f"  (in {session.output_dir})"]
    ap = d.get("approval")
    lines.append(f"Approval: approved at {ap['approved_at']} (version {ap['design_version']})" if ap else "Approval: not approved yet")
    return lines


def approve(session):
    """Run the checks and record the approval. Raises ApprovalError (nothing changed) if the design is not approvable.
    Returns (approval record, newly_approved)."""
    d = session.data
    result = check_approvable(session)
    if result["problems"]:
        raise ApprovalError("The design cannot be approved yet:\n" + "\n".join(f"- {p}" for p in result["problems"]))
    fp = design_fingerprint(d["design"])
    ap = d.get("approval")
    if ap and ap.get("status") == "approved" and ap.get("design_fingerprint") == fp:
        if ap.get("artifact_hashes") is None:            # approval made before integrity hashes: re-verified above
            ap["artifact_hashes"] = artifact_hashes(session)
            session.save()
        return ap, False
    if session.current_stage != "revision":
        raise ApprovalError(f"Stage 5 is not active (current stage: {session.current_stage}).")
    ap = {"status": "approved", "approved_at": now_iso(), "design_version": len(d.get("revisions", [])),
          "design_fingerprint": fp, "dbms_id": d["design"]["dbms"]["id"],
          "normalization_warnings": result["warnings"], "limitations_acknowledged": result["limitations"],
          "artifact_hashes": artifact_hashes(session)}
    d["approval"] = ap
    d["revision_stage"] = {"status": "approved", "revisions_accepted": len(d.get("revisions", [])),
                           "note": "Approved explicitly by the user."}
    d["last_error"] = None
    session.complete_stage("revision", "sql")
    session.save()
    return ap, True


# ------------------------------------------------------------------ approved-design integrity (Stage 5B fix)
DBMS_CHOICE_MD = "dbms-choice.md"
GUARDED_FILES = ["design.json"] + DOC_FILES + [DBMS_CHOICE_MD]


def _sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def artifact_hashes(session):
    """SHA-256 of every guarded file on disk ({name: hex or None if missing}). Read-only."""
    out = {}
    for n in GUARDED_FILES:
        t = _read(session.output_dir / n)
        out[n] = None if t is None else _sha(t)
    return out


def integrity_problems(session):
    """Everything that makes the *approved* design untrustworthy, as actionable messages. Never repairs anything.

    Checked: approval record; approved fingerprint vs. the design in session state; pending revision; DBMS choice;
    design.json on disk (valid JSON, equal to the session design, same fingerprint); the four Stage 4 documents and
    dbms-choice.md (present, byte-identical to what was approved, and still consistent with the design)."""
    d = session.data
    ap = d.get("approval")
    if not ap or ap.get("status") != "approved":
        return ["The design has not been approved. Run `python -m dba_agent approve` first."]
    problems = []
    design = d.get("design")
    if not design:
        return ["The session has no design (Stage 4 is incomplete)."]
    fp = design_fingerprint(design)
    if ap.get("design_fingerprint") != fp:
        problems.append("The current design in the session differs from the approved version (it was revised or the "
                        "session state was edited); review and approve it again.")
    if d.get("revision_pending"):
        problems.append("A revision is pending; finish it with `revise`, then approve the result.")
    try:
        dm.link_relationships(dm.validate_design(copy.deepcopy(design)))
    except DBAAgentError as e:
        problems.append(f"The approved design is no longer valid: {e}")
        return problems
    choice = d.get("dbms_choice") or {}
    if choice.get("selected_id") != design["dbms"]["id"] or ap.get("dbms_id") not in (None, design["dbms"]["id"]):
        problems.append(f"DBMS mismatch: design={design['dbms']['id']}, saved choice={choice.get('selected_id')}, "
                        f"approved={ap.get('dbms_id')}.")
    out = session.output_dir
    raw = _read(out / "design.json")
    if raw is None:
        problems.append("output/design.json is missing (restore it from versions/ with `restore`, or re-run `revise`).")
    else:
        try:
            on_disk = json.loads(raw)
            if on_disk != design:
                problems.append("output/design.json was modified after approval (it differs from the approved design).")
            elif design_fingerprint(on_disk) != ap.get("design_fingerprint"):
                problems.append("output/design.json does not match the approved fingerprint.")
        except json.JSONDecodeError:
            problems.append("output/design.json is corrupted (not valid JSON).")
    hashes = ap.get("artifact_hashes")
    now = artifact_hashes(session)
    for n in GUARDED_FILES:
        if now[n] is None:
            problems.append(f"{n} is missing.")
        elif hashes is None:
            continue
        elif hashes.get(n) != now[n]:
            problems.append(f"{n} was modified after approval (its content no longer matches what was approved).")
    if hashes is None:
        problems.append("This approval predates file-integrity hashes; run `python -m dba_agent approve` again to "
                        "re-verify and re-record it (nothing is changed except the approval record).")
    docs = {n: _read(out / n) for n in DOC_FILES}
    if all(t is not None for t in docs.values()):
        problems += [f"Document check: {p}" for p in check_documents(design, docs)[:MAX_LISTED]]
    text = _read(out / DBMS_CHOICE_MD)
    if text is not None and f"## Selected DBMS: {design['dbms']['name']}" not in text:
        problems.append(f"{DBMS_CHOICE_MD} does not name {design['dbms']['name']} as the selected DBMS.")
    return problems


def verify_approved_design(session):
    """For Stage 6: -> (approval record, deep copy of the verified approved design). Raises ApprovalError listing every
    problem if anything about the approval or the files on disk is not trustworthy. Read-only."""
    problems = integrity_problems(session)
    if problems:
        raise ApprovalError("The approved design cannot be used for SQL generation:\n" +
                            "\n".join(f"- {p}" for p in problems))
    return session.data["approval"], copy.deepcopy(session.data["design"])


def require_approved_design(session):
    """Returns the approval record, or raises ApprovalError (see verify_approved_design)."""
    return verify_approved_design(session)[0]
