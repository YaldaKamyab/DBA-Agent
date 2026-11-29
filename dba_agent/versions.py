"""Recoverable design versions (Stage 5B).

sessions/<id>/versions/v000/, v001/, ...   one folder per accepted revision (v000 = the design before the first
revision). Each folder holds copies of design.json, the four documents, dbms-choice.md, changelog.md and meta.json
(which also keeps the saved DBMS choice). Version N = the state after accepted revision N, so restoring a version
is just "commit that snapshot as a new revision" (see revision.restore_version) - history is never rewritten.
"""
import json
from pathlib import Path

from .errors import DBAAgentError

META = "meta.json"


def version_dir(session, number):
    return session.root / "versions" / f"v{number:03d}"


def has_version(session, number):
    return (version_dir(session, number) / META).is_file()


def write_version(session, number, texts, meta):
    """texts: {filename: text or None}; meta: JSON-able dict. Overwrites an existing snapshot of that number."""
    folder = version_dir(session, number)
    folder.mkdir(parents=True, exist_ok=True)
    for name, text in texts.items():
        if text is not None:
            (folder / name).write_text(text, encoding="utf-8")
    (folder / META).write_text(json.dumps(dict(meta, number=number), indent=2, ensure_ascii=False), encoding="utf-8")


def list_versions(session):
    base = session.root / "versions"
    out = []
    if base.is_dir():
        for d in sorted(base.iterdir()):
            try:
                out.append(json.loads((d / META).read_text(encoding="utf-8")))
            except (OSError, json.JSONDecodeError):
                continue
    return sorted(out, key=lambda m: m["number"])


def load_version(session, number):
    """-> (meta, design dict, dbms_choice or None). Raises DBAAgentError if missing or unreadable."""
    folder = version_dir(session, number)
    try:
        meta = json.loads((folder / META).read_text(encoding="utf-8"))
        design = json.loads((folder / "design.json").read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        known = ", ".join(str(m["number"]) for m in list_versions(session)) or "none"
        raise DBAAgentError(f"Version {number} not found or unreadable (available versions: {known}).")
    return meta, design, meta.get("dbms_choice")
