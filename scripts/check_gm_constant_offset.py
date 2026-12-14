#!/usr/bin/env python3
"""Can a constant radial acceleration hide in a single GM correction?

A GM error changes acceleration as 1/r^2. A constant offset does not.
One coefficient A is fit to a_const = A / r^2 across the six planetary
semi-major axes. This is not an INPOP or EPM refit.
"""

from __future__ import annotations

import json
from pathlib import Path

# JPL mean distances, AU. The overall scale cancels in the residual fraction.
PLANETS = (
    ("Mercury", 0.387098),
    ("Venus", 0.723332),
    ("Earth", 1.000000),
    ("Mars", 1.523679),
    ("Jupiter", 5.20260),
    ("Saturn", 9.55491),
)


def main() -> int:
    radii = [r for _, r in PLANETS]
    signal = [1.0 for _ in radii]
    basis = [1.0 / r**2 for r in radii]
    numer = sum(s * b for s, b in zip(signal, basis))
    denom = sum(b * b for b in basis)
    amplitude = numer / denom
    residual = [s - amplitude * b for s, b in zip(signal, basis)]
    rms = (sum(x * x for x in residual) / len(residual)) ** 0.5
    mercury = next(i for i, (name, _) in enumerate(PLANETS) if name == "Mercury")
    absorbed_at_mercury = signal[mercury] / basis[mercury]
    leftover_earth = 1.0 - absorbed_at_mercury / (1.0**2)
    rows = []
    for (name, radius), left in zip(PLANETS, residual):
        rows.append(
            {
                "planet": name,
                "a_au": radius,
                "residual_over_constant": left,
            }
        )
    out = {
        "model": "constant acceleration versus one GM coefficient",
        "inpop_refit": False,
        "rms_residual_over_constant": rms,
        "mercury_only_absorption_leaves_earth": leftover_earth,
        "planets": rows,
    }
    dest = Path(__file__).resolve().parents[1] / "build" / "gm_constant_offset.json"
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(f"rms residual / constant = {rms:.6f}")
    print(f"fit at Mercury only, Earth leftover / constant = {leftover_earth:.6f}")
    for row in rows:
        print(f"  {row['planet']:8} {row['residual_over_constant']:+.6f}")
    print(f"wrote {dest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
