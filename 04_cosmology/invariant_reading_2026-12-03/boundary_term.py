#!/usr/bin/env python3
"""Correction-channel density at the circumference point.

The expression is fixed before the comparison:
  L_std(x) = H - F_std, the live Hamilgrangian correction,
  x = 2 pi from the present-epoch circumference anchor,
  prefactor a0^2 / (8 pi G) from the Poisson normalization of F' = x mu.
No Omega_Lambda, no ln 2, no a0(z). Writes boundary_term.json beside itself.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

G = 6.67430e-11
C = 299792458.0
MPC = 3.0856775814913673e22
A0_SPARC = 1.1607e-10
RHO_O3_FREE = 6.136e-27
OMEGA_O3_FREE = 0.6982


def l_std(x: float) -> float:
    return 0.5 * x * x - 0.5 * x * math.sqrt(1.0 + x * x) + 0.5 * math.asinh(x)


def rho_from_a0(a0: float, ell: float) -> float:
    """Mass density. a0^2 L / (8 pi G) is an energy density."""
    return a0 * a0 * ell / (8.0 * math.pi * G * C * C)


def main() -> None:
    x = 2.0 * math.pi
    ell = l_std(x)
    fraction = ell / (12.0 * math.pi * math.pi)
    hubble_67 = 67.4e3 / MPC
    a0_67 = C * hubble_67 / (2.0 * math.pi)
    out = {
        "term": "rho = a0^2 * L_std(2*pi) / (8*pi*G*c^2)",
        "L_std_definition": "0.5*x^2 - 0.5*x*sqrt(1+x^2) + 0.5*asinh(x)",
        "x_circumference": x,
        "L_std": ell,
        "half_asinh": 0.5 * math.asinh(x),
        "algebraic_remainder": 0.5 * x * x - 0.5 * x * math.sqrt(1.0 + x * x),
        "fraction_of_critical_if_anchor": fraction,
        "rho_at_sparc_a0": rho_from_a0(A0_SPARC, ell),
        "rho_at_anchor_H67_4": rho_from_a0(a0_67, ell),
        "sparc_a0": A0_SPARC,
        "anchor_a0_H67_4": a0_67,
        "o3_free_rho": RHO_O3_FREE,
        "sparc_rho_over_o3": rho_from_a0(A0_SPARC, ell) / RHO_O3_FREE,
        "fraction_over_o3_omega": fraction / OMEGA_O3_FREE,
        "inputs_refused": ["Omega_Lambda", "ln2", "a0(z)"],
        "tier": "[O] identification. [P] algebra of L_std. [D] this arithmetic. No tier promotion.",
    }
    dest = Path(__file__).resolve().parent / "boundary_term.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(json.dumps(out, indent=2))


if __name__ == "__main__":
    main()
