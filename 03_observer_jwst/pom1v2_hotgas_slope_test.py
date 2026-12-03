#!/usr/bin/env python3
"""Run PREREG_POM1V2_HOTGAS_SLOPE_2026-12-03.md (committed 60721330 before this script). Nothing is fitted."""
import json, math, sys
from pathlib import Path
import numpy as np
from scipy.stats import chi2 as chi2d

ROOT = Path(__file__).resolve().parent
G, MSUN, KPC, A0 = 6.674e-11, 1.989e30, 3.0857e19, 1.1607e-10
LOGM, Q, RH = 10.61, 1.4, 300 * KPC


def g_law(gN):  # mu_std inverse: g * (g/a0)/sqrt(1+(g/a0)^2) = gN
    return np.sqrt(gN ** 2 / 2 + np.sqrt(gN ** 4 / 4 + gN ** 2 * A0 ** 2))


def main():
    d = json.loads((ROOT / "POM1V2_BLIND_KIDS_LEGACY_2026-11-26.json").read_text())
    bins = [b for b in d["GAMA_All4_reliable"]["bins"] if b["type"] == "ETG"]
    gbar = np.array([b["gbar"] for b in bins]); gobs = np.array([b["gobs"] for b in bins])
    err = np.array([b["err"] for b in bins]); gpred0 = np.array([b["g_pred"] for b in bins])
    Ms = 10 ** LOGM * MSUN
    R = np.sqrt(G * Ms / gbar)
    Mq = Q * Ms
    Mhot = 10 ** -5.414 * (Q * 10 ** LOGM) ** 1.47 * MSUN
    gN_q = G * Mq / R ** 2
    gN_h = G * (Mq + Mhot * np.minimum(R / RH, 1)) / R ** 2
    # use the file's own forward model as the reference and rescale by the law's ratio
    base = g_law(gbar)
    pred_q = gpred0 * g_law(gN_q) / base
    pred_h = gpred0 * g_law(gN_h) / base
    out = {}
    for k, p in (("a_frozen", gpred0), ("b_Q_only", pred_q), ("c_Q_hot_halo", pred_h)):
        c = float(np.sum(((gobs - p) / err) ** 2)); out[k] = {"chi2": round(c, 2), "dof": len(bins), "p": float(chi2d.sf(c, len(bins)))}
    x = np.log10(gbar / 1e-13); s = pred_h / gpred0
    slope = float(np.polyfit(x, s, 1)[0]) * 2
    out["predicted_d_eta_d_log_gbar"] = round(slope, 3)
    out["M_hot_over_QMstar"] = round(Mhot / Mq, 3)
    out["R_kpc"] = [round(r / KPC) for r in R]
    c = out["c_Q_hot_halo"]
    out["verdict"] = "PASS" if (c["p"] >= 0.01 and out["b_Q_only"]["chi2"] - c["chi2"] >= 4) else "FAIL"
    (ROOT / "POM1V2_HOTGAS_SLOPE_2026-12-03.json").write_text(json.dumps(out, indent=1))
    print(json.dumps(out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
