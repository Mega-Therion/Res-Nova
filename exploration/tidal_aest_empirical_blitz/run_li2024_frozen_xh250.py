#!/usr/bin/env python3
"""One-shot frozen x_H,low=250 tidal-AeST test on the 21 Li et al. (2024) clusters.

Reads PREREG_LI2024_XH250.md. Does not scan the screen.
"""

from __future__ import annotations

import importlib.util
import json
import math
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
RES = HERE.parents[1]
TABLES = RES / "02_galaxy_dynamics" / "clusters" / "li2024_erosita" / "tables"
APERTURES = (
    RES
    / "02_galaxy_dynamics"
    / "clusters"
    / "li2024_erosita"
    / "R500_R200_from_Mhydro.tsv"
)
XH = 250.0
STELLAR = 1.09

spec = importlib.util.spec_from_file_location(
    "blitz", HERE / "run_tidal_aest_empirical_blitz.py"
)
blitz = importlib.util.module_from_spec(spec)
spec.loader.exec_module(blitz)

KPC = 3.0856775814913673e19
MSUN = blitz.MSUN


def load_xyz(path: Path):
    r, y = [], []
    for line in path.read_text().splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        a = line.split()
        r.append(float(a[0]) * KPC)
        y.append(10.0 ** float(a[1]))
    return np.array(r), np.array(y)


def build(name: str, z: float, r500_kpc: float, r200_kpc: float):
    rg, mgas = load_xyz(TABLES / f"{name}_Mgas.dat")
    rh, mhyd = load_xyz(TABLES / f"{name}_Mhydro.dat")
    r5 = r500_kpc * KPC
    r2 = r200_kpc * KPC
    rv = r2 * (200.0 / 177.8) ** (1.0 / 3.0)
    if rv > rg[-1]:
        raise RuntimeError(f"{name}: rv beyond gas table")
    mb = STELLAR * mgas * MSUN
    # dM/dr on the published grid, held non-negative
    dmb = np.gradient(mb, rg)
    dmb = np.maximum(dmb, 0.0)
    rho = dmb / (4.0 * math.pi * np.maximum(rg, rg[1]) ** 2)
    rho[0] = rho[1]

    def rho_fn(r: float) -> float:
        return float(np.interp(r, rg, rho))

    def mb_fn(r: float) -> float:
        return float(np.interp(r, rg, mb))

    return {
        "name": name,
        "z": z,
        "R500": r5,
        "R200": r2,
        "rv": rv,
        "Mt500": float(np.interp(r5, rh, mhyd)) * MSUN,
        "Mt200": float(np.interp(r2, rh, mhyd)) * MSUN,
        "rho_fn": rho_fn,
        "Mb_fn": mb_fn,
        "direct_R200": True,
    }


def main() -> None:
    rows = []
    for line in APERTURES.read_text().splitlines()[1:]:
        if not line.strip():
            continue
        name, z, r5, m5, r2, m2 = line.split("\t")
        if r2 == "NA":
            continue
        cl = build(name, float(z), float(r5), float(r2))
        print(f"solving {name}", flush=True)
        out = blitz.eval_tidal_aest_with_dust(cl, XH)
        rec = {
            "name": name,
            "z": float(z),
            "R500_capped": out["R500_capped"],
            "R200_capped": out["R200_capped"],
            "dust_ratio": out["dust_ratio"],
            "mu_scale_cap": out["mu_scale_cap"],
            "S_at_R200_capped": out["S_at_R200_capped"],
            "direct_R200": True,
        }
        rows.append(rec)
        print(
            f"  R500={rec['R500_capped']:.4f} R200={rec['R200_capped']:.4f} cap={rec['mu_scale_cap']:.3f}",
            flush=True,
        )

    summary = blitz.summarize_xcop(rows, "R500_capped", "R200_capped")

    # 9/12 = 0.75. For 21 clusters the pre-registered count is 16, not the helper's 9.
    def gate(block, need):
        block = dict(block)
        block["pass"] = (0.80 <= block["median"] <= 1.25) and (
            block["n_in_0.7_1.4"] >= need
        )
        block["need"] = need
        return block

    s5 = gate(summary["all12_R500"], 16)
    s2 = gate(summary["all12_R200"], 16)
    verdict = "CLOSES" if s5["pass"] and s2["pass"] else "FAILS"
    payload = {
        "xH_low": XH,
        "n": len(rows),
        "R500": s5,
        "R200": s2,
        "verdict": verdict,
        "clusters": rows,
    }
    outp = HERE / "LI2024_FROZEN_XH250.json"
    outp.write_text(json.dumps(payload, indent=2))
    md = HERE / "LI2024_FROZEN_XH250.md"
    md.write_text(
        "\n".join(
            [
                "# Frozen tidal-AeST on 21 Li et al. (2024) clusters",
                "",
                f"- Screen: x_H,low = {XH} (no scan).",
                f"- Pre-registration: PREREG_LI2024_XH250.md",
                f"- N = {len(rows)}",
                f"- median R500 = {s5['median']} ({s5['n_in_0.7_1.4']}/{s5['total']} in [0.7, 1.4]); pass={s5['pass']}",
                f"- median R200 = {s2['median']} ({s2['n_in_0.7_1.4']}/{s2['total']} in [0.7, 1.4]); pass={s2['pass']}",
                f"- Verdict: **{verdict}**",
                "",
                "| cluster | R500 | R200 | mu cap |",
                "| --- | ---: | ---: | ---: |",
                *[
                    f"| {r['name']} | {r['R500_capped']:.4f} | {r['R200_capped']:.4f} | {r['mu_scale_cap']:.3f} |"
                    for r in rows
                ],
                "",
            ]
        )
    )
    print("VERDICT", verdict, flush=True)


if __name__ == "__main__":
    main()
