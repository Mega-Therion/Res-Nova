#!/usr/bin/env python3
"""Is the z≈0 offset a mass climb or a flat factor?

mu_std at one a0 inverts to a flat a0_hat. A missed baryon mass climbs with
acceleration. Route C has no IMF. Quartiles of its a0_hat say which shape
the leftover  has. Cylinder versus NFW says whether that factor is the
mass model's acceleration.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(
    0, str(Path(__file__).resolve().parents[1].parent / "02_galaxy_dynamics")
)

import highz_a0_method as M
import run_dynpop_anchor as R


def primary(d, e):
    hz, lng_t, lm_t = R.rc100_level()
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    need = [
        "logMt_Re_PLcyl",
        "logMt_Re_NFWcyl",
        "fdm_Re_NFWcyl",
        "nsa_elpetro_mass",
        "nsa_sersic_n",
    ]
    fin = np.all([np.isfinite(d[k]) for k in need], axis=0) & (e["Re_kpc"] > 0)
    q &= fin & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    prim, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    return prim, hz["rescaled_h0p677"]


def quartiles(g_bar, a0):
    edges = np.quantile(g_bar, np.linspace(0, 1, 5))
    out = []
    for i in range(4):
        sel = (g_bar >= edges[i]) & (
            g_bar <= edges[i + 1] if i == 3 else g_bar < edges[i + 1]
        )
        out.append(float(np.median(a0[sel])))
    return out


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    prim, a0_hz = primary(d, e)
    ref = R.A0_REF
    c = R.route_C(d, e, prim)
    b = R.route_B(d, e, prim)
    g_c = np.exp(c["lng"])
    f_c = c["f"]
    a0_c = M.a0_from_fdm(g_c, f_c)
    ok = np.isfinite(a0_c)
    g_bar = (1.0 - f_c[ok]) * g_c[ok]
    ratios = quartiles(g_bar, a0_c[ok] / ref)
    # f implied by mu_std's fDM inverse at SPARC's a0.
    r = ref / g_c[ok]
    f_std = 1.0 - 1.0 / np.sqrt(1.0 + r * r)
    f_ratio = quartiles(g_bar, f_c[ok] / f_std)
    back = M.a0_from_fdm(g_c[ok], f_std)
    if np.nanmax(np.abs(back / ref - 1.0)) > 1e-6:
        raise SystemExit("f_std does not invert to SPARC a0")
    g_pl = e["g_Re_PLcyl"][prim]
    g_nfw = e["g_Re_NFWcyl"][prim]
    g_ratio = float(np.median(g_pl / g_nfw))
    print(
        f"n {len(prim)}  route C quartile a0/A0_REF: "
        + " ".join(f"{v:.3f}" for v in ratios)
    )
    print(f"quartile max/min {max(ratios) / min(ratios):.3f}")
    print("f_NFW / f_mu_std quartiles: " + " ".join(f"{v:.3f}" for v in f_ratio))
    print(f"median g_PLcyl/g_NFWcyl {g_ratio:.3f}")
    print(f"median route C a0/A0_REF {float(np.nanmedian(a0_c / ref)):.3f}")
    b_a0 = M.a0_from_fdm(np.exp(b["lng"]), b["f"])
    print(f"median route B a0/A0_REF {float(np.nanmedian(b_a0 / ref)):.3f}")
    if max(ratios) / min(ratios) > 1.5:
        print("shape CLIMB")
    else:
        print("shape FLAT")
    print("offset_shape CHECK_OK")
    print(f"RC100 level kept for the match only: {a0_hz:.3e}")


if __name__ == "__main__":
    main()
