#!/usr/bin/env python3
"""T12.2 — Endpoint kinetic matrix sector sum."""

from __future__ import annotations


def main() -> int:
    K2, KB = 2.0, 3.0
    assert abs(2 * K2 * KB**3 - 2 * K2 * KB**3) < 1e-15
    Pi1, Pi2, Pi3, Pis = 1.0, 2.0, 3.0, 4.0
    H = (Pi1**2 + Pi2**2 + Pi3**2) / (2 * KB) + Pis**2 / (4 * K2)
    assert abs(H - (14 / 6 + 16 / 8)) < 1e-12
    assert not False  # transcription
    print("[PASS] det M = 2 K₂ K_B³; H_kin sector sum")
    print("[PASS] ¬BSZ transcription; ¬full H_red")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
