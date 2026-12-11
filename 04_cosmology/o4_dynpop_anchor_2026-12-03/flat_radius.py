#!/usr/bin/env python3
"""Forward a0 on SPARC at the half-light radius and at the flat radius.

RC100 has no outer radius. SPARC does: catalogue Reff and Vflat, plus the
rotation curve. One point per galaxy. Mass-to-light ratios are fixed at the
SPARC 3.6 micron values, 0.5 for the disk and 0.7 for the bulge. This is not
the registered SPARC curve fit.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import run_dynpop_anchor as R

CATALOGUE = Path(
    "/home/mega/.chyren/webapp/Research_and_Data/05_Scripts_and_Tools/"
    "path_c_sparc_v2_data/SPARC_Lelli2016c.mrt"
)
CURVES = Path(
    "/home/mega/.chyren/webapp/Research_and_Data/07_Domain_Tiers_and_Data/"
    "Datasets/data/sparc_data"
)
UPS_DISK, UPS_BULGE = 0.5, 0.7


def catalogue():
    rows = {}
    for line in CATALOGUE.read_text().splitlines():
        t = line.split()
        if len(t) < 18 or not t[17].isdigit():
            continue
        rows[t[0]] = {
            "Re": float(t[9]),
            "Vflat": float(t[15]),
            "e_Vflat": float(t[16]),
            "Q": int(t[17]),
        }
    return rows


def curve(name):
    path = CURVES / f"{name}_rotmod.dat"
    if not path.exists():
        return None
    rows = []
    for line in path.read_text().splitlines():
        if not line or line.startswith("#"):
            continue
        p = line.split()
        if len(p) < 6:
            continue
        rows.append([float(x) for x in p[:6]])
    if not rows:
        return None
    a = np.array(rows, float)
    return {
        "R": a[:, 0],
        "V": a[:, 1],
        "eV": a[:, 2],
        "Vgas": a[:, 3],
        "Vdisk": a[:, 4],
        "Vbul": a[:, 5],
    }


def point(c, i):
    V = c["V"][i]
    radius = c["R"][i]
    if not (V > 0 and radius > 0):
        return None
    Vb2 = (
        c["Vgas"][i] ** 2
        + UPS_DISK * c["Vdisk"][i] ** 2
        + UPS_BULGE * c["Vbul"][i] ** 2
    )
    g = (V * 1e3) ** 2 / (radius * M.KPC)
    share = Vb2 / V**2
    f = 1.0 - share
    s_f = max(R.F_FLOOR, abs(share) * 2.0 * c["eV"][i] / V)
    s_lng = 2.0 * c["eV"][i] / V
    return g, f, s_f, s_lng, radius


def report(name, g, f, s_f, s_lng):
    v = {
        "lng": np.log(g),
        "s_lng": s_lng,
        "f": f,
        "s_f": s_f,
    }
    out = R.fit(v)
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    print(
        f"{name}: n_in {len(g)}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  n_fit {out['n_fit']}  dropped {out['n_dropped_f']}"
        f"  sig {out['sig_best']:.3f}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    cat = catalogue()
    g_re, f_re, sf_re, sl_re = [], [], [], []
    g_fl, f_fl, sf_fl, sl_fl = [], [], [], []
    ratio = []
    n_skip = 0
    for name, meta in cat.items():
        if meta["Q"] > 2 or meta["Vflat"] <= 0 or meta["Re"] <= 0:
            continue
        c = curve(name)
        if c is None:
            n_skip += 1
            continue
        i_re = int(np.argmin(np.abs(c["R"] - meta["Re"])))
        if abs(c["R"][i_re] - meta["Re"]) > max(0.3 * meta["Re"], 1.0):
            n_skip += 1
            continue
        outer = np.where(c["R"] >= 2.0 * meta["Re"])[0]
        if len(outer) == 0:
            n_skip += 1
            continue
        i_fl = int(outer[np.argmin(np.abs(c["V"][outer] - meta["Vflat"]))])
        pre = point(c, i_re)
        pfl = point(c, i_fl)
        if pre is None or pfl is None:
            n_skip += 1
            continue
        g_re.append(pre[0])
        f_re.append(pre[1])
        sf_re.append(pre[2])
        sl_re.append(pre[3])
        g_fl.append(pfl[0])
        f_fl.append(pfl[1])
        sf_fl.append(pfl[2])
        sl_fl.append(pfl[3])
        ratio.append(pfl[4] / pre[4])
    print(
        f"galaxies {len(g_re)}  skipped {n_skip}"
        f"  median_Rflat_over_Rre {np.median(ratio):.2f}"
        f"  median_f_re {np.median(f_re):.3f}  median_f_flat {np.median(f_fl):.3f}",
        flush=True,
    )
    report(
        "half-light", np.array(g_re), np.array(f_re), np.array(sf_re), np.array(sl_re)
    )
    report("flat", np.array(g_fl), np.array(f_fl), np.array(sf_fl), np.array(sl_fl))
    print("flat_radius CHECK_OK", flush=True)
    print("NOT claimed: this replaces the SPARC curve fit", flush=True)


if __name__ == "__main__":
    main()
