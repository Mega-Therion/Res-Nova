#!/usr/bin/env python3
"""Fail closed on a 5-paper Zenodo deposit.

No manuscript list is declared, and no LaTeX file uses \\rnclaim. A clean
exit would mean the batch is allowed. This script refuses that.
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP = {".lake", "build", "build_smoky_quartz", ".git"}


def main() -> int:
    hits: list[str] = []
    for path in ROOT.rglob("*.tex"):
        if SKIP.intersection(path.parts):
            continue
        text = path.read_text(errors="replace")
        if r"\rnclaim" in text:
            hits.append(str(path.relative_to(ROOT)))
    print(f"rnclaim markers: {len(hits)}")
    for hit in hits:
        print(hit)
    print("DEPOSIT_BLOCKED: no 5-manuscript list is declared")
    return 1


if __name__ == "__main__":
    sys.exit(main())
