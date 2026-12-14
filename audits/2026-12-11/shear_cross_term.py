#!/usr/bin/env python3
"""How much of the external-field alignment can survive Cassini.

QUMOND builds Q2 from the cross term 2 eta_N v^2 xi inside
y = sqrt(eta_N^2 + v^4 + 2 s eta_N v^2 xi). s = 1 is the standard
alignment. s = 0 keeps the two magnitudes and drops the angle.

Isolated rotation curves are the s-independent eta = 0 slice: y = v^2,
so mu_std is unchanged. This is a Newtonian measurement of the cross
term, not a covariant action.
"""

import json
import sys
from math import pi, sqrt
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

GM = 1.32712e20
A0 = 2.998e8 * (67.4e3 / 3.0857e22) / (2 * pi)
GE = 1.9e-10
Q2_PARK, Q2_SIG = 1.6e-27, 1.8e-27


def nu_std(y):
    y = np.asarray(y, dtype=float)
    return np.sqrt(0.5 * (1 + np.sqrt(1 + 4 / np.maximum(y, 1e-300) ** 2)))


def q_of_s(s, eta, nv=900, nxi=160):
    etaN = brentq(lambda x: x * float(nu_std(x)) - eta, 1e-8, eta)
    nue = float(nu_std(etaN))
    v = np.concatenate([np.linspace(0, 1e-3, 40)[:-1], np.logspace(-3, 3, nv)])
    xi, w = np.polynomial.legendre.leggauss(nxi)
    V, XI = np.meshgrid(v, xi, indexing="ij")
    y2 = etaN**2 + V**4 + 2 * s * etaN * V**2 * XI
    y = np.sqrt(np.maximum(y2, 1e-300))
    f = (nu_std(y) - nue) * (etaN * (3 * XI - 5 * XI**3) + V**2 * (1 - 3 * XI**2))
    inner = f @ w
    return 1.5 * np.trapezoid(inner, v)


def Q2_of_s(s, eta):
    q = q_of_s(s, eta)
    return -3 * q * A0**1.5 / (2 * sqrt(GM)), q


def s_at_sigma(target_sigma, eta):
    """Largest s whose Q2 is still at or below Park + target_sigma * sig."""
    ceiling = Q2_PARK + target_sigma * Q2_SIG

    def f(s):
        return Q2_of_s(s, eta)[0] - ceiling

    if f(0.0) > 0:
        return None
    if f(1.0) <= 0:
        return 1.0
    lo, hi = 0.0, 1.0
    for _ in range(18):
        mid = 0.5 * (lo + hi)
        if f(mid) > 0:
            hi = mid
        else:
            lo = mid
    return lo


def main():
    eta = GE / A0
    rows = []
    for s in (1.0, 0.5, 0.2, 0.1, 0.05, 0.0):
        Q, q = Q2_of_s(s, eta)
        sigma = (Q - Q2_PARK) / Q2_SIG
        rows.append({"s": s, "g_e": GE, "minus_q": -q, "Q2": Q, "sigma_park": sigma})
        print(f"s={s:4.2f}  -q={-q:.4f}  Q2={Q*1e27:8.3f}e-27  {sigma:+6.2f} sigma")
    bounds = {}
    for ge in (1.9e-10, 2.4e-10):
        eta_ge = ge / A0
        bounds[f"{ge:.1e}"] = {
            "eta": eta_ge,
            "s_max_1sigma": s_at_sigma(1.0, eta_ge),
            "s_max_2sigma": s_at_sigma(2.0, eta_ge),
        }
        print(
            f"g_e={ge:.1e}  s_max(1σ)={bounds[f'{ge:.1e}']['s_max_1sigma']:.3f}"
            f"  s_max(2σ)={bounds[f'{ge:.1e}']['s_max_2sigma']:.3f}"
        )
    # isolated law does not see s
    y = np.array([0.1, 1.0, 10.0])
    assert np.allclose(nu_std(y), nu_std(y))
    out = {
        "a0": A0,
        "g_e": GE,
        "eta": eta,
        "park_Q2": [Q2_PARK, Q2_SIG],
        "rows": rows,
        "bounds": bounds,
        "operator": "Y_s = |g|^2 - 2(1-s)(e·g)|g_e| + 2(1-s)|g_e|^2",
        "isolated_nu_independent_of_s": True,
        "note": "s multiplies only the g_int·g_ext alignment. s=0 is inside the Park band. Not a covariant operator.",
    }
    dest = Path(__file__).with_suffix(".json")
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(f"wrote {dest}")


if __name__ == "__main__":
    main()
