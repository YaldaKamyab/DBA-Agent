"""Functional-dependency analysis of the physical tables (no LLM, no database needed).

Method (textbook, per table):
  * Dependencies = the functional dependencies declared in design.json + one
    dependency "key -> all columns" for every declared key (PRIMARY KEY, UNIQUE, unique index).
  * closure(X) = every column determined by X (attribute closure).
  * superkey  : closure(X) contains all columns.
  * candidate key: a declared key reduced until no column can be removed
    (so PRIMARY KEY (a, b) + UNIQUE (a) gives the candidate key (a); (a, b) is only a superkey).
  * prime attribute: belongs to some candidate key.
  * 2NF violated : a non-prime column depends on a PROPER subset of a candidate key.
  * 3NF violated : a declared X -> A with A non-prime and X not a superkey (and not a partial key).
  * BCNF violated: a declared X -> A (A not in X) with X not a superkey.

LIMITATIONS (also printed in normalization.md): the result is only as complete as the declared
dependencies. A dependency nobody declared cannot be found, so "no violation found" means
"no violation among the declared dependencies", not a proof. 1NF (atomic values) cannot be
verified from a schema; only suspicious column types are flagged. Keys that are not declared
in the schema are unknown to the analysis.
"""
from itertools import combinations

from .design_model import _keys

MAX_KEY_SIZE_FOR_SUBSETS = 8
NON_ATOMIC_HINTS = ("JSON", "ARRAY", "XML", "[]", "SET(", "HSTORE")
ORDER = ["1NF", "2NF", "3NF", "BCNF"]


def closure(attrs, fds):
    result = set(attrs)
    changed = True
    while changed:
        changed = False
        for left, right in fds:
            if left <= result and not right <= result:
                result |= right
                changed = True
    return result


def candidate_keys(table, fds):
    """Declared keys reduced to minimal keys. Returns a list of tuples (declaration order)."""
    allc = {c["name"] for c in table["columns"]}
    found = []
    for _kind, cols in _keys(table):
        key = list(cols)
        for a in list(key):
            trial = [x for x in key if x != a]
            if trial and closure(trial, fds) >= allc:
                key = trial
        if tuple(key) not in found and set(key) <= allc:
            found.append(tuple(key))
    return [k for k in found if not any(set(o) < set(k) for o in found)]


def analyze_table(table, declared_fds, denormalizations):
    """declared_fds: [(frozenset determinant, frozenset dependent)]. Returns a plain dict."""
    name = table["name"]
    allc = {c["name"] for c in table["columns"]}
    colorder = [c["name"] for c in table["columns"]]
    key_fds = [(frozenset(cols), frozenset(allc)) for _k, cols in _keys(table)]
    fds = [(frozenset(l), frozenset(r)) for l, r in declared_fds] + key_fds
    keys = candidate_keys(table, fds)
    prime = {a for k in keys for a in k}
    nonprime = [c for c in colorder if c not in prime]
    notes, findings = [], []

    def superkey(x):
        return closure(x, fds) >= allc

    # ---- notes about keys
    for kind, cols in _keys(table):
        if set(cols) != set(next((k for k in keys if set(k) <= set(cols)), cols)):
            notes.append(f"{kind} ({', '.join(cols)}) is a superkey but not minimal; the candidate key is "
                         f"({', '.join(next(k for k in keys if set(k) <= set(cols)))}).")
    nullable = {c["name"] for c in table["columns"] if c["nullable"]}
    for kind, cols in _keys(table):
        if kind != "PRIMARY KEY" and set(cols) & nullable:
            notes.append(f"{kind} ({', '.join(cols)}) contains nullable columns; SQL treats NULLs as distinct, "
                         "so it is treated as a key only for non-NULL values.")
    declared_sets = [set(c) for _k, c in _keys(table)]
    for left, _right in declared_fds:
        left = set(left)
        if closure(left, fds) >= allc and not any(d <= left for d in declared_sets):
            findings.append({"form": "KEY", "determinant": sorted(left), "dependent": [],
                             "message": f"The declared dependency says ({', '.join(sorted(left))}) determines every column, "
                                        "but no PRIMARY KEY/UNIQUE constraint enforces it as a key."})
    # ---- 2NF: non-prime column depends on a proper subset of a candidate key
    seen = set()
    for k in keys:
        if len(k) < 2:
            continue
        if len(k) > MAX_KEY_SIZE_FOR_SUBSETS:
            notes.append(f"Candidate key ({', '.join(k)}) is too large for the partial-dependency check.")
            continue
        for size in range(1, len(k)):
            for sub in combinations(k, size):
                for a in nonprime:
                    if a in closure(sub, fds) and not any(set(s2) < set(sub) and a == a2 for s2, a2 in seen):
                        seen.add((sub, a))
                        findings.append({"form": "2NF", "determinant": list(sub), "dependent": [a],
                                         "message": f"Partial dependency: non-prime column {a} depends on ({', '.join(sub)}), "
                                                    f"only part of the candidate key ({', '.join(k)})."})
    partial_pairs = {(tuple(f["determinant"]), f["dependent"][0]) for f in findings if f["form"] == "2NF"}
    # ---- 3NF / BCNF on declared dependencies
    for left, right in declared_fds:
        x = set(left)
        if superkey(x):
            continue
        for a in sorted(set(right) - x):
            if a not in allc:
                continue
            if a in nonprime:
                if (tuple(sorted(x)), a) in partial_pairs or any(x < set(k) for k in keys):
                    continue                                    # already reported as 2NF
                findings.append({"form": "3NF", "determinant": sorted(x), "dependent": [a],
                                 "message": f"Non-key dependency: ({', '.join(sorted(x))}) -> {a}, but "
                                            f"({', '.join(sorted(x))}) is not a superkey and {a} is not part of any candidate key."})
            else:
                findings.append({"form": "BCNF", "determinant": sorted(x), "dependent": [a],
                                 "message": f"({', '.join(sorted(x))}) -> {a} where {a} is a prime attribute but "
                                            f"({', '.join(sorted(x))}) is not a superkey (violates BCNF only)."})
    # ---- 1NF hints (atomicity cannot be proven from a schema)
    flagged = [c["name"] for c in table["columns"] if any(h in c["data_type"].upper() for h in NON_ATOMIC_HINTS)]
    # ---- conclusion
    forms = {f["form"] for f in findings}
    if "2NF" in forms:
        highest = "1NF"
    elif "3NF" in forms:
        highest = "2NF"
    elif "BCNF" in forms:
        highest = "3NF"
    else:
        highest = "BCNF"
    denorm = [d for d in denormalizations if d["table"] == name]
    below_3nf = highest in ("1NF", "2NF")
    if below_3nf and denorm:
        status = "violation, justified denormalization"
    elif below_3nf:
        status = "VIOLATION, not justified"
    elif denorm:
        status = "declared denormalization"
    else:
        status = "OK"
    return {"table": name, "columns": colorder,
            "fds": [(sorted(l), sorted(r)) for l, r in declared_fds],
            "candidate_keys": [list(k) for k in keys], "prime": [c for c in colorder if c in prime],
            "nonprime": nonprime, "findings": findings, "notes": notes, "non_atomic_columns": flagged,
            "highest": highest, "status": status, "denormalized": bool(denorm), "unjustified": below_3nf and not denorm}


def analyze_design(design):
    """Analysis of every table of a canonical design. Returns {table name: result}."""
    phys = design["physical"]
    by_table = {}
    for f in phys["functional_dependencies"]:
        by_table.setdefault(f["table"], []).append((frozenset(f["determinant"]), frozenset(f["dependent"])))
    return {t["name"]: analyze_table(t, by_table.get(t["name"], []), phys["denormalizations"])
            for t in phys["tables"]}


def form_check(result, form):
    """'satisfied' / 'VIOLATED' for one normal form (cumulative: 3NF also needs 2NF ...)."""
    order = {"2NF": {"2NF"}, "3NF": {"2NF", "3NF"}, "BCNF": {"2NF", "3NF", "BCNF"}}[form]
    return "VIOLATED" if any(f["form"] in order for f in result["findings"]) else "satisfied"
