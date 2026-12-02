#!/usr/bin/env python3
"""Diagnostic check on P-OM-1 v2 blind KiDS-Legacy residuals using LensingMetricGeometry.

Tests whether the ETG vs LTG excess in DR5_New329_primary behaves like:
  (a) a constant Weyl slip / baryon-mass normalization shift (eta_eff = const), or
  (b) a radial/acceleration-dependent profile slope shift (eta_eff = eta0 + eta1 * log10(gbar/1e-13)).
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
DATA_JSON = ROOT / "03_observer_jwst" / "POM1V2_BLIND_KIDS_LEGACY_2026-11-26.json"


def fit_slip_models(bins: list[dict]) -> dict[str, dict]:
    out: dict[str, dict] = {}
    for gtype in ("LTG", "ETG"):
        sub = [b for b in bins if b["type"] == gtype]
        gbar = np.array([b["gbar"] for b in sub], dtype=float)
        gobs = np.array([b["gobs"] for b in sub], dtype=float)
        gpred = np.array([b["g_pred"] for b in sub], dtype=float)
        err = np.array([b["err"] for b in sub], dtype=float)

        # Baseline chi2 (eta = 1 => scale = (1 + eta)/2 = 1)
        chi2_base = float(np.sum(((gobs - gpred) / err) ** 2))

        # Model 1: constant scale s = (1 + eta0)/2 => g_model = s * gpred
        w = (gpred / err) ** 2
        s_const = float(np.sum(w * (gobs / gpred)) / np.sum(w))
        eta0_const = 2.0 * s_const - 1.0
        chi2_const = float(np.sum(((gobs - s_const * gpred) / err) ** 2))

        # Model 2: linear-in-log10(gbar) scale s(x) = s0 + s1 * x, x = log10(gbar / 1e-13)
        x = np.log10(gbar / 1e-13)
        X = np.column_stack([gpred / err, (x * gpred) / err])
        y = gobs / err
        coef, *_ = np.linalg.lstsq(X, y, rcond=None)
        s0, s1 = float(coef[0]), float(coef[1])
        g_lin = (s0 + s1 * x) * gpred
        chi2_lin = float(np.sum(((gobs - g_lin) / err) ** 2))
        dchi2_slope = chi2_const - chi2_lin

        out[gtype] = {
            "n_bins": len(sub),
            "chi2_base": chi2_base,
            "s_const": s_const,
            "eta0_const": eta0_const,
            "chi2_const": chi2_const,
            "s0_lin": s0,
            "s1_lin": s1,
            "eta_at_1e_13": 2.0 * s0 - 1.0,
            "d_eta_d_logg": 2.0 * s1,
            "chi2_lin": chi2_lin,
            "dchi2_slope": dchi2_slope,
        }
    return out


def main() -> int:
    data = json.loads(DATA_JSON.read_text(encoding="utf-8"))
    bins = data["DR5_New329_primary"]["bins"]
    res = fit_slip_models(bins)
    for gtype, r in res.items():
        print(
            f"{gtype}: chi2_base={r['chi2_base']:.2f}/{r['n_bins']} | "
            f"const_slip eta0={r['eta0_const']:.3f} (s={r['s_const']:.3f}) -> chi2={r['chi2_const']:.2f}/{r['n_bins']-1} | "
            f"slope d_eta/dlogg={r['d_eta_d_logg']:.3f} -> chi2={r['chi2_lin']:.2f}/{r['n_bins']-2} "
            f"(dchi2_slope={r['dchi2_slope']:.2f})"
        )
    # Sanity assertions
    assert res["LTG"]["chi2_base"] < 10.0
    assert res["ETG"]["chi2_base"] > 50.0
    assert res["ETG"]["eta0_const"] > 1.3
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
