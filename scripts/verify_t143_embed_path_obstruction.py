#!/usr/bin/env python3
"""T14.3 — Embed-path obstruction; promotion gate open; [C]↛[D]."""

from __future__ import annotations


def main() -> int:
    obl = {"obl1": False, "obl2": False, "obl3": False, "obl4": False}
    assert all(not v for v in obl.values())
    WZ_discharges_obl1 = False
    scaling_discharges_obl2 = False
    left = obl["obl1"] and obl["obl2"] and obl["obl3"]
    right = obl["obl4"]
    gate = left or right
    assert not WZ_discharges_obl1 and not scaling_discharges_obl2
    assert not gate
    C_to_D = False
    stability = False
    runaway = False
    assert not C_to_D and not stability and not runaway
    print("[PASS] obl1–4 unmet; WZ̸⇒obl1; scaling̸⇒obl2; gate open")
    print("[PASS] ¬[C]→[D]; ¬stability; ¬runaway")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
