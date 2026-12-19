#!/usr/bin/env python3
"""K(Q) parameter fix: AeST Cosh background vs the corpus CMB+BAO+SN likelihood.

TARGET_D7 section 3 leaves K(Q) = -F(0,Q)/2 "a separate, still-unmade
modelling decision". TARGET_D5 adopted SZ's Cosh form
    K(Q) = -2 Lambda + 2 K2 Z0^2 [cosh Z - 1],  Z = (Q - Q0)/Z0
with exact background Z(a) = arcsinh(A/a^3), A = 2 w0 / r, r = Z0/Q0,
and showed the quadratic model is excluded while Cosh closes inside the
window 2.5e-8 << r <=~ 2e-2 (w(a=1e-4) <= 0.02).

What stayed free: (Lambda, K2, Q0, Z0) -- equivalently (Omega_Lambda,
w0, r) once mu is traded for w0. This script does the two computations
the corpus can actually do today:

  PART A -- likelihood surface. Plug the exact AeST background density
  rho_phi(a) = rho_phi0 a^-3 B(a)/B(1),
      B(a) = 1 + r Z(a) - r tanh(Z(a)/2),   Z(a) = arcsinh(A/a^3),
  into E(z) on top of the ln2 best-fit background from
  O3_LN2_CMB_BAO_SN_2026-11-25 (h=0.68021, omega_m=0.30676,
  omega_b=0.0224513), and evaluate the SAME compressed likelihoods
  (CHW Planck distance priors + DESI DR2 BAO + Pantheon+). Scan
  (w0, r). Question: does the CMB+BAO+SN data allow the region
  w0 >=~ 1.6e-8 that the quasistatic bound mu^-1 >=~ 1 Mpc requires
  (K_B=0.5, Q0=0.1 Mpc^-1)? SZ's own Fig-1 point sits at w0=1.42e-12,
  mu^-1=10 kpc -- 100x below their own stated requirement
  (TARGET_D5 section 2.5 item 3, the genuinely open literature item).

  PART B -- r_C vs real galaxies. SZ's oscillatory-regime estimate
  r_C ~ (r_M mu^-2)^(1/3). Compute r_M = sqrt(G M_bar / a0) and r_C
  for the 175 SPARC galaxies at mu^-1 = 10 kpc (SZ point), 100 kpc,
  and 1 Mpc (corpus floor), and compare r_C to the outermost measured
  radius R_last of each rotation curve. If r_C < R_last the
  quasistatic MOND solution is oscillatory across part of the data
  the fit uses -- the quantitative form of the tension.

Honesty boundary: background-level only. Perturbation-sector
constraints (c_s^2, M_gap^2, the running lambda_s(Q) of PR #226) are
NOT evaluated here; a chi2-consistent (w0, r) is necessary, not
sufficient, for K(Q). M_bar uses Upsilon=0.5 Msun/Lsun at 3.6um
(SPARC convention); 0.7 and 1.0 are reported as sensitivity.
"""
import json
import math
import sys
import time
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import cosmo_data as cd
import ceiling_model_cmb_bao_sn as m
from ceiling_model_bao_sn import load_bao
from omega_ln2_pantheonplus import load_data, official_mask, load_cov, chi2_marginalized

# ---- fixed background: O3 ln2 best-fit (Pantheon+ combo A) ----
H_FIT = 0.6802080634499508
OM_FIT = 0.306763080886744      # total matter Omega_m0 (baryons + phi-dust + nu)
OB_H2 = 0.022451262992013457    # omega_b = Omega_b h^2
LN2 = math.log(2.0)
KB = 0.5                        # corpus working point (d3_alpha, SZ Fig1)
Q0_MPC = 0.1                    # Mpc^-1, SZ Fig1 / corpus working point
A0_MS2 = 1.2e-10                 # MOND acceleration, m/s^2
GMSUN = 4.30091e-6               # kpc (km/s)^2 per Msun
# 1 (km/s)^2/kpc = (1000 m/s)^2 / (3.085677581e19 m) = 3.24078e-14 m/s^2
A0_KMS2_PER_KPC = A0_MS2 / 3.240779263e-14   # = 3702.8 (km/s)^2/kpc


def phi_fraction_today(om0, ob_h2, h):
    return om0 - ob_h2 / h**2


def aest_B(a, w0, r):
    """Bracket factor B(a) = 1 + r Z - r tanh(Z/2), Z = arcsinh(A/a^3)."""
    A = 2.0 * w0 / r
    s = A / a**3
    Z = np.arcsinh(s)
    return 1.0 + r * Z - r * np.tanh(0.5 * Z)


def make_E_aest(h, om0, ob_h2, w0, r):
    orad = m.omega_r(om0, h)
    ol = 1.0 - om0 - orad
    ob_frac = ob_h2 / h**2
    phi0 = om0 - ob_frac
    if w0 <= 0:
        fphi = lambda a: np.ones_like(np.asarray(a, dtype=float))
    else:
        B1 = float(aest_B(np.array([1.0]), w0, r)[0])
        def fphi(a):
            a = np.asarray(a, dtype=float)
            return aest_B(a, w0, r) / B1
    def E(z):
        a = 1.0 / (1.0 + np.asarray(z, dtype=float))
        return np.sqrt(orad * (1 + z) ** 4
                       + ob_frac * (1 + z) ** 3
                       + phi0 * (1 + z) ** 3 * fphi(a)
                       + ol)
    return E, om0


def mu_inv_mpc(w0, h=H_FIT, om0=OM_FIT, kb=KB):
    """mu = sqrt(2 K2/(2-KB)) Q0 ; w0 = 3 H0^2 Om0 / (2 mu^2 (2-KB))
    => mu^-1 [Mpc] = sqrt(2 w0 (2-KB) / (3 H0^2 Om0)).
    CORRECTED 2026-12-19: the factor 2 was dropped in the first run;
    without it SZ's point gives 6.7 kpc instead of their 10 kpc."""
    H0 = h / 2997.92458                      # Mpc^-1
    return math.sqrt(2.0 * w0 * (2 - kb) / (3 * H0**2 * om0))


def build_likelihoods():
    zb, db, qb, Cb = load_bao(cd.path("desi_mean"), cd.path("desi_cov"))
    Cbi = np.linalg.inv(Cb)
    zhel_all, zhd_all, mb_all = load_data(cd.path("pantheon_dat"))
    ww = official_mask(zhd_all)
    zhel, zhd, mb = zhel_all[ww], zhd_all[ww], mb_all[ww]
    sinv = np.linalg.inv(load_cov(cd.path("pantheon_cov"))[np.ix_(ww, ww)])
    zsn = np.linspace(0, float(zhd.max()) * 1.0000001, 200001)

    def chi_bao(E, h, om0, ob):
        rd = m.rd_mpc(ob, om0 * h**2)
        dh0 = m.CKMS / (100 * h)
        DM = m.dm_over(E, zb) * dh0 / rd
        DH = dh0 / E(zb) / rd
        DV = (zb * DM**2 * DH) ** (1 / 3)
        pred = np.array([{"DM_over_rs": DM[i], "DH_over_rs": DH[i],
                          "DV_over_rs": DV[i]}[qb[i]] for i in range(len(zb))])
        rr = db - pred
        return float(rr @ Cbi @ rr)

    def chi_sn(E):
        ez = E(zsn)
        dc = np.concatenate(([0.0], np.cumsum((1 / ez)[1:] + (1 / ez)[:-1])
                             * 0.5 * np.diff(zsn)))
        mu = 5 * np.log10((1 + zhel) * np.interp(zhd, zsn, dc)) + 25.0
        return chi2_marginalized(mb, mu, sinv)

    def total(E, h, om0, ob):
        c1 = m.cmb_chi2(E, h, om0, ob)[0]
        return c1 + chi_bao(E, h, om0, ob) + chi_sn(E)

    return total


def part_a(total):
    w0_grid = [0.0] + list(np.logspace(-13, -7, 13))
    r_grid = [1e-4, 3e-4, 1e-3, 3e-3, 1e-2, 2e-2, 4e-2]
    # reference: LCDM at same background = w0 -> 0 limit
    E0, _ = make_E_aest(H_FIT, OM_FIT, OB_H2, 0.0, 1e-3)
    chi_ref = total(E0, H_FIT, OM_FIT, OB_H2)
    print(f"reference LCDM(ln2 bg): chi2 = {chi_ref:.3f}", flush=True)

    rows = []
    t0 = time.time()
    for w0 in w0_grid:
        for r in r_grid:
            E, _ = make_E_aest(H_FIT, OM_FIT, OB_H2, w0, r)
            chi = total(E, H_FIT, OM_FIT, OB_H2)
            rows.append({"w0": w0, "r": r, "chi2": chi,
                         "dchi2": chi - chi_ref,
                         "mu_inv_Mpc": (None if w0 == 0 else mu_inv_mpc(w0))})
            print(f"w0={w0:.3e} r={r:.3e} chi2={chi:.2f} "
                  f"d={chi - chi_ref:+.3f} "
                  f"mu^-1={rows[-1]['mu_inv_Mpc']}", flush=True)
    print(f"grid done in {time.time() - t0:.0f}s", flush=True)

    # allowed region: min and Delta-chi2 contours (2 shape params)
    best = min(rows, key=lambda x: x["chi2"])
    per_w = {}
    for w in w0_grid:
        cand = [x for x in rows if x["w0"] == w]
        per_w[w] = min(cand, key=lambda x: x["chi2"])
    return {"chi2_ref": chi_ref, "grid": rows, "best": best,
            "best_per_w0": per_w}


def part_a_profile(total):
    """Can (h, om0, ob) absorb the AeST drift? Profile the three
    background parameters at fixed (w0, r) -- the question TARGET_D5
    section 2.5 says SZ's own fit answers 'yes' for r=1e-2 by moving
    Omega_ch^2 by ~4%. Test whether the corpus likelihood agrees, and
    whether the mu^-1 >= 1 Mpc strip survives."""
    from scipy.optimize import minimize
    p0 = [H_FIT, OM_FIT, OB_H2]

    def chi_at(w0, r, p):
        h, om0, ob = p
        if not (0.6 < h < 0.75 and 0.25 < om0 < 0.36 and 0.018 < ob < 0.027):
            return 1e9
        E, _ = make_E_aest(h, om0, ob, w0, r)
        return total(E, h, om0, ob)

    # reference profile: LCDM (w0=0) free fit, for fair Delta-chi2
    fl = minimize(lambda p: chi_at(0.0, 1e-3, p), p0, method="Nelder-Mead",
                  options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
    chi_lcdm = fl.fun
    print(f"profiled LCDM: chi2={chi_lcdm:.3f} at h={fl.x[0]:.4f} "
          f"om={fl.x[1]:.4f} ob={fl.x[2]:.5f}", flush=True)

    points = [
        ("SZ_fig1", 1.42e-12, 1e-2),
        ("SZ_r_small", 1.42e-12, 1e-3),
        ("floor_r1e-4", 3.162e-8, 1e-4),
        ("floor_r1e-3", 3.162e-8, 1e-3),
        ("floor_r3e-3", 3.162e-8, 3e-3),
        ("floor_r1e-2", 3.162e-8, 1e-2),
        ("mid_w1e-10_r1e-3", 1e-10, 1e-3),
        ("mid_w1e-10_r1e-2", 1e-10, 1e-2),
    ]
    out = {"lcdm_profile": {"chi2": chi_lcdm, "h": fl.x[0],
                            "om0": fl.x[1], "ob_h2": fl.x[2]}, "points": []}
    for name, w0, r in points:
        f = minimize(lambda p: chi_at(w0, r, p), list(fl.x),
                     method="Nelder-Mead",
                     options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
        rec = {"name": name, "w0": w0, "r": r, "chi2": f.fun,
               "dchi2_vs_lcdm": f.fun - chi_lcdm,
               "h": f.x[0], "om0": f.x[1], "ob_h2": f.x[2],
               "mu_inv_Mpc": mu_inv_mpc(w0)}
        out["points"].append(rec)
        print(f"{name}: w0={w0:.2e} r={r:.1e} chi2={f.fun:.2f} "
              f"d={rec['dchi2_vs_lcdm']:+.2f} h={f.x[0]:.4f} "
              f"om={f.x[1]:.4f} mu^-1={rec['mu_inv_Mpc']:.3f}", flush=True)
    return out


def part_b():
    """r_C ~ (r_M mu^-2)^{1/3} vs R_last for the SPARC sample."""
    sparc = HERE.parent / "02_galaxy_dynamics"
    master = sparc / "sparc_catalogue" / "SPARC_Lelli2016c.mrt"
    data_dir = sparc / "sparc_data"
    gals = {}
    for line in open(master):
        p = line.split()
        if len(p) > 15 and p[0][0].isalpha() and p[1].isdigit():
            try:
                gals[p[0]] = {"D": float(p[2]), "L36": float(p[7]),
                              "Vflat": float(p[15])}
            except ValueError:
                pass
    # outermost measured radius per galaxy
    rlast = {}
    for f in data_dir.glob("*_rotmod.dat"):
        name = f.name.replace("_rotmod.dat", "")
        rmax = 0.0
        for ln in open(f):
            if ln.startswith("#") or not ln.strip():
                continue
            try:
                rmax = max(rmax, float(ln.split()[0]))
            except (ValueError, IndexError):
                pass
        rlast[name] = rmax

    mu_inv_kpc = {"SZ_10kpc": 10.0, "mid_100kpc": 100.0, "floor_1Mpc": 1000.0}
    ups = [0.5, 0.7, 1.0]
    out = {"n_galaxies": len(gals), "n_with_rlast": len(rlast),
           "a0_m_s2": A0_MS2, "upsilon_grid": ups, "by_mu": {}}
    for mu_name, mu_kpc in mu_inv_kpc.items():
        for ups_val in ups:
            n_in = n_out = 0
            ratios = []
            for name, g in gals.items():
                if name not in rlast or rlast[name] <= 0:
                    continue
                Mbar = ups_val * g["L36"] * 1e9           # Msun
                GM = GMSUN * Mbar                        # kpc (km/s)^2
                rM = math.sqrt(GM / A0_KMS2_PER_KPC)     # kpc
                rC = (rM * mu_kpc**2) ** (1.0 / 3.0)     # kpc
                ratios.append(rC / rlast[name])
                if rC < rlast[name]:
                    n_in += 1
                else:
                    n_out += 1
            ratios = np.array(ratios)
            out["by_mu"][f"{mu_name}|U={ups_val}"] = {
                "n": int(len(ratios)),
                "frac_rC_inside_Rlast": float(np.mean(ratios < 1)),
                "median_rC_over_Rlast": float(np.median(ratios)),
                "min": float(ratios.min()), "max": float(ratios.max()),
            }
            print(f"{mu_name} U={ups_val}: n={len(ratios)} "
                  f"frac_inside={np.mean(ratios < 1):.3f} "
                  f"median rC/Rlast={np.median(ratios):.3f}", flush=True)
    return out


def main():
    t0 = time.time()
    total = build_likelihoods()
    res_a = part_a(total)
    res_a2 = part_a_profile(total)
    res_b = part_b()
    out = {"background": {"h": H_FIT, "omega_m": OM_FIT,
                          "omega_b_h2": OB_H2, "Omega_Lambda": LN2,
                          "K_B": KB, "Q0_Mpc^-1": Q0_MPC},
           "part_a": res_a, "part_a_profile": res_a2, "part_b": res_b,
           "runtime_s": time.time() - t0}
    # strip per-point verbose grid into compact file but keep all rows
    op = HERE / "KQ_AEST_BACKGROUND_FIT.json"
    with open(op, "w") as fh:
        json.dump(out, fh, indent=1, default=float)
    print("wrote", op)


if __name__ == "__main__":
    main()
