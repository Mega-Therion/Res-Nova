#!/usr/bin/env python3
"""SPARC (p,kappa) shape sweep: mu_std vs O1 counterexample rivals. 2026-12-19.

Tests whether SPARC rotation curves prefer mu_std (p=2, kappa=3/2) over the
O1 non-identifiability counterexample family mu' = (1-mu^p)^kappa and named
closed-form rivals. Method: algebraic AQUAL/RAR inversion per point —
y = x mu(x) inverted numerically; g_pred = x(y) a0 with y = g_bar/a0.

PRIMARY: a0 FROZEN at the distance-corrected 1.1607e-10 m/s^2.
SENSITIVITY: a0 floated per model (reported separately, not the primary table).

Data: SPARC_DATA_DIR env pointing at *_rotmod.dat files (never vendored).
ML fixed at corpus convention Y_disk=0.5, Y_bulge=0.7 (3.6um).
--self-test verifies analytic ODE derivatives and synthetic recovery.
"""
import json, os, sys, glob
import numpy as np

A0_FROZEN = 1.1607e-10
YD, YB = 0.5, 0.7
KPC = 3.085677581e19  # m
KMS = 1e3             # m/s per km/s

# ---------- interpolation-function library ----------
def mu_std(x): return x / np.sqrt(1.0 + x**2)
def mu_simple(x): return x / (1.0 + x)
def mu_tanh(x): return np.tanh(x)
def mu_exp(x): return 1.0 - np.exp(-x)
def mu_logistic(x): return 2.0 / (1.0 + np.exp(-2.0 * x)) - 1.0

RIVALS = {"mu_std": mu_std, "mu_simple": mu_simple, "mu_tanh": mu_tanh,
          "mu_exp": mu_exp, "mu_logistic": mu_logistic}

def x_of_mu_ode(p, kappa, nmu=4000):
    """solve dx/dmu = 1/(1-mu^p)^kappa as an IVP (endpoint singularity at mu->1
    defeats fixed trapezoid quadrature); returns (mu, x) arrays."""
    from scipy.integrate import solve_ivp
    mu_end = 1.0 - 1e-9
    sol = solve_ivp(lambda m, x: [1.0 / (1.0 - m**p)**kappa], [0.0, mu_end], [0.0],
                    dense_output=True, rtol=1e-10, atol=1e-12, first_step=1e-6)
    mu = np.concatenate(([1e-12], np.linspace(1e-6, 1.0 - 1e-7, nmu)))
    x = sol.sol(mu)[0]
    return mu, x

def build_inverse(mu_fn=None, pk=None, xgrid=None):
    """returns callable x_of_y(y) via monotone table inversion of y = x mu(x)."""
    if xgrid is None:
        xgrid = np.concatenate(([1e-9], np.logspace(-6, 6, 200000)))
    if pk is not None:
        mu_arr, x_arr = x_of_mu_ode(*pk)
        y_arr = x_arr * mu_arr
    else:
        x_arr = xgrid
        y_arr = xgrid * mu_fn(xgrid)
    keep = np.diff(np.concatenate(([-1e-300], y_arr))) > 0  # strict monotone
    ly = np.log10(y_arr[keep])
    lx = np.log10(x_arr[keep])
    from scipy.interpolate import interp1d
    f = interp1d(ly, lx, kind="linear", fill_value="extrapolate", assume_sorted=True)
    def x_of_y(y):
        y = np.clip(y, 1e-300, None)
        return 10.0 ** f(np.log10(y))
    return x_of_y

# ---------- data ----------
def load_sparc(data_dir):
    """returns concatenated arrays and per-galaxy count ledger."""
    g_obs_all, g_bar_all, e_all, ledger = [], [], [], {}
    files = sorted(glob.glob(os.path.join(data_dir, "*_rotmod.dat")))
    for fp in files:
        name = os.path.basename(fp).replace("_rotmod.dat", "")
        rows = []
        for ln in open(fp):
            if ln.startswith("#") or not ln.strip():
                continue
            p = ln.split()
            if len(p) >= 7:
                try:
                    rows.append(tuple(map(float, p[:7])))
                except ValueError:
                    pass
        if len(rows) < 5:
            ledger[name] = {"points": len(rows), "used": 0, "drop": "<5 rows"}
            continue
        arr = np.array(rows)
        R, V, eV, Vg, Vd, Vb = arr.T[:6]
        go = (V * KMS)**2 / (R * KPC)
        eg = 2.0 * V * KMS * eV * KMS / (R * KPC)
        gb = (np.abs(Vg) * Vg + YD * np.abs(Vd) * Vd + YB * np.abs(Vb) * Vb) * (KMS**2) / (R * KPC)
        m = (gb > 0) & (go > 0) & (eg > 0)
        g_obs_all.append(go[m]); g_bar_all.append(gb[m]); e_all.append(eg[m])
        ledger[name] = {"points": int(len(rows)), "used": int(m.sum())}
    return (np.concatenate(g_obs_all), np.concatenate(g_bar_all),
            np.concatenate(e_all), ledger, len(files))

# ---------- fit ----------
def chi2_model(x_of_y, g_bar, g_obs, e_g, a0):
    y = g_bar / a0
    x = x_of_y(y)
    g_pred = x * a0
    return float(np.sum(((g_pred - g_obs) / e_g)**2))

def fit_all(g_bar, g_obs, e_g, a0):
    out = {}
    for name, fn in RIVALS.items():
        out[name] = chi2_model(build_inverse(mu_fn=fn), g_bar, g_obs, e_g, a0)
    grid = {}
    for p in (1.0, 1.5, 2.0, 2.5, 3.0):
        for kappa in (1.0, 1.25, 1.5, 1.75, 2.0):
            grid[(p, kappa)] = chi2_model(build_inverse(pk=(p, kappa)), g_bar, g_obs, e_g, a0)
    return out, grid

def npts_dof(chi2, npts, npar):
    dof = max(npts - npar, 1)
    return chi2 / dof

# ---------- self test ----------
def self_test():
    ok = True
    # 1. mu_std must satisfy its ODE-family identity: x_of_mu_ode(2, 1.5) == mu/sqrt(1-mu^2)
    mu_arr, x_arr = x_of_mu_ode(2.0, 1.5)
    exact = mu_arr / np.sqrt(1.0 - mu_arr**2)
    rel = np.abs(x_arr[100:] - exact[100:]) / exact[100:]
    if rel.max() > 1e-3:
        print("SELF-TEST FAIL: ode integration vs exact mu_std inversion, rel max", rel.max()); ok = False
    # 2. closed-form inverse recovers mu_std synthetic data
    xof = build_inverse(mu_fn=mu_std)
    xs = np.logspace(-2, 2, 50)
    ys = xs * mu_std(xs)
    rec = xof(ys) / xs
    if np.abs(rec - 1).max() > 1e-3:
        print("SELF-TEST FAIL: inverse roundtrip max rel err", np.abs(rec-1).max()); ok = False
    # 3. synthetic chi2: data generated with mu_std must prefer mu_std over rivals
    rng = np.random.default_rng(0)
    yb = np.logspace(-1.5, 1.5, 200)
    xs2 = xof(yb)
    gbar = yb * A0_FROZEN
    gobs = xs2 * A0_FROZEN * (1 + 0.03 * rng.standard_normal(len(yb)))
    eg = 0.03 * xs2 * A0_FROZEN
    c_std = chi2_model(xof, gbar, gobs, eg, A0_FROZEN)
    c_tanh = chi2_model(build_inverse(mu_fn=mu_tanh), gbar, gobs, eg, A0_FROZEN)
    if not c_std < c_tanh:
        print("SELF-TEST FAIL: synthetic mu_std data not preferred", c_std, c_tanh); ok = False
    print("SELF-TEST", "PASS" if ok else "FAIL")
    return ok

def main():
    if "--self-test" in sys.argv:
        sys.exit(0 if self_test() else 1)
    data_dir = os.environ.get("SPARC_DATA_DIR", "")
    if not data_dir or not os.path.isdir(data_dir):
        print("SPARC_DATA_DIR not set or missing — see 02_galaxy_dynamics/fetch_sparc.sh")
        sys.exit(2)
    g_obs, g_bar, e_g, ledger, nfiles = load_sparc(data_dir)
    print(f"galaxies with files: {nfiles}; total points used: {len(g_obs)}")
    npar = 1  # ML fixed; single universal shape per model — no per-model fitted params in primary
    chi2_rivals, chi2_grid = fit_all(g_bar, g_obs, e_g, A0_FROZEN)
    npts = len(g_obs)
    def metrics(c2, extra_par=0):
        k = npar + extra_par
        aic = c2 + 2 * k
        bic = c2 + k * np.log(npts)
        return {"chi2": c2, "chi2_red": npts_dof(c2, npts, k), "AIC": aic, "BIC": bic}
    table = {name: metrics(c2) for name, c2 in chi2_rivals.items()}
    bic0 = table["mu_std"]["BIC"]
    for name in table:
        table[name]["dBIC_vs_mu_std"] = table[name]["BIC"] - bic0
    best_pk = min(chi2_grid, key=chi2_grid.get)
    grid_out = {f"p{p}_k{k}": chi2_grid[(p, k)] for (p, k) in sorted(chi2_grid)}
    out = {
        "generated_utc": __import__("time").strftime("%Y-%m-%dT%H:%M:%SZ", __import__("time").gmtime()),
        "method": "algebraic AQUAL inversion per point; a0 frozen at distance-corrected 1.1607e-10; ML fixed Yd=0.5 Yb=0.7",
        "a0_frozen": A0_FROZEN, "n_points": int(npts), "n_galaxy_files": nfiles,
        "primary_table": table,
        "ode_grid": {"best": {"p": best_pk[0], "kappa": best_pk[1], "chi2": chi2_grid[best_pk],
                               "dchi2_vs_mu_std_point": chi2_grid[best_pk] - chi2_grid.get((2.0, 1.5), float("nan"))},
                      "chi2_by_pk": grid_out,
                      "chi2_at_mu_std_point_p2_k1.5": chi2_grid.get((2.0, 1.5))},
        "per_galaxy_ledger": ledger,
        "sensitivity_float_a0": "PENDING — separate run",
        "nonclaims": ["algebraic RAR inversion, not a full QUMOND PDE solve",
                       "ML fixed; no per-galaxy distance/inclination nuisance refit",
                       "rotation-curve shape information only — no lensing, no clusters"],
    }
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "SPARC_MU_SHAPE_SWEEP.json"), "w"), indent=1)
    print("PRIMARY TABLE (a0 frozen):")
    for name, m in sorted(table.items(), key=lambda kv: kv[1]["chi2"]):
        print(f"  {name}: chi2={m['chi2']:.0f} red={m['chi2_red']:.2f} dBIC={m['dBIC_vs_mu_std']:+.1f}")
    print(f"ODE grid best: p={best_pk[0]} kappa={best_pk[1]} chi2={chi2_grid[best_pk]:.0f} "
          f"(mu_std point p=2,k=1.5: {chi2_grid.get((2.0,1.5), float('nan')):.0f})")
    print("written SPARC_MU_SHAPE_SWEEP.json")

if __name__ == "__main__":
    main()
