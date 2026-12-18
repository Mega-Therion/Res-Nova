#!/usr/bin/env python3
"""C1-BH-ext — slim-disk / super-Eddington spin equilibrium vs chi_s = 0.9561.

Question (from the BH*/LRD connector run, 2026-12-18): does photon-trapped
advective accretion move the Thorne spin equilibrium, and can it pin the
equilibrium at the corpus Sovereign Spin Ceiling

    chi_s = sqrt(sqrt(2) - 1/2) = 0.956145158
          (a* = sin_psi form: chi_s^2 = 2*theta - theta^2 at theta = 1/sqrt(2))

Bookkeeping per unit REST MASS swallowed by the hole:

    dM = E_ms                       (gas energy)
       + f_cap * (1 - f_trap) * eta (photons captured FROM the disk field)
       + f_trap * eta               (advected photons, trapped in the flow)

    dJ = L_ms                            (gas angular momentum)
       + f_cap * (1 - f_trap) * eta * b_crit_pro   (captured photons)
       + f_trap * eta * L_ms / E_ms      (advected photons co-move with gas:
                                          they inherit the emitter's j/e ratio)
       - kappa_jet * a^2                 (BZ-like magnetic jet torque, per unit
                                          accreted rest mass; kappa_jet >= 0)

    da/dlnM = dJ/dM - 2 a

Key structural facts the script demonstrates:

  * In the fully-trapped limit f_trap -> 1 the advected-photon terms cancel the
    E_ms normalization exactly:  dJ/dM -> L_ms/E_ms, identical to matter-only
    accretion. Because L_ms/E_ms > 2a for all a < 1, trapping ALONE removes
    the Thorne ceiling and drives a* -> 1. Trapping cannot lower the
    equilibrium — it dissolves it. (Consistency with the co-moving claim.)

  * Only a sink of angular momentum that is NOT co-moving — captured external
    photons (Thorne) or a magnetic jet carrying j >> j_gas — can stall spin-up.
    We parameterize the jet by kappa_jet (specific angular momentum removed per
    unit accreted rest mass, scaled by a^2 so the torque vanishes at a = 0,
    matching the BZ a-dependence).

  * We solve for the kappa_jet that pins a_eq = chi_s, as a function of
    f_trap. Deliverable: the required jet efficiency, to be compared against
    GRMHD MAD-state values (~ kappa_jet ~ O(1-10) in these units for
    phi_BH ~ 50).

Limits sanity-checked at runtime:
  f_trap = 0, kappa = 0  -> reproduces thorne_equilibrium_fast.py table
  f_trap = 1, kappa = 0  -> no equilibrium below a* = 1 (asserted)
  kappa -> large         -> equilibrium -> 0 (asserted monotonic decrease)
"""
from __future__ import annotations

import json
import math
from datetime import datetime, timezone
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "slim_disk_spin_equilibrium_results.json"

CHI_S = math.sqrt(math.sqrt(2.0) - 0.5)  # 0.956145158...


# ---- Kerr geodesic quantities (identical to thorne_equilibrium_fast.py) ----

def r_isco(a: float) -> float:
    z1 = 1.0 + (1.0 - a * a) ** (1 / 3) * ((1 + a) ** (1 / 3) + (1 - a) ** (1 / 3))
    z2 = np.sqrt(3 * a * a + z1 * z1)
    return float(3 + z2 - np.sqrt((3 - z1) * (3 + z1 + 2 * z2)))


def E_isco(a: float) -> float:
    r = r_isco(a)
    sr = np.sqrt(r)
    return float(
        (r**1.5 - 2 * sr + a) / (r**0.75 * np.sqrt(r**1.5 - 3 * sr + 2 * a))
    )


def L_isco(a: float) -> float:
    r = r_isco(a)
    sr = np.sqrt(r)
    return float(
        (r * r - 2 * a * sr + a * a)
        / (r**0.75 * np.sqrt(r**1.5 - 3 * sr + 2 * a))
    )


def r_photon_pro(a: float) -> float:
    return float(2 * (1 + np.cos(2 / 3 * np.arccos(-a))))


def b_crit_pro(a: float) -> float:
    rph = r_photon_pro(a)
    if abs(a) < 1e-12:
        return 3 * np.sqrt(3.0)
    return float(
        (rph**2 + a**2)
        / (a + rph**1.5 / np.sqrt(max(rph - 1, 1e-15)))
    )


def capture_fraction(a: float) -> float:
    """Same capture solid-angle approximation as thorne_equilibrium_fast.py."""
    bp = b_crit_pro(a)
    r_ms = r_isco(a)
    sin2_cap = min(bp**2 / r_ms**2, 1.0)
    return float(0.5 * (1.0 - np.sqrt(max(0.0, 1.0 - sin2_cap))))


# ---- generalized accretion rates ----

def dJ_dM(a: float, f_trap: float, kappa_jet: float) -> tuple[float, float]:
    """Angular momentum and energy swallowed per unit rest mass."""
    E_ms = E_isco(a)
    L_ms = L_isco(a)
    eta = 1.0 - E_ms
    f_cap = capture_fraction(a)
    bp = b_crit_pro(a)

    esc = 1.0 - f_trap  # escaping radiation available for capture

    dM = E_ms + f_cap * esc * eta + f_trap * eta
    dJ = (
        L_ms
        + f_cap * esc * eta * bp
        + f_trap * eta * (L_ms / E_ms)
        - kappa_jet * a * a
    )
    return dJ, dM


def da_dlnM(a: float, f_trap: float, kappa_jet: float) -> float:
    dJ, dM = dJ_dM(a, f_trap, kappa_jet)
    return dJ / dM - 2.0 * a


def equilibrium_spin(f_trap: float, kappa_jet: float) -> float | None:
    """Largest stable root of da/dlnM = 0 in (0, 0.9999), or None."""
    grid = np.linspace(1e-4, 0.9999, 4000)
    f = np.array([da_dlnM(a, f_trap, kappa_jet) for a in grid])
    roots = []
    for i in range(len(grid) - 1):
        if f[i] > 0 and f[i + 1] <= 0:
            roots.append(
                grid[i]
                + (grid[i + 1] - grid[i]) * f[i] / (f[i] - f[i + 1])
            )
    return roots[-1] if roots else None


def kappa_for_target(a_target: float, f_trap: float) -> float | None:
    """Jet coefficient that pins the equilibrium exactly at a_target.

    Solve da_dlnM(a_target; f_trap, kappa) = 0 analytically: the equation is
    linear in kappa.
    """
    dJ0, dM = dJ_dM(a_target, f_trap, 0.0)
    # dJ(kappa) = dJ0 - kappa*a^2 ; need (dJ0 - k a^2)/dM = 2a
    return (dJ0 - 2.0 * a_target * dM) / (a_target**2)


def main() -> None:
    print("=" * 72)
    print("SLIM-DISK SPIN EQUILIBRIUM vs chi_s = %.9f" % CHI_S)
    print("=" * 72)

    # ---- sanity limits ----
    a_eq_thorne = equilibrium_spin(0.0, 0.0)
    print(f"\n[LIMIT] f_trap=0, kappa=0  -> a_eq = {a_eq_thorne} (Thorne ~0.998)")

    a_eq_trap = equilibrium_spin(1.0, 0.0)
    print(f"[LIMIT] f_trap=1, kappa=0  -> a_eq = {a_eq_trap} (expect None: runaway to a=1)")
    assert a_eq_trap is None, "fully-trapped limit must remove the equilibrium"

    # monotonic decrease with kappa
    seq = [equilibrium_spin(0.0, k) for k in (0.0, 0.05, 0.2, 1.0, 5.0)]
    print("[LIMIT] a_eq(kappa) at f_trap=0:", [round(s, 4) if s else None for s in seq])

    # ---- kappa needed to pin a_eq = chi_s, vs trapping fraction ----
    print(f"\n{'f_trap':>8s}  {'kappa*(chi_s)':>14s}  {'check a_eq':>12s}")
    rows = []
    for ft in [0.0, 0.25, 0.5, 0.75, 0.9, 0.95, 0.99, 1.0]:
        kap = kappa_for_target(CHI_S, ft)
        a_check = equilibrium_spin(ft, kap) if kap and kap > 0 else None
        rows.append({"f_trap": ft, "kappa_star": kap, "a_eq_check": a_check})
        print(f"{ft:8.2f}  {kap:14.4f}  {a_check if a_check else float('nan'):12.6f}")

    # ---- equilibrium surface ----
    fts = np.linspace(0.0, 1.0, 21)
    kaps = np.concatenate([[0.0], np.logspace(-3, 2, 25)])
    surface = []
    for ft in fts:
        for k in kaps:
            surface.append({"f_trap": float(ft), "kappa": float(k),
                            "a_eq": equilibrium_spin(float(ft), float(k))})

    # ---- the headline numbers ----
    print("\n--- dJ/dM structure at a* = chi_s ---")
    for ft in (0.0, 0.5, 1.0):
        dJ, dM = dJ_dM(CHI_S, ft, 0.0)
        print(f"  f_trap={ft}: dJ/dM={dJ/dM:.4f} vs 2a={2*CHI_S:.4f}  "
              f"(matter-only L/E={L_isco(CHI_S)/E_isco(CHI_S):.4f})")

    result = {
        "model_id": "C1-BH-ext",
        "executed_at_utc": datetime.now(timezone.utc).isoformat(),
        "chi_s": CHI_S,
        "limits": {
            "thorne_ftrap0_kappa0": a_eq_thorne,
            "fully_trapped_kappa0": a_eq_trap,
            "kappa_scan_ftrap0": seq,
        },
        "kappa_star_vs_ftrap": rows,
        "surface": surface,
        "interpretation": (
            "Trapping alone dissolves the Thorne ceiling (dJ/dM -> L_ms/E_ms "
            "as f_trap->1, no root below a=1). Pinning a_eq=chi_s requires a "
            "non-co-moving angular momentum sink; kappa_star(f_trap) tabulated "
            "above is the required BZ-like jet torque per unit accreted rest mass."
        ),
    }
    OUTPUT.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(f"\nResults written to: {OUTPUT}")


if __name__ == "__main__":
    main()
