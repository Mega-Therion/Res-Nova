#!/usr/bin/env python3
"""O15 stage-3: capacity-relaxation kernel scan (mechanism-derived, not a family).

Advanced-Modus dialectic output: the KK route's frozen assumption is Eq. 18 of
the ars_magna technical note — fiber capacity sigma^2 = (c^4/a0^2)(a_tot/a_bary)
responds INSTANTANEOUSLY. Hypothesis M1: substrate capacity relaxes over
return-orders, so the n-th return stroke sees fraction (1 - e^{-lambda n}) of
equilibrium capacity. The resolvent kernel becomes depth-running:

    K_j(y) = e^{-sqrt(y)} * (1 - e^{-lambda j})
    nu_lambda(y) = sum_{n>=0} e^{-n sqrt(y)} prod_{j<=n}(1 - e^{-lambda j})
              = sum_n e^{-ns} (e^{-lambda}; e^{-lambda})_n      [q-Pochhammer]

lambda -> infinity = instantaneous capacity = RAR (control inside).
Pole coefficient P_inf = (e^{-lambda}; e^{-lambda})_inf rescales a0_eff.

Same gates as o15_map_feasibility / o15_running_kernel_scan.
"""
import glob, json, math, os, sys
import numpy as np
from scipy.interpolate import interp1d

A0 = 1.1607e-10
YD, YB = 0.5, 0.7
KPC, KMS = 3.085677581e19, 1e3
GM_SUN = 1.32712440018e20
R_MERC = 0.387098 * 1.495978707e11
X_MERC = GM_SUN / (R_MERC**2) / A0
KILL_LINE = 1.0 / 193.0616
YG = np.logspace(-8, 14, 60000)


def nu_relax(y, lam, nmax=700):
    s = np.sqrt(np.asarray(y, dtype=float))
    j = np.arange(1, nmax + 1)
    p_cum = np.cumprod(1.0 - np.exp(-lam * j))
    P_inf = float(p_cum[-1])
    corr = (1.0 - P_inf) + (np.exp(-np.outer(j, s))
                            * (p_cum - P_inf)[:, None]).sum(axis=0)
    return corr + P_inf / (1.0 - np.exp(-s))


def nu_rar(y):
    return 1.0 / (1.0 - np.exp(-np.sqrt(y)))


def mu_from_nu(nu_arr):
    x = YG * nu_arr
    mu = 1.0 / nu_arr
    keep = np.diff(np.concatenate(([-1e-300], x))) > 0
    f = interp1d(np.log10(x[keep]), mu[keep], kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda xx: np.clip(f(np.log10(np.clip(xx, 1e-300, None))), 0.0, 1.0 - 1e-15)


def gate1(mu_fn):
    xs = np.array([1e3, 1e5, 1e7, X_MERC, 1e9, 1e11])
    fr = np.array([float(x * (1.0 - float(mu_fn(x)))) for x in xs])
    fr_merc = float(X_MERC * (1.0 - float(mu_fn(X_MERC))))
    e = np.polyfit(np.log10(xs[-2:]), np.log10(np.clip(fr[-2:], 1e-300, None)), 1)[0]
    return {"residual_frac_at_x_merc": fr_merc, "bound": KILL_LINE,
            "margin_factor": KILL_LINE / max(fr_merc, 1e-300),
            "asymp_exponent_fit": float(e), "pass": fr_merc < KILL_LINE}


def load_sparc(data_dir):
    g_obs_all, g_bar_all, e_all = [], [], []
    for fp in sorted(glob.glob(os.path.join(data_dir, "*_rotmod.dat"))):
        rows = []
        for ln in open(fp):
            if ln.startswith("#") or not ln.strip():
                continue
            p = ln.split()
            if len(p) >= 7:
                try: rows.append(tuple(map(float, p[:7])))
                except ValueError: pass
        if len(rows) < 5:
            continue
        arr = np.array(rows)
        R, V, eV, Vg, Vd, Vb = arr.T[:6]
        go = (V * KMS)**2 / (R * KPC)
        eg = 2.0 * V * KMS * eV * KMS / (R * KPC)
        gb = (np.abs(Vg) * Vg + YD * np.abs(Vd) * Vd + YB * np.abs(Vb) * Vb) * KMS**2 / (R * KPC)
        m = (gb > 0) & (go > 0) & (eg > 0)
        g_obs_all.append(go[m]); g_bar_all.append(gb[m]); e_all.append(eg[m])
    return np.concatenate(g_obs_all), np.concatenate(g_bar_all), np.concatenate(e_all)


def build_inverse(mu_fn):
    x_arr = np.concatenate(([1e-9], np.logspace(-6, 8, 200000)))
    y_arr = x_arr * mu_fn(x_arr)
    keep = np.diff(np.concatenate(([-1e-300], y_arr))) > 0
    f = interp1d(np.log10(y_arr[keep]), np.log10(x_arr[keep]),
                 kind="linear", fill_value="extrapolate", assume_sorted=True)
    return lambda y: 10.0 ** f(np.log10(np.clip(y, 1e-300, None)))


def chi2(x_of_y, g_bar, g_obs, e_g):
    return float(np.sum(((x_of_y(g_bar / A0) * A0 - g_obs) / e_g)**2))


def pole_coeff(nu_arr):
    return float((nu_arr * np.sqrt(YG))[0])


def main():
    data_dir = os.environ.get("SPARC_DATA_DIR", "")
    if not (data_dir and os.path.isdir(data_dir)):
        print("SPARC_DATA_DIR required"); return 2
    g_obs, g_bar, e_g = load_sparc(data_dir)
    out = {"generated_utc": __import__("datetime").datetime.utcnow().isoformat() + "Z",
           "members": {}}
    nu_c = nu_rar(YG)
    mu_c = mu_from_nu(nu_c)
    out["members"]["control_rar"] = {"chi2": chi2(build_inverse(mu_c), g_bar, g_obs, e_g),
                                     "gate1": gate1(mu_c), "pole": pole_coeff(nu_c)}
    print(f"  control RAR: chi2={out['members']['control_rar']['chi2']:.0f}", flush=True)
    for lam in [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 4.0, 6.0, 10.0]:
        nu = nu_relax(YG, lam)
        mu = mu_from_nu(nu)
        pc = pole_coeff(nu)
        row = {"chi2": chi2(build_inverse(mu), g_bar, g_obs, e_g),
               "gate1": gate1(mu), "pole": pc,
               "chi2_renorm": chi2(build_inverse(mu_from_nu(nu / pc)), g_bar, g_obs, e_g)}
        out["members"][f"lambda_{lam}"] = row
        print(f"  lam={lam:4.1f}: chi2={row['chi2']:>9.0f} renorm={row['chi2_renorm']:>9.0f}"
              f" pole={pc:.4f} g1={'PASS' if row['gate1']['pass'] else 'fail'}", flush=True)
    dest = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "O15_CAPACITY_RELAXATION.json")
    with open(dest, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", dest)


if __name__ == "__main__":
    sys.exit(main())
