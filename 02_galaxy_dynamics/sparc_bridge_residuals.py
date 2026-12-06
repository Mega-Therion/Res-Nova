#!/usr/bin/env python3
"""Wire res_nova_physics_bridge.score_frozen_residuals to the pinned SPARC-175 arrays.

Builds per-point g_bar / g_obs / sigma_obs from the manifest-pinned SPARC
Rotmod_LTG *_rotmod.dat files (02_galaxy_dynamics/sparc_data, 175 galaxies,
~3391 points) using the same M/L and distance conventions as
parameter_ledger.py (YD_MEAN=0.5, YB_MEAN=0.7, fd=1.0), then scores the
frozen residuals under both a0 anchors: A0_HORIZON (cH0/2pi, GOD) and
A0_MOND (1.2e-10, literature).

g_obs  = v_obs^2 / r          (observed centripetal acceleration, SI)
sigma  = 2 v_obs sigma_v / r  (velocity-error propagation only; distance
                               and M/L uncertainties are NOT included)
g_bar  = v_bary^2 / r         (baryonic acceleration, SI)

Usage:
    python3 sparc_bridge_residuals.py [--out SPARC_BRIDGE_RESIDUALS.json]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

import numpy as np

_HERE = Path(__file__).resolve().parent
_REPO = _HERE.parent
sys.path.insert(0, str(_HERE))
sys.path.insert(0, str(_REPO))

from parameter_ledger import (  # noqa: E402
    A0_HORIZON,
    A0_MOND,
    KPC_TO_M,
    KM_TO_M,
    YB_MEAN,
    YD_MEAN,
    load,
    v_bary_sq,
)
from sparc_paths import resolve_sparc_dir  # noqa: E402
from res_nova_physics_bridge import score_frozen_residuals  # noqa: E402


def build_rar_arrays(data_dir: Path) -> tuple[np.ndarray, np.ndarray, np.ndarray, int]:
    galaxies = load(data_dir)
    g_bar_all, g_obs_all, sig_all = [], [], []
    for g in galaxies:
        yb = YB_MEAN if g["has_bulge"] else 0.0
        vb2 = v_bary_sq(g, YD_MEAN, yb, 1.0)  # km^2/s^2
        r_m = g["r"] * KPC_TO_M
        vobs_m = g["vobs"] * KM_TO_M
        verr_m = g["verr"] * KM_TO_M
        g_bar = (vb2 * KM_TO_M**2) / r_m
        g_obs = vobs_m**2 / r_m
        sigma = 2.0 * vobs_m * verr_m / r_m
        ok = (g_bar > 0) & (g_obs > 0) & (sigma > 0)
        g_bar_all.append(g_bar[ok])
        g_obs_all.append(g_obs[ok])
        sig_all.append(sigma[ok])
    n_gal = len(galaxies)
    return (
        np.concatenate(g_bar_all),
        np.concatenate(g_obs_all),
        np.concatenate(sig_all),
        n_gal,
    )


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--data-dir", default=None, help="SPARC rotmod directory")
    ap.add_argument("--out", default=str(_HERE / "SPARC_BRIDGE_RESIDUALS.json"))
    args = ap.parse_args(argv)

    sparc_dir = resolve_sparc_dir(args.data_dir)
    g_bar, g_obs, sigma, n_gal = build_rar_arrays(sparc_dir)

    report = {
        "dataset": "SPARC-175 Rotmod_LTG (manifest-pinned *_rotmod.dat)",
        "n_galaxies": n_gal,
        "n_points": int(len(g_bar)),
        "units": "SI (m/s^2)",
        "conventions": {
            "YD": YD_MEAN,
            "YB": YB_MEAN,
            "fd": 1.0,
            "sigma_note": "velocity errors only; distance and M/L uncertainties excluded",
        },
        "a0_anchors": {},
    }
    for label, a0 in (("A0_HORIZON_cH0_2pi", A0_HORIZON), ("A0_MOND_1.2e-10", A0_MOND)):
        report["a0_anchors"][label] = score_frozen_residuals(g_bar, g_obs, sigma, a0=a0)

    report["report_sha256"] = hashlib.sha256(
        json.dumps(report, sort_keys=True).encode("utf-8")
    ).hexdigest()

    out = Path(args.out)
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    print(f"\nwrote {out}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
