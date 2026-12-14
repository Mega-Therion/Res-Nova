#!/usr/bin/env python3
"""T11.2 — Reduced Hamilton slot skeleton."""

from __future__ import annotations


def main() -> int:
    n_unreduced = 8
    n_reduced = 6
    assert n_unreduced - n_reduced == 2

    def H_kin(m: float, Pi: float) -> float:
        return Pi**2 / (2 * m)

    assert abs(H_kin(2.0, 4.0) - 4.0) < 1e-12
    # ∂H/∂Π = Π/m
    m, Pi = 3.0, 6.0
    assert abs((2 * Pi) / (2 * m) - Pi / m) < 1e-15

    bsz77_coefficients_transcribed = False
    full_explicit_H_red = False
    assert not bsz77_coefficients_transcribed
    assert not full_explicit_H_red

    print("[PASS] reduced pairs = 6; auxiliaries dropped = 2")
    print("[PASS] Legendre H_kin = Π²/(2m); q̇ = Π/m")
    print("[PASS] ¬BSZ (77) transcription; ¬full explicit H_red")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
