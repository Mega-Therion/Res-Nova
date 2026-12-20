#!/usr/bin/env python3
"""Issue #214 — Extended-source scale-radius (a_h) convergence gate for AeST spherical BVP.

Uses aest_spherical_bvp_sweep.solve_coupled_spherical_condensate_bvp directly to verify
whether varying the extended baryonic scale radius a_h in [0.5, 2.0, 5.0, 10.0] kpc
removes the exterior negative-condensate crossing for J_D9 and J_total.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import aest_spherical_bvp_sweep as bvp  # noqa: E402


def run_gate() -> dict:
    a_h_grid = [0.5, 2.0, 5.0, 10.0]
    branches = ["J_D9", "J_total"]
    profiles = ["hernquist", "plummer"]

    rows = []
    for branch in branches:
        for profile in profiles:
            for a_h in a_h_grid:
                res = bvp.solve_coupled_spherical_condensate_bvp(
                    branch=branch,
                    profile=profile,
                    a_h_kpc=a_h,
                )
                first_neg = res.get("first_negative_radius_kpc") or res.get("first_rho_cond_zero_kpc")
                rows.append(
                    {
                        "branch": branch,
                        "profile": profile,
                        "a_h_kpc": a_h,
                        "first_zero_or_neg_kpc": first_neg,
                        "enters_negative_condensate": bool(res.get("enters_negative_condensate", first_neg is not None)),
                        "raw_keys": sorted(res.keys()) if first_neg is None else None,
                    }
                )

    all_neg = all(r["enters_negative_condensate"] for r in rows)
    return {
        "gate_id": "AEST-BVP-214-EXTENDED-AH-GATE",
        "status": "PASS_DIAGNOSTIC_NEGATIVE_CROSSING_PERSISTS" if all_neg else "INCONCLUSIVE",
        "M_fid_Msun": bvp.M_FID_MSUN,
        "mu_fid_Mpc_inv": bvp.MU_FID_MPC_INV,
        "lambda_s_fid": bvp.LAMBDA_S_FID,
        "a_h_grid_kpc": a_h_grid,
        "all_runs_enter_negative_condensate": all_neg,
        "runs": rows,
    }


def main() -> int:
    out = run_gate()
    out_path = Path(__file__).with_name("AEST_BVP_214_CONVERGENCE_GATE.json")
    out_path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} (status={out['status']}, n_runs={len(out['runs'])})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
