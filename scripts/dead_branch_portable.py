#!/usr/bin/env python3
"""Point the dead-branch ratchet's retired-claim patterns at another repo (read-only).

usage: dead_branch_portable.py <repo-path> [--max N]
Uses the RETIRED list from dead_branch_scan.py unchanged; scans tracked text files of the
target repo and prints hit counts per retired entity plus sample locations. Touches nothing.
"""
import subprocess, sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dead_branch_scan as dbs  # noqa: E402

EXT = {".md", ".tex", ".txt", ".py", ".ts", ".tsx", ".js", ".jsx", ".json", ".yaml", ".yml", ".html", ".rs"}


def main() -> int:
    repo = Path(sys.argv[1]).resolve()
    mx = int(sys.argv[sys.argv.index("--max") + 1]) if "--max" in sys.argv else 3
    files = subprocess.run(["git", "-C", str(repo), "ls-files"], capture_output=True, text=True).stdout.split()
    hits, where = Counter(), {}
    for f in files:
        p = repo / f
        if p.suffix not in EXT or not p.is_file() or p.stat().st_size > 2_000_000:
            continue
        try:
            text = p.read_text(errors="ignore")
        except OSError:
            continue
        for label, pat, _ in dbs.RETIRED:
            for m in pat.finditer(text):
                hits[label] += 1
                where.setdefault(label, []).append(f"{f}:{text.count(chr(10), 0, m.start()) + 1}")
    print(f"{repo.name}: {sum(hits.values())} retired-claim hits in {len(files)} tracked files")
    for label, n in hits.most_common():
        print(f"  {n:5d}  {label}  e.g. {', '.join(where[label][:mx])}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
