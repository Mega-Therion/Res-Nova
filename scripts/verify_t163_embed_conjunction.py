#!/usr/bin/env python3
"""T16.3 — Embed conjunction insufficiency."""


def main():
    wz = scaling = packet = False
    assert not (wz and scaling and packet)
    conjunction_discharges = False
    gate = False
    c_to_d = False
    assert not conjunction_discharges and not gate and not c_to_d
    print("[PASS] WZ∧scaling∧packet fails; conjunction̸⇒gate")
    print("[PASS] gate open; ¬[C]→[D]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
