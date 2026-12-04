#!/usr/bin/env python3
"""Residual of the dispersion split after the virial mass is removed.

Same MaNGA DynPop quality window and route B as run_dispersion_sample.py.
Does not edit SAMPLE_DISPERSION.md. Not a SPARC refit.

The virial piece is one global least-squares fit on the quality sample,
log10 M_dyn = a log10 Sigma_Re + b log10 R_e + c.
M_hat replaces M_dyn at fixed radius and fixed baryonic mass. The residual is
log10 a0(M_dyn) - log10 a0(M_hat). The same four-bin median split is then
applied to that residual. A second column holds log a0 after a within-bin
regression on the real JAM mass, split again on Sigma_Re.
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
sys.path.insert(0, str(HERE))

import highz_a0_method as M  # noqa: E402
import run_dynpop_anchor as D  # noqa: E402
import run_dispersion_sample as S  # noqa: E402


def sem(values):
    return S.sem_median(values)


def fit_virial(log_sigma, log_re, log_m):
    design = np.column_stack([log_sigma, log_re, np.ones_like(log_m)])
    coef, *_ = np.linalg.lstsq(design, log_m, rcond=None)
    pred = design @ coef
    resid = log_m - pred
    ss = float(np.sum((log_m - log_m.mean()) ** 2))
    r2 = 1.0 - float(np.sum(resid**2)) / ss
    return coef, pred, r2, float(resid.std())


def rows_for(d, e, idx):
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
    keep &= np.isfinite(d["logMt_Re_PLcyl"][idx])
    keep &= np.isfinite(e["Re_kpc"][idx]) & (e["Re_kpc"][idx] > 0)
    idx = idx[keep]
    f, g = f[keep], g[keep]
    g_bar = (1.0 - f) * g
    a0 = M.a0_from_fdm(g, f)
    ok = np.isfinite(a0) & np.isfinite(g_bar) & (g_bar > 0) & (f < 1.0)
    return {
        "g_bar": g_bar[ok],
        "sigma": d["Sigma_Re"][idx][ok],
        "a0": a0[ok],
        "f": f[ok],
        "g": g[ok],
        "log_m": d["logMt_Re_PLcyl"][idx][ok],
        "log_re": np.log10(e["Re_kpc"][idx][ok]),
        "log_sigma": np.log10(d["Sigma_Re"][idx][ok]),
    }


def a0_from_mass_ratio(g, f, m_ratio):
    """Replace M_dyn by m_ratio * M_dyn at fixed R and fixed M_bar."""
    g_hat = g * m_ratio
    m_bar_over_m_hat = (1.0 - f) / m_ratio
    f_hat = 1.0 - m_bar_over_m_hat
    return M.a0_from_fdm(g_hat, f_hat)


def score_quantity(g_bar, sigma, quantity, n_bins=4, min_side=12):
    order = np.argsort(g_bar)
    g_bar, sigma, quantity = g_bar[order], sigma[order], quantity[order]
    edges = np.quantile(g_bar, np.linspace(0.0, 1.0, n_bins + 1))
    edges[0] -= 1.0
    edges[-1] += 1.0
    bins = []
    signs = []
    for i in range(n_bins):
        sel = (g_bar >= edges[i]) & (g_bar < edges[i + 1])
        sig = sigma[sel]
        q = quantity[sel]
        finite = np.isfinite(q) & np.isfinite(sig)
        sig, q = sig[finite], q[finite]
        if len(q) < 2 * min_side:
            bins.append({"i": i, "n": int(len(q)), "occupied": False})
            continue
        cut = float(np.median(sig))
        lo = q[sig <= cut]
        hi = q[sig > cut]
        if len(lo) < min_side or len(hi) < min_side:
            bins.append(
                {
                    "i": i,
                    "n": int(len(q)),
                    "occupied": False,
                    "n_low": int(len(lo)),
                    "n_high": int(len(hi)),
                }
            )
            continue
        med_lo, med_hi = float(np.median(lo)), float(np.median(hi))
        err = float(np.hypot(sem(lo), sem(hi)))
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
                "median_low": med_lo,
                "median_high": med_hi,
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
    return {"verdict": verdict, "bins": bins, "n": int(np.isfinite(quantity).sum())}


def fixed_mass_residual(g_bar, sigma, a0, log_m, n_bins=4, min_side=12):
    """Within each g_bar bin, remove the linear JAM-mass trend, then split on Sigma."""
    order = np.argsort(g_bar)
    g_bar = g_bar[order]
    sigma, a0, log_m = sigma[order], a0[order], log_m[order]
    edges = np.quantile(g_bar, np.linspace(0.0, 1.0, n_bins + 1))
    edges[0] -= 1.0
    edges[-1] += 1.0
    residual = np.full_like(a0, np.nan)
    for i in range(n_bins):
        sel = np.where((g_bar >= edges[i]) & (g_bar < edges[i + 1]))[0]
        y = np.log10(a0[sel])
        x = log_m[sel]
        ok = np.isfinite(y) & np.isfinite(x)
        if ok.sum() < 4:
            continue
        design = np.column_stack([x[ok], np.ones(ok.sum())])
        coef, *_ = np.linalg.lstsq(design, y[ok], rcond=None)
        residual[sel[ok]] = y[ok] - design @ coef
    return score_quantity(g_bar, sigma, residual, n_bins=n_bins, min_side=min_side)


def apply_population(pack, coef):
    log_hat = coef[0] * pack["log_sigma"] + coef[1] * pack["log_re"] + coef[2]
    ratio = 10.0 ** (log_hat - pack["log_m"])
    a0_hat = a0_from_mass_ratio(pack["g"], pack["f"], ratio)
    both = np.isfinite(a0_hat) & (a0_hat > 0) & np.isfinite(pack["a0"])
    resid = np.full_like(pack["a0"], np.nan)
    resid[both] = np.log10(pack["a0"][both]) - np.log10(a0_hat[both])
    return {
        "n_finite_hat": int(both.sum()),
        "n": int(len(pack["a0"])),
        "raw": score_quantity(pack["g_bar"], pack["sigma"], np.log10(pack["a0"])),
        "virial_piece": score_quantity(
            pack["g_bar"][both], pack["sigma"][both], np.log10(a0_hat[both])
        ),
        "residual": score_quantity(pack["g_bar"], pack["sigma"], resid),
        "fixed_jam_mass": fixed_mass_residual(
            pack["g_bar"], pack["sigma"], pack["a0"], pack["log_m"]
        ),
    }


def main():
    d = D.load_extract(DYN / "dynpop_extract.csv")
    e = D.derive(d)
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= D.Z_MIN)
    q &= np.isfinite(d["Sigma_Re"]) & (d["Sigma_Re"] > 0)
    q &= np.isfinite(e["g_Re_PLcyl"]) & (e["Re_kpc"] > 0)
    base = np.where(q)[0]
    pack = rows_for(d, e, base)
    coef, pred, r2, rms = fit_virial(pack["log_sigma"], pack["log_re"], pack["log_m"])
    early_idx = base[~e["late"][base]]
    late_idx = base[e["late"][base]]
    populations = {
        "all_quality": apply_population(pack, coef),
        "early": apply_population(rows_for(d, e, early_idx), coef),
        "late": apply_population(rows_for(d, e, late_idx), coef),
    }
    primary = populations["all_quality"]["residual"]["verdict"]
    if primary == "MATCH":
        reading = "once the virial mass is removed, a0 stays an acceleration threshold"
    elif primary == "SPLIT":
        reading = "a residual split survives the virial mass, same direction in every occupied bin"
    else:
        reading = "the residual comparison is inconclusive"
    out = {
        "protocol_parent": "SAMPLE_DISPERSION.md",
        "removes": "global log10 M_dyn = a log10 Sigma_Re + b log10 R_e + c",
        "virial_fit": {
            "a_log_sigma": float(coef[0]),
            "b_log_re": float(coef[1]),
            "c": float(coef[2]),
            "r2": r2,
            "rms_dex": rms,
            "fit_on": "all_quality rows with finite route-B a0",
        },
        "quantity": "log10 a0(M_dyn) - log10 a0(M_hat), dex",
        "fixed_jam_mass": "within each g_bar bin, log10 a0 residual after linear log10 M_JAM, then split on Sigma_Re",
        "hot_gas_record_faced": "03_observer_jwst/PREREG_POM1V2_HOTGAS_SLOPE_2026-12-03.md remains a failed slope.",
        "not_a_sparc_refit": True,
        "populations": populations,
        "verdict": primary,
        "reading": reading,
        "tier": "[D] residual test. No tier promotion. The correction channel is not adopted from this file.",
    }
    dest = HERE / "VIRIAL_RESIDUAL_RESULT.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(
        json.dumps(
            {
                "virial": out["virial_fit"],
                "verdict": primary,
                "reading": reading,
                "n_finite_hat": {k: v["n_finite_hat"] for k, v in populations.items()},
                "n": {k: v["n"] for k, v in populations.items()},
                "raw": {k: v["raw"]["verdict"] for k, v in populations.items()},
                "virial_piece": {
                    k: v["virial_piece"]["verdict"] for k, v in populations.items()
                },
                "residual": {
                    k: v["residual"]["verdict"] for k, v in populations.items()
                },
                "fixed_jam_mass": {
                    k: v["fixed_jam_mass"]["verdict"] for k, v in populations.items()
                },
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
