#!/usr/bin/env python3
"""
O4 same-route z ~ 0 anchor from MaNGA DynPop: FROZEN RUN (protocol: PREREG.md in this folder).

Question: does the f_DM(<R) route of the O4 high-z test return an elevated a0 at z ~ 0 for
galaxies matched to RC100 in acceleration and stellar mass?
  phi = ln(a0_loc / A0_REF) / ln(a0_hz / A0_REF)
  HIGH if phi >= 0.6 | LOW if phi <= 0.3 | INTERMEDIATE otherwise.

Routes (f, g at one radius per galaxy):
  B (primary)  SPS route, Lu et al. 2024 technique (ii): f = 1 - (M*/L)_SPS,Chab (1 + mu_gas) / (M/L)_JAM,
               at R_e, JAM_cyl + PL total mass (HDU 10).
  A (secondary) SED route: f = 1 - 0.5 M*_NSA,Chab (1 + mu_gas) / M_JAM(< r_half), at the 3D half-light radius.
  C (secondary) JAM decomposition: f = fdm_Re of JAM_cyl + NFW (HDU 4), at R_e.
Estimator: repo-pinned 02_galaxy_dynamics/highz_a0_method.py JointA0Likelihood, route 'fdm'.

Usage:
  python3 run_dynpop_anchor.py --selftest            # synthetic injection-recovery; no DynPop values
  python3 run_dynpop_anchor.py [--extract CSV]       # the frozen run; writes DYNPOP_ANCHOR_RESULT.json
"""

import argparse
import csv
import json
import math
import sys
import time
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "02_galaxy_dynamics"))
import highz_a0_method as M  # noqa: E402

GM_SUN, KPC = M.GM_SUN, M.KPC
ARCSEC = math.pi / (180.0 * 3600.0)
LN10 = math.log(10.0)

# ------------------------------------------------------------------ frozen constants (PREREG.md)
A0_REF = 1.0351975860627206e-10   # SPARC, all 175 distances on the Planck scale (run C)
A0_O4 = 1.116e-10                 # O4 frozen H_const, reported for continuity only
H_DYNPOP, H_RC100 = 67.7, 70.0    # DynPop D_A: h = 0.677; RC100: H0 = 70
KD = H_RC100 / H_DYNPOP           # D(h=0.677) / D(H0=70) at fixed z
NSA_H = 0.677                     # NSA masses are lg(h^-2 Msun)
DIMF = 0.24                       # Salpeter -> Chabrier stellar M/L, dex
MU_GAS_LATE = 0.10                # gas/stars inside the radius, late types; 0 for early types
N_LATE = 2.5                      # NSA r-band Sersic n below this = late type
K_NN, SEED = 5, 20261203
SIG_LOGR_SPS = math.hypot(0.06, 0.04)
SIG_LOGR_SED = math.hypot(0.10, 0.04)
S_LNG = math.hypot(LN10 * 0.04, 0.10)
F_FLOOR, F_FLOOR_JAM = 0.02, 0.05
F_KEEP = (-0.5, 0.95)
Z_MIN = 0.01
PHI_HIGH, PHI_LOW = 0.6, 0.3
GRID = math.log(A0_REF) + np.arange(math.log(0.1), math.log(20.0) + 1e-9, 0.03)
O4_GRID = math.log(A0_O4) + np.arange(math.log(0.25), math.log(7.0) + 1e-9, 0.02)
O4_EDGES = [0.6, 1.2, 2.61]
O4_BIN_CHECK = [3.01e-10, 2.67e-10]   # per-bin a0_hat of the published RC100 table (2026-12-03 record)
SIG_EXT = (0.0, 0.05, 0.1, 0.2, 0.35, 0.5, 0.7)
HALO_TAGS = ["NFWcyl", "NFWsph", "fNFWcyl", "fNFWsph", "gNFWcyl", "gNFWsph"]
B_VARIANTS = [(dimf, mu, jam) for jam in ("PLcyl", "PLsph")
              for dimf in (0.21, 0.24, 0.27) for mu in (0.0, 0.10, 0.20)]


# ------------------------------------------------------------------ helpers
def phi(a0_loc, a0_hz, ref=A0_REF):
    return math.log(a0_loc / ref) / math.log(a0_hz / ref)


def category(p):
    return "HIGH" if p >= PHI_HIGH else ("LOW" if p <= PHI_LOW else "INTERMEDIATE")


def view(g, f, s_f):
    g = np.asarray(g, float)
    return {"lng": np.log(g), "s_lng": np.full(len(g), S_LNG),
            "f": np.asarray(f, float), "s_f": np.asarray(s_f, float)}


def fit(v, grid=GRID):
    keep = np.isfinite(v["f"]) & np.isfinite(v["lng"]) & (v["f"] > F_KEEP[0]) & (v["f"] < F_KEEP[1])
    vv = {k: np.asarray(x)[keep] for k, x in v.items()}
    L = M.JointA0Likelihood(vv, "fdm")
    s = L.fit(grid)
    ext = False
    if s["sig_best"] >= 0.35 - 1e-12:
        s = L.fit(grid, sig_grid=SIG_EXT)
        ext = True
    ci = lambda c: [None if x is None else math.exp(x) for x in c]  # noqa: E731
    return {"a0": math.exp(s["lna0_hat"]), "ci68": ci(s["ci68"]), "ci95": ci(s["ci95"]),
            "at_edge": s["at_edge"], "sig_best": s["sig_best"], "sig_grid_extended": ext,
            "n_fit": int(keep.sum()), "n_dropped_f": int((~keep).sum())}


def joint_min(grid, dchi):
    i = int(np.argmin(dchi))
    if 0 < i < len(grid) - 1:
        c = np.polyfit(grid[i - 1:i + 2], dchi[i - 1:i + 2], 2)
        if c[0] > 0:
            return float(-c[1] / (2 * c[0]))
    return float(grid[i])


# ------------------------------------------------------------------ RC100 (high-z level)
def rc100_level():
    d = M.load_rc100()
    z = d["z"]
    sel = np.arange(len(z))[z >= 0.6]
    assert len(sel) == 100
    bins = [sel[(z[sel] >= lo) & (z[sel] < hi)] for lo, hi in zip(O4_EDGES[:-1], O4_EDGES[1:])]
    check = []
    for b, want in zip(bins, O4_BIN_CHECK):
        a = math.exp(M.JointA0Likelihood(M.data_view(d, b, "fdm"), "fdm").fit(O4_GRID)["lna0_hat"])
        assert abs(a / want - 1) < 0.02, (a, want)
        check.append(a)
    d2 = dict(d)
    d2["lng"] = d["lng"] - math.log(KD)          # g = Vc^2/Re, Re proportional to D
    d2["fDM"] = 1.0 - KD * (1.0 - d["fDM"])       # M_bar/M_dyn proportional to D
    out = {"per_bin_check_published": check}
    for tag, dd in (("published_H0_70", d), ("rescaled_h0p677", d2)):
        tot = np.zeros_like(O4_GRID)
        for b in bins:
            tot += M.JointA0Likelihood(M.data_view(dd, b, "fdm"), "fdm").fit(O4_GRID)["dchi2_fn"][1]
        out[tag] = math.exp(joint_min(O4_GRID, tot))
    lng_t = d2["lng"][sel]
    lm_t = d["logMstar"][sel] + 2 * math.log10(KD)
    return out, lng_t, lm_t


# ------------------------------------------------------------------ DynPop sample and routes
def load_extract(path):
    with open(path) as fh:
        rows = list(csv.DictReader(fh))
    d = {}
    for k in rows[0]:
        d[k] = np.array([r[k] for r in rows]) if k == "plateifu" else np.array([float(r[k]) for r in rows])
    return d


def derive(d):
    e = {}
    with np.errstate(all="ignore"):
        R = d["Re_arcsec_MGE"] * d["DA"] * 1e3 * ARCSEC
        rh = d["rhalf_arcsec_PLcyl"] * d["DA"] * 1e3 * ARCSEC
        e["Re_kpc"], e["rhalf_kpc"] = R, rh
        e["logMstar_NSA"] = d["nsa_elpetro_mass"] - 2 * math.log10(NSA_H)
        e["late"] = d["nsa_sersic_n"] < N_LATE
        for tag in ("PLcyl", "PLsph", "NFWcyl"):
            e["g_Re_" + tag] = GM_SUN * 10 ** d["logMt_Re_" + tag] / (R * KPC) ** 2
        e["g_rhalf_PLcyl"] = GM_SUN * 10 ** d["logMt_rhalf_PLcyl"] / (rh * KPC) ** 2
    return e


def route_B(d, e, idx, jam="PLcyl", dimf=DIMF, mu_late=MU_GAS_LATE, shift=0.0):
    mu = np.where(e["late"][idx], mu_late, 0.0)
    r = 10 ** (d["logMLobs_Re_SPS_Salp"][idx] - dimf - d["logMLdyn_Re_" + jam][idx] + shift) * (1 + mu)
    return view(e["g_Re_" + jam][idx], 1 - r, np.maximum(F_FLOOR, r * LN10 * SIG_LOGR_SPS))


def route_A(d, e, idx, mu_late=MU_GAS_LATE):
    mu = np.where(e["late"][idx], mu_late, 0.0)
    r = 0.5 * 10 ** (e["logMstar_NSA"][idx] - d["logMt_rhalf_PLcyl"][idx]) * (1 + mu)
    return view(e["g_rhalf_PLcyl"][idx], 1 - r, np.maximum(F_FLOOR, r * LN10 * SIG_LOGR_SED))


def route_C(d, e, idx):
    spread = np.std(np.vstack([d["fdm_Re_" + t][idx] for t in HALO_TAGS]), axis=0)
    return view(e["g_Re_NFWcyl"][idx], d["fdm_Re_NFWcyl"][idx], np.maximum(F_FLOOR_JAM, spread))


def nn_match(pool, lng_pool, lm_pool, lng_t, lm_t, k=K_NN, seed=SEED):
    sg, sm = float(np.std(lng_t)), float(np.std(lm_t))
    order = np.random.default_rng(seed).permutation(len(lng_t))
    used = np.zeros(len(pool), bool)
    chosen, dist = [], []
    for j in order:
        dd = ((lng_pool - lng_t[j]) / sg) ** 2 + ((lm_pool - lm_t[j]) / sm) ** 2
        dd[used] = np.inf
        nn = np.argsort(dd)[:k]
        nn = nn[np.isfinite(dd[nn])]
        used[nn] = True
        chosen.extend(pool[nn].tolist())
        dist.extend(np.sqrt(dd[nn]).tolist())
    return np.array(chosen, int), np.array(dist)


def run(extract_path):
    t0 = time.time()
    hz, lng_t, lm_t = rc100_level()
    a0_hz = hz["rescaled_h0p677"]
    d = load_extract(extract_path)
    e = derive(d)
    need = ["logMLobs_Re_SPS_Salp", "logMLdyn_Re_PLcyl", "logMLdyn_Re_PLsph", "logMt_Re_PLcyl",
            "logMt_Re_PLsph", "logMt_rhalf_PLcyl", "rhalf_arcsec_PLcyl", "logMt_Re_NFWcyl",
            "nsa_elpetro_mass", "nsa_sersic_n", "DA", "Re_arcsec_MGE"] + ["fdm_Re_" + t for t in HALO_TAGS]
    counts = {"catalogue": int(len(d["z"]))}
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1)
    counts["qual_ge1_drp3qual1"] = int(q.sum())
    q &= d["z"] >= Z_MIN
    counts["z_ge_0p01"] = int(q.sum())
    fin = np.all([np.isfinite(d[k]) for k in need], axis=0) & (e["Re_kpc"] > 0) & (e["rhalf_kpc"] > 0)
    fin &= (d["nsa_elpetro_mass"] > 0)
    q &= fin
    counts["finite_inputs"] = int(q.sum())
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    with np.errstate(invalid="ignore"):
        win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
        win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    late_pool = np.where(q & win & e["late"])[0]
    early_pool = np.where(q & win & ~e["late"])[0]
    counts["window_late"], counts["window_early"] = int(len(late_pool)), int(len(early_pool))

    lg_all = np.log(e["g_Re_PLcyl"])
    prim, dist = nn_match(late_pool, lg_all[late_pool], e["logMstar_NSA"][late_pool], lng_t, lm_t)
    etg, dist_e = nn_match(early_pool, lg_all[early_pool], e["logMstar_NSA"][early_pool], lng_t, lm_t)
    counts["primary_matched"], counts["early_matched"] = int(len(prim)), int(len(etg))

    res = {"routes": {}, "variants_B": [], "diagnostics": {}}
    pB = fit(route_B(d, e, prim))
    res["routes"]["B_primary"] = pB
    res["routes"]["A_sed"] = fit(route_A(d, e, prim))
    res["routes"]["C_jam_nfw"] = fit(route_C(d, e, prim))
    for dimf, mu, jam in B_VARIANTS:
        r = fit(route_B(d, e, prim, jam=jam, dimf=dimf, mu_late=mu))
        r.update({"dimf": dimf, "mu_gas_late": mu, "jam": jam})
        res["variants_B"].append(r)

    res["diagnostics"]["D1_early_types_routeB"] = fit(route_B(d, e, etg))
    qs = np.percentile(lg_all[prim], [25, 50, 75])
    quart = np.digitize(lg_all[prim], qs)
    res["diagnostics"]["D2_acceleration_quartiles_routeB"] = [
        dict(fit(route_B(d, e, prim[quart == k])),
             g_median=float(np.exp(np.median(lg_all[prim][quart == k])))) for k in range(4)]
    lo, hi = -0.6, 0.6
    for _ in range(9):
        mid = 0.5 * (lo + hi)
        a = fit(route_B(d, e, prim, shift=mid))["a0"]
        lo, hi = (lo, mid) if a < a0_hz else (mid, hi)
    res["diagnostics"]["D3_baryon_shift_dex_to_reach_a0_hz"] = 0.5 * (lo + hi)

    for key, r in list(res["routes"].items()) + [("variant", v) for v in res["variants_B"]] + \
            [("D1", res["diagnostics"]["D1_early_types_routeB"])]:
        r["phi"] = phi(r["a0"], a0_hz)
        r["category"] = category(r["phi"])
    band = [v["phi"] for v in res["variants_B"]]
    cats = {v["category"] for v in res["variants_B"]}
    primary_cat = pB["category"]
    robust = cats == {primary_cat}
    route_dep = len({res["routes"][k]["category"] for k in res["routes"]}) > 1
    verdict = primary_cat + (" (ROBUST)" if robust else " (SENSITIVE)") + (" ROUTE-DEPENDENT" if route_dep else "")

    out = {
        "protocol": "04_cosmology/o4_dynpop_anchor_2026-12-03/PREREG.md",
        "a0_ref": A0_REF, "a0_o4_const": A0_O4,
        "rc100": hz, "a0_hz": a0_hz,
        "window": {"g": [float(g_lo), float(g_hi)], "logMstar": [float(m_lo), float(m_hi)]},
        "counts": counts,
        "match_distance": {"primary_median": float(np.median(dist)), "primary_max": float(np.max(dist)),
                           "early_median": float(np.median(dist_e)), "early_max": float(np.max(dist_e))},
        "primary_x_median": float(np.median(e["g_Re_PLcyl"][prim]) / A0_REF),
        "results": res,
        "phi_band_routeB_variants": [min(band), max(band)],
        "verdict": verdict,
        "epistemic_tag": "[D]",
        "run_seconds": round(time.time() - t0, 1),
    }
    p = HERE / "DYNPOP_ANCHOR_RESULT.json"
    p.write_text(json.dumps(out, indent=2) + "\n")
    print(json.dumps({k: out[k] for k in ("a0_hz", "counts", "phi_band_routeB_variants", "verdict")}, indent=1))
    print("B_primary", pB)
    print("wrote", p)
    return out


# ------------------------------------------------------------------ self-test (synthetic only)
def selftest():
    hz, lng_t, lm_t = rc100_level()
    rng = np.random.default_rng(7)
    ok = True
    for mult in (1.0, 2.7):
        a0 = A0_REF * mult
        lng = rng.choice(lng_t, 500) + rng.normal(0, 0.1, 500)
        g = np.exp(lng)
        gbar = M.mu_std(g / a0) * g
        gt = M.g_pred(gbar, a0) * np.exp(rng.normal(0, 0.1, 500))
        ft = 1 - gbar / gt
        sf = np.maximum(F_FLOOR, (1 - ft) * LN10 * SIG_LOGR_SPS)
        v = view(gt * np.exp(rng.normal(0, S_LNG, 500)), ft + rng.normal(0, sf), sf)
        r = fit(v)
        good = abs(r["a0"] / a0 - 1) < 0.15
        ok &= good
        print(f"inject a0 = {mult:.1f} x A0_REF -> recovered {r['a0'] / A0_REF:.3f} x  "
              f"sig_best {r['sig_best']}  n {r['n_fit']}  {'OK' if good else 'FAIL'}")
    a_hz = 2.7 * A0_REF
    ok &= category(phi(A0_REF * 1.05, a_hz)) == "LOW" and category(phi(A0_REF * 2.5, a_hz)) == "HIGH"
    print("RC100 level (diagnostic):", {k: (v if isinstance(v, list) else round(v / A0_REF, 3))
                                         for k, v in hz.items()})
    print("SELFTEST", "PASS" if ok else "FAIL")
    return ok


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--selftest", action="store_true")
    ap.add_argument("--extract", default=str(HERE / "dynpop_extract.csv"))
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if selftest() else 1)
    run(a.extract)
