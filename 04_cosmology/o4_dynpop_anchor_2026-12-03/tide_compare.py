#!/usr/bin/env python3
"""Tide g/R at fixed dark fraction, MaNGA against SPARC.

g/R is V^2/R^3 for a circular orbit. MaNGA uses the half-light radius of the
matched late types. SPARC uses the half-light point on the rotation curve.
Gas on means the Salpeter share times 1.10 and SPARC Vgas kept. Gas off drops
both. The acceleration g is the same quantity as in gas_compare.py.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import flat_radius as F
import highz_a0_method as M
import run_dynpop_anchor as R

EDGES = np.array([0.0, 0.2, 0.4, 0.6, 0.95])


def manga():
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["logMLobs_Re_SPS_Salp"]) & np.isfinite(d["logMLdyn_Re_PLcyl"])
    q &= (e["Re_kpc"] > 0) & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    g = e["g_Re_PLcyl"][matched]
    radius = e["Re_kpc"][matched] * M.KPC
    share = 10 ** (d["logMLobs_Re_SPS_Salp"][matched] - d["logMLdyn_Re_PLcyl"][matched])
    return g, radius, share


def sparc(with_gas):
    g, f, radius = [], [], []
    for name, meta in F.catalogue().items():
        if meta["Q"] > 2 or meta["Vflat"] <= 0 or meta["Re"] <= 0:
            continue
        c = F.curve(name)
        if c is None:
            continue
        i = int(np.argmin(np.abs(c["R"] - meta["Re"])))
        if abs(c["R"][i] - meta["Re"]) > max(0.3 * meta["Re"], 1.0):
            continue
        V = c["V"][i]
        rad = c["R"][i]
        if not (V > 0 and rad > 0):
            continue
        vb2 = F.UPS_DISK * c["Vdisk"][i] ** 2 + F.UPS_BULGE * c["Vbul"][i] ** 2
        if with_gas:
            vb2 = vb2 + c["Vgas"][i] ** 2
        g.append((V * 1e3) ** 2 / (rad * M.KPC))
        f.append(1.0 - vb2 / V**2)
        radius.append(rad * M.KPC)
    return np.array(g), np.array(f), np.array(radius)


def summarize(name, g, f, radius):
    tide = g / radius
    print(f"{name}  n {len(f)}", flush=True)
    med = {}
    for lo, hi in zip(EDGES[:-1], EDGES[1:]):
        m = (f > lo) & (f <= hi)
        if m.sum() == 0:
            print(f"  f ({lo:.2f},{hi:.2f}]  n 0", flush=True)
            continue
        med[(lo, hi)] = (
            float(np.median(tide[m])),
            float(np.median(g[m])),
            float(np.median(radius[m])),
        )
        t, gg, rr = med[(lo, hi)]
        print(
            f"  f ({lo:.2f},{hi:.2f}]  n {int(m.sum())}"
            f"  med_g {gg:.3e}  med_R_kpc {rr / M.KPC:.2f}  med_g/R {t:.3e}",
            flush=True,
        )
    return med


def ratios(label, a, b):
    print(label, flush=True)
    for key in a:
        if key not in b:
            continue
        lo, hi = key
        print(
            f"  f ({lo:.2f},{hi:.2f}]"
            f"  tide_ratio {a[key][0] / b[key][0]:.3f}"
            f"  g_ratio {a[key][1] / b[key][1]:.3f}"
            f"  R_ratio {a[key][2] / b[key][2]:.3f}",
            flush=True,
        )


def main() -> None:
    g, radius, share = manga()
    f_stars = 1.0 - share
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    m_stars = summarize("MaNGA Salpeter", g, f_stars, radius)
    m_gas = summarize("MaNGA Salpeter x 1.10", g, f_gas, radius)
    s_gas = summarize("SPARC with gas", *sparc(True))
    s_stars = summarize("SPARC stars only", *sparc(False))
    ratios("gas off", m_stars, s_stars)
    ratios("gas on", m_gas, s_gas)
    print("tide_compare CHECK_OK", flush=True)
    print("NOT claimed: g/R is the galaxy law", flush=True)


if __name__ == "__main__":
    main()
