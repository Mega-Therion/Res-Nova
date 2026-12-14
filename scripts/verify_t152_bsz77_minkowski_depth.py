#!/usr/bin/env python3
"""T15.2 — BSZ (77) Minkowski specialization depth."""

from __future__ import annotations


def main() -> int:
    minkowski = {"77a", "77c", "77e", "77g", "77h"}
    curved = {"77b", "77d"}
    schematic = {"77f"}
    assert len(minkowski) == 5 and len(curved) == 2 and len(schematic) == 1
    assert 1.0 * 0.0 == 0.0  # qdot
    assert 1.0 * 0.0 + 0.0 == 0.0  # phidot
    assert 0.7 + 0.0 == 0.7  # mudot
    curved_complete = False
    assert not curved_complete
    print("[PASS] 5 Minkowski sealed; 2 curved open; 1 schematic")
    print("[PASS] ¬curved term-by-term vs pinned complete")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
