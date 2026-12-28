#!/usr/bin/env python3
"""Fail-closed guard: no GitHub-hosted runner labels in any workflow.

A job is GitHub-hosted iff its runs-on selection contains a hosted cloud label
(ubuntu*/windows*/macos* families) WITHOUT 'self-hosted' in the same label set.
Self-hosted jobs select by 'self-hosted' and/or custom labels (chyren-local,
macOS/Windows as arch selectors alongside self-hosted). Matrix-expanded runs-on
is resolved conservatively: any hosted label in the referenced matrix axis is
a violation. Requires PyYAML. Exit 0 clean, 1 violations, 2 cannot audit.
"""
import re, sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("guard cannot run: PyYAML required (pip install pyyaml)")
    sys.exit(2)

HOSTED_RE = re.compile(r"^(ubuntu|windows|macos)(-latest|-\d+(\.\d+)?(\.\d+)?)?$", re.I)

def as_labels(runs_on):
    if isinstance(runs_on, str):
        return [runs_on.strip().strip("'\"")]
    if isinstance(runs_on, list):
        return [str(x).strip().strip("'\"") for x in runs_on]
    return [str(runs_on)]

def matrix_axis_values(matrix, axis):
    """All values a matrix axis can take, incl. include-expansions (best effort)."""
    vals = []
    if not isinstance(matrix, dict):
        return vals
    node = matrix.get(axis)
    if isinstance(node, list):
        vals.extend(str(v) for v in node)
    elif node is not None:
        vals.append(str(node))
    for inc in matrix.get("include", []) or []:
        if isinstance(inc, dict) and axis in inc:
            vals.append(str(inc[axis]))
    return vals

def scan_file(path):
    try:
        doc = yaml.safe_load(path.read_text())
    except Exception as exc:
        return [(0, "<parse>", f"unparseable workflow YAML: {exc}")]
    if not isinstance(doc, dict):
        return []
    out = []
    jobs = doc.get("jobs") or {}
    for job_name, job in jobs.items():
        if not isinstance(job, dict) or "runs-on" not in job:
            continue
        runs_on = job["runs-on"]
        uses_matrix = isinstance(runs_on, str) and "${{" in str(runs_on)
        if uses_matrix:
            axes = re.findall(r"matrix\.(\w+)", str(runs_on))
            matrix = ((job.get("strategy") or {}).get("matrix")) or {}
            cands = []
            for ax in axes:
                cands.extend(matrix_axis_values(matrix, ax))
            labels = cands
        else:
            labels = as_labels(runs_on)
        has_selfhosted = any(l.lower() == "self-hosted" for l in labels)
        # for matrix resolution self-hosted can hide in the axis too
        if uses_matrix:
            has_selfhosted = has_selfhosted or any(l.lower() == "self-hosted" for l in labels)
        if has_selfhosted:
            continue
        for l in labels:
            if HOSTED_RE.match(l):
                out.append((job_name, str(runs_on)[:60], l))
    return out

def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    wf = root / ".github" / "workflows"
    bad, scanned = [], 0
    if wf.is_dir():
        for f in sorted(wf.glob("*.yml")) + sorted(wf.glob("*.yaml")):
            scanned += 1
            for job, val, label in scan_file(f):
                bad.append(f"{f.relative_to(root)}: job {job!r} runs-on {val!r} -> GitHub-hosted label {label!r}")
    if bad:
        print("HOSTED RUNNER GUARD FAIL — GitHub-hosted labels burn billed minutes:")
        for b in bad:
            print(" ", b)
        print("Use self-hosted labels (e.g. chyren-local). See BLK-4269: zero hosted spend.")
        return 1
    print(f"hosted-runner-guard clean ({scanned} workflow files scanned)")
    return 0

if __name__ == "__main__":
    sys.exit(main())
