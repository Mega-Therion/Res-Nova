#!/usr/bin/env python3
"""Joint (H0_flow, a0) scan — is the cH0/2pi gap just the Hubble-flow zero point?

Follow-up to a0_horizon_fixed_test.py (2026-12-19). That test showed the
per-galaxy pipeline cannot absorb the ~11% gap between measured a0
(1.1607e-10) and cH0/2pi (1.0421e-10 at H0=67.4), but identified ONE coherent
lever: 97/175 SPARC galaxies take distances from a single Hubble-flow
H0=73 km/s/Mpc zero point (f_D=1 in SPARC_Lelli2016c.mrt).

This script scans that zero point as a FREE parameter alongside a0:

  For each trial H_flow in H_GRID, flow-galaxy distances are rescaled
  D -> D * (73/H_flow)  (equivalently r_m -> r_m * 73/H_flow in the
  frozen sparc_a0_reextract_3mu harness, since g_bar is distance-invariant
  and V_pred = sqrt(g * fd * R)). Non-flow galaxies (f_D in {2,3,4,5}:
  TRGB, Cepheids, Ursa Major, SNe) are untouched.

  chi2(H_flow, a0) = sum over galaxies of profiled chi2 (YD,YB,fd nuisance
  grids + Gaussian priors, identical to the frozen harness). Per-galaxy fd
  still floats within its 10% prior — it mops up residual individual
  distance errors on top of the coherent shift.

Outputs the chi2 surface, the profiled chi2(H_flow) valley, the joint best
fit, and the Delta-chi2 at the point (H_flow=67.4, a0=cH0/2pi): if the
valley passes through that point within ~1 sigma, the "gap" IS the
Hubble-tension zero point viewed from the galaxy side.

Method note: g = mu_close(gbar, a0) is independent of the distance rescale
(gbar is distance-invariant), so it is computed ONCE per (galaxy, a0) and
reused across all H_flow values — only the predicted-velocity scaling
sqrt(73/H_flow) changes. This keeps the scan at the cost of ~one mu run
plus cheap chi2 re-evaluations.

Usage:
    python3 a0_h0flow_joint_scan.py [--sparc-dir DIR]
"""

from __future__ import annotations

import argparse
import glob
import json
import math
import re
import sys
from pathlib import Path

import numpy as np

BASE = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE))
import sparc_a0_reextract_3mu as M

H0_FLOW_SPARC = 73.0
C_LIGHT = 2.99792458e8
MPC_M = 3.0856775814913673e22
A0_HORIZON_674 = C_LIGHT * (67.4 * 1000 / MPC_M) / (2 * math.pi)
A0_MEASURED = 1.1607e-10

H_GRID = np.array(sorted(set(list(np.arange(62.0, 91.0, 1.0)) + [67.4])))  # km/s/Mpc trial Hubble-flow zero points


def parse_master(master_path: Path) -> dict[str, int]:
    """galaxy -> f_D flag from SPARC Table 1 (.mrt)."""
    recs = {}
    for line in open(master_path):
        m = re.match(
            r"^\s*([A-Za-z0-9-]+)\s+(\d+)\s+([0-9.]+)\s+([0-9.]+)\s+(\d+)\s+(\d+)",
            line,
        )
        if m and float(m.group(6)) > 0:
            recs[m.group(1)] = int(m.group(5))
    return recs


def galaxy_name(path: str) -> str:
    return Path(path).name.replace("_rotmod.dat", "")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sparc-dir", default=str(BASE / "sparc_data"))
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    sparc_dir = Path(args.sparc_dir)
    master = sparc_dir / "SPARC_Lelli2016c.mrt"
    flags = parse_master(master)

    files = sorted(glob.glob(str(sparc_dir / "*_rotmod.dat")))
    assert len(files) == 175, f"expected 175 rotmod files, got {len(files)}"

    gals = []
    n_flow = n_nonflow = 0
    for fp in files:
        name = galaxy_name(fp)
        p = M.prep(fp)
        if p is None:
            continue
        fd_flag = flags.get(name)
        is_flow = fd_flag == 1
        n_flow += is_flow
        n_nonflow += (not is_flow)
        gals.append({"name": name, "prep": p, "flow": is_flow})
    print(f"{len(gals)} galaxies ({n_flow} flow f_D=1, {n_nonflow} non-flow); "
          f"H_GRID {H_GRID[0]}..{H_GRID[-1]} ({len(H_GRID)} pts), "
          f"A0_GRID {M.A0_GRID[0]:.3e}..{M.A0_GRID[-1]:.3e} ({len(M.A0_GRID)} pts)")

    nH, nA = len(H_GRID), len(M.A0_GRID)
    chi2 = np.zeros((nH, nA))

    for gi, g in enumerate(gals):
        vobs, verr, r_m, gbar, pri = g["prep"]
        # Per-galaxy chi2 contribution for every (H, a0).
        # g = mu_close(gbar, a0) is H-independent -> compute once per a0.
        # vp0 = sqrt(g * FD * r_m)/KMS is the H=73 baseline; for flow galaxies
        # vp(H) = sqrt(73/H) * vp0.
        contrib = np.zeros((nH, nA))
        for ai, a0 in enumerate(M.A0_GRID):
            gg = M.mu_close(gbar, a0, "std")
            # g (YD,yb,FD,npts) is H-independent; predicted speed scales as
            # vp = sqrt(g * FD * r_m)/KMS with r_m -> r_m*(73/H_flow) for flow
            # galaxies, i.e. vp -> sqrt(73/H_flow) * vp0.
            scale = (M.FD[None, None, :, None] * r_m[None, None, None, :])
            vp0 = np.sqrt(np.maximum(gg * scale, 0.0)) / 1000.0  # KMS=1000
            if g["flow"]:
                for hi, H in enumerate(H_GRID):
                    s = math.sqrt(H0_FLOW_SPARC / H)
                    vp = s * vp0
                    c2 = (((vobs[None, None, None, :] - vp) / verr[None, None, None, :]) ** 2)
                    c2 = np.minimum(c2, 1e6).sum(axis=-1)
                    contrib[hi, ai] = float((c2 + pri).min())
            else:
                c2 = (((vobs[None, None, None, :] - vp0) / verr[None, None, None, :]) ** 2)
                c2 = np.minimum(c2, 1e6).sum(axis=-1)
                row = float((c2 + pri).min())
                contrib[:, ai] = row
        chi2 += contrib
        if (gi + 1) % 25 == 0:
            print(f"  {gi + 1}/{len(gals)}", flush=True)

    # chi2 surface -> profiled chi2(H), joint best, horizon-point Delta-chi2
    prof_H = chi2.min(axis=1)
    iH = int(np.argmin(prof_H))
    iA = int(np.argmin(chi2[iH]))
    best_H, best_a0, best_chi2 = float(H_GRID[iH]), float(M.A0_GRID[iA]), float(chi2[iH, iA])

    # Delta-chi2 at (H=67.4, a0=cH0/2pi): nearest grid indices + local parabola
    # refine in a0 at the nearest H for honesty about grid quantization.
    hi67 = int(np.argmin(np.abs(H_GRID - 67.4)))
    # refine a0 at H=67.4 via parabola around min
    col = chi2[hi67]
    ja = int(np.argmin(col))
    lo, hib = max(0, ja - 4), min(nA, ja + 5)
    c = np.polyfit(M.A0_GRID[lo:hib], col[lo:hib], 2)
    a0_674 = -c[1] / (2 * c[0])
    chi2_674 = float(np.polyval(c, a0_674))

    # also chi2 at exact (67.4, A0_HORIZON)
    # interpolate in a0 at hi67 using the parabola is only valid near min;
    # instead report chi2 at grid a0 nearest to A0_HORIZON for that H.
    ja_h = int(np.argmin(np.abs(M.A0_GRID - A0_HORIZON_674)))
    chi2_horizon_pt = float(chi2[hi67, ja_h])

    # significance: Delta-chi2 ~ chi2 difference; for 2 interesting params
    # report raw values, let the reader judge (systematics dominate anyway)
    out = {
        "generated": "2026-12-19",
        "script": "a0_h0flow_joint_scan.py",
        "harness": "sparc_a0_reextract_3mu (frozen mu_std grids, YD/YB/FD priors)",
        "n_galaxies": len(gals),
        "n_flow_fD1": n_flow,
        "n_nonflow": n_nonflow,
        "H0_SPARC_flow_assumed": H0_FLOW_SPARC,
        "H_grid": [float(h) for h in H_GRID],
        "a0_grid": [float(a) for a in M.A0_GRID],
        "chi2_surface": chi2.tolist(),
        "profiled_chi2_vs_H": [float(x) for x in prof_H],
        "best": {"H_flow": best_H, "a0": best_a0, "chi2": best_chi2},
        "at_H67p4": {
            "H_grid_value": float(H_GRID[hi67]),
            "a0_profiled": a0_674,
            "chi2_profiled": chi2_674,
            "delta_chi2_vs_best": chi2_674 - best_chi2,
        },
        "horizon_point": {
            "H_flow": 67.4,
            "a0_cH0_2pi": A0_HORIZON_674,
            "nearest_grid_a0": float(M.A0_GRID[ja_h]),
            "chi2": chi2_horizon_pt,
            "delta_chi2_vs_best": chi2_horizon_pt - best_chi2,
        },
        "a0_measured_mu_std": A0_MEASURED,
    }

    print("\n=== joint (H0_flow, a0) scan ===")
    print(f"best fit: H_flow={best_H:.2f}  a0={best_a0:.4e}  chi2={best_chi2:.1f}")
    print(f"H=67.4 profiled: a0={a0_674:.4e}  chi2={chi2_674:.1f}  "
          f"Dchi2={chi2_674 - best_chi2:.1f}")
    print(f"horizon point (67.4, {A0_HORIZON_674:.4e}): chi2={chi2_horizon_pt:.1f}  "
          f"Dchi2={chi2_horizon_pt - best_chi2:.1f}")
    print("\nprofiled chi2 vs H_flow:")
    for hi, H in enumerate(H_GRID):
        ja = int(np.argmin(chi2[hi]))
        print(f"  H={H:5.1f}  chi2={prof_H[hi]:10.1f}  a0_best={M.A0_GRID[ja]:.4e}")

    dest = args.out or str(BASE / "A0_H0FLOW_JOINT_SCAN_2026-12-19.json")
    Path(dest).write_text(json.dumps(out, indent=1) + "\n")
    print("written:", dest)


if __name__ == "__main__":
    main()
