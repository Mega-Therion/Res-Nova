#!/usr/bin/env python3
"""Score SAMPLE_DISPERSION.md. Does not edit that file.

Uses the MaNGA DynPop extract and the shipped f_DM inverse a0_from_fdm.
Baryonic acceleration is (1 - f) * g_dyn from route B of the O4 anchor.
Velocity dispersion is Sigma_Re. Not a SPARC refit.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
DYN = HERE.parent / "o4_dynpop_anchor_2026-12-03"
sys.path.insert(0, str(DYN))
sys.path.insert(0, str(DYN.parents[1] / "02_galaxy_dynamics"))

import highz_a0_method as M  # noqa: E402
import run_dynpop_anchor as D  # noqa: E402


def sem_median(values):
    values = np.sort(np.asarray(values, float))
    n = len(values)
    if n < 4:
        return float("nan")
    # median absolute deviation, Gaussian-consistent, over sqrt(n)
    med = float(np.median(values))
    mad = float(np.median(np.abs(values - med)))
    return 1.4826 * mad / np.sqrt(n)


def score_population(g_bar, sigma, a0, n_bins=4, min_side=12):
    order = np.argsort(g_bar)
    g_bar, sigma, a0 = g_bar[order], sigma[order], a0[order]
    edges = np.quantile(g_bar, np.linspace(0.0, 1.0, n_bins + 1))
    edges[0] -= 1.0
    edges[-1] += 1.0
    bins = []
    signs = []
    for i in range(n_bins):
        sel = (g_bar >= edges[i]) & (g_bar < edges[i + 1])
        if int(sel.sum()) < 2 * min_side:
            bins.append({"i": i, "n": int(sel.sum()), "occupied": False})
            continue
        sig = sigma[sel]
        cut = float(np.median(sig))
        lo = a0[sel][sig <= cut]
        hi = a0[sel][sig > cut]
        if len(lo) < min_side or len(hi) < min_side:
            bins.append(
                {
                    "i": i,
                    "n": int(sel.sum()),
                    "occupied": False,
                    "n_low": int(len(lo)),
                    "n_high": int(len(hi)),
                }
            )
            continue
        med_lo, med_hi = float(np.median(lo)), float(np.median(hi))
        err = float(np.hypot(sem_median(lo), sem_median(hi)))
        delta = med_hi - med_lo
        significant = bool(np.isfinite(err) and abs(delta) > err)
        sign = int(np.sign(delta)) if significant else 0
        if significant:
            signs.append(sign)
        bins.append(
            {
                "i": i,
                "occupied": True,
                "n_low": int(len(lo)),
                "n_high": int(len(hi)),
                "g_bar_median": float(np.median(g_bar[sel])),
                "sigma_cut_km_s": cut,
                "a0_low_sigma": med_lo,
                "a0_high_sigma": med_hi,
                "delta_high_minus_low": delta,
                "error": err,
                "significant": significant,
                "sign": sign,
            }
        )
    occupied = [b for b in bins if b.get("occupied")]
    if not occupied:
        verdict = "INCONCLUSIVE"
    elif all(not b["significant"] for b in occupied):
        verdict = "MATCH"
    elif all(b["significant"] for b in occupied) and len(set(signs)) == 1:
        verdict = "SPLIT"
    else:
        verdict = "INCONCLUSIVE"
    return {"verdict": verdict, "bins": bins, "n": int(len(a0))}


def population(d, e, idx):
    view = D.route_B(d, e, idx)
    f = view["f"]
    g = np.exp(view["lng"])
    keep = (
        np.isfinite(f)
        & (f > D.F_KEEP[0])
        & (f < D.F_KEEP[1])
        & np.isfinite(g)
        & (g > 0)
    )
    keep &= np.isfinite(d["Sigma_Re"][idx]) & (d["Sigma_Re"][idx] > 0)
    idx = idx[keep]
    f, g = f[keep], g[keep]
    g_bar = (1.0 - f) * g
    a0 = M.a0_from_fdm(g, f)
    ok = np.isfinite(a0) & np.isfinite(g_bar) & (g_bar > 0)
    return g_bar[ok], d["Sigma_Re"][idx][ok], a0[ok]


def main():
    d = D.load_extract(DYN / "dynpop_extract.csv")
    e = D.derive(d)
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= D.Z_MIN)
    q &= np.isfinite(d["Sigma_Re"]) & (d["Sigma_Re"] > 0)
    q &= np.isfinite(e["g_Re_PLcyl"]) & (e["Re_kpc"] > 0)
    base = np.where(q)[0]
    early = base[~e["late"][base]]
    late = base[e["late"][base]]

    results = {}
    for name, idx in (("all_quality", base), ("early", early), ("late", late)):
        g_bar, sigma, a0 = population(d, e, idx)
        results[name] = score_population(g_bar, sigma, a0)

    # The sample's decision is the acceleration-matched comparison on the
    # quality sample. Early types are reported because the hot-gas failure
    # is an early-type record. Neither is a SPARC refit.
    primary = results["all_quality"]["verdict"]
    if primary == "MATCH":
        reading = "a0 stays an acceleration threshold; the phase adds no galactic variable beyond mu_std"
    elif primary == "SPLIT":
        reading = "the correction channel does work beyond acceleration"
    else:
        reading = "inconclusive; the constant acceleration threshold is unchanged"

    out = {
        "protocol": "SAMPLE_DISPERSION.md",
        "scored": True,
        "source": "o4_dynpop_anchor_2026-12-03/dynpop_extract.csv",
        "g_bar": "(1 - f) * g_dyn from route B, f_DM SPS/JAM",
        "dispersion": "Sigma_Re",
        "inverse": "highz_a0_method.a0_from_fdm",
        "hot_gas_record_faced": "03_observer_jwst/PREREG_POM1V2_HOTGAS_SLOPE_2026-12-03.md remains a failed slope. This score does not refit it.",
        "not_a_sparc_refit": True,
        "populations": results,
        "verdict": primary,
        "reading": reading,
        "tier": "[D] test outcome on an existing extract. No tier promotion. mu_dual not used.",
    }
    dest = HERE / "DISPERSION_SAMPLE_RESULT.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(
        json.dumps(
            {
                "verdict": out["verdict"],
                "reading": out["reading"],
                "populations": {k: v["verdict"] for k, v in results.items()},
                "n": {k: v["n"] for k, v in results.items()},
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
