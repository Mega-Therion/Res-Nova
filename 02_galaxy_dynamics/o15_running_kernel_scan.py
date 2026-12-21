#!/usr/bin/env python3
"""O15 hunt, stage 2: the running-kernel resolvent scan.

Context (O15_MAP_REPAIR_FEASIBILITY.md + q-family addendum + Chyren cross-check
2026-12-20): the two dead derivation routes are not truncations of an orbit —
they are FULL resolvents of a self-coupling loop u -> E + R(u), but each froze
the return operator to a constant kernel:

  Route A (KK fiber):  Mobius return  R = y*inv   -> x = y(1+1/x) -> mu = x/(1+x)
  Route B (rapidity):  quadrature closure        -> mu = x/sqrt(1+x^2)
  RAR survivor:        affine return R = K*id, K = e^{-sqrt(y)}
                       -> nu(y) = sum_n prod_{j<=n} K = 1/(1-e^{-sqrt(y)})

The hunt spec (Chyren): the successor objects are the RUNNING-kernel resolvents
  nu(y) = sum_{n>=0} prod_{j<=n} K_j(y, depth, env)
  x(y) = y*nu(y),  mu(x) = 1/nu(y)
i.e. general continued fractions (running partial quotients) on the KK side,
and Neumann series with running K_j on the RAR side. The dead laws are the
constant-coefficient points. Falsifier: if a running kernel lands in the
{RAR, (1,1.75)} band -> resolvent reading confirmed; if NO one-loop resolvent
of any kernel fits -> the break is the single-loop topology itself.

Structural theorem used to bound the scan (verified this session):
the deep-MOND pole nu ~ 1/sqrt(y) (BTFR) forces the kernel's depth-RATE to be
constant as y->0. Any rate that runs with depth n changes the pole exponent
y^{-(1+g)/2} (harmonic running K_j=e^{-sqrt(y)+g/j}: Li_{-g}(e^{-sqrt(y)}) ~
G(1+g) (sqrt y)^{-1-g}) or accumulates a n^{1+a} exponent (power running).
=> The running freedom lives in the TRANSITION and high-y (screening) end —
   exactly where the two-gate map has room. Families below are chosen to test
   that freedom, plus one that deliberately breaks the pole as a control.

Families (constant-coefficient point always inside = RAR or KK):
  F1 polylog/harmonic running: K_j = e^{-sqrt(y)+g/j}
     -> nu = Li_{-g}(e^{-sqrt(y)});  g=0 is RAR.  POLE-BREAKING control.
  F2 transient running:  K_j = e^{-sqrt(y)} (1 + c*rho^j), rho<1
     -> nu = sum_n e^{-n sqrt(y)} (-c rho; rho)_n   [q-Pochhammer orbit]
     Pole preserved exactly (running factor -> finite const as y->0).
  F3 running-quotient CF (KK side): partial quotients b_j = y(1+d*rho^j)
     -> x = b0 + b0/(b1 + b1/(b2 + ...));  d=0 is the KK root x/(1+x).
  F4 two-loop mixture (multi-loop topology probe):
     nu = w/(1-e^{-sqrt(y)}) + (1-w)/(1-e^{-b sqrt(y)}).
     Pole preserved with shifted coefficient [w + (1-w)/b].

Gates identical to o15_map_feasibility.py (frozen a0, D7-calibrated Gate-1).
"""
import glob, json, math, os, sys
import numpy as np

A0 = 1.1607e-10
YD, YB = 0.5, 0.7
KPC, KMS = 3.085677581e19, 1e3
GM_SUN = 1.32712440018e20
R_MERC = 0.387098 * 1.495978707e11
X_MERC = GM_SUN / (R_MERC**2) / A0
KILL_LINE = 1.0 / 193.0616

YG = np.logspace(-8, 14, 60000)          # shared y grid
SQY = np.sqrt(YG)

# ---------- running-kernel nu(y) evaluators ----------
def nu_rar(y):
    return 1.0 / (1.0 - np.exp(-np.sqrt(y)))

def nu_polylog(y, gamma):
    """sum_{n>=1} e^{-n sqrt(y)} n^gamma  (= Li_{-gamma}(e^{-sqrt(y)}))."""
    s = np.sqrt(y)
    out = np.zeros_like(y)
    hi = s > 0.02
    # direct series where convergent is fast; asymptotic Gamma(1+g) s^{-(1+g)} else
    if np.any(hi):
        sh = s[hi]; acc = np.zeros_like(sh)
        n = 1
        while True:
            t = np.exp(-n * sh) * n**gamma
            acc += t
            if t.max() < 1e-13 * max(acc.max(), 1e-300) or n > 200000:
                break
            n += 1
        out[hi] = acc
    if np.any(~hi):
        sl = s[~hi]
        out[~hi] = math.gamma(1.0 + gamma) * sl ** (-(1.0 + gamma))
    return 1.0 + out  # n=0 term = 1

def nu_transient(y, c, rho, nmax=600):
    """K_j = e^{-sqrt(y)} (1 + c rho^j):  nu = sum_n e^{-n s} prod_{j<=n}(1+c rho^j).

    Exact split: with P_n = prod_{j<=n}(1+c rho^j) -> P_inf (converges within
    ~60 factors since rho<1),
      nu = sum_{n<=nmax} e^{-ns} (P_n - P_inf)  +  P_inf/(1-e^{-s}).
    The first sum is bounded at every s; the second is the closed-form orbit
    tail, so the y->0 pole coefficient is exactly P_inf.
    """
    s = np.sqrt(y)
    # P_inf and the partial products P_n, n=1..nmax
    j = np.arange(1, nmax + 1)
    p_cum = np.cumprod(1.0 + c * rho**j)
    P_inf = float(p_cum[-1] * (1.0 + c * rho**(nmax + 1)) *
                  (1.0 + c * rho**(nmax + 2)))  # extrapolate tail factors ~1
    corr = (1.0 - P_inf) + (np.exp(-np.outer(j, s)) * (p_cum - P_inf)[:, None]).sum(axis=0)
    return corr + P_inf / (1.0 - np.exp(-s))

def cf_running_mu(y, delta, rho, nq=200):
    """x = CF with quotients b_j = y(1+delta rho^j), j=0..nq; mu = y/x."""
    b = y[:, None] * (1.0 + delta * rho**np.arange(nq + 1)[None, :])
    # backward recurrence from the tail
    f = b[:, -1].copy()
    for j in range(nq - 1, -1, -1):
        f = b[:, j] + b[:, j] / np.where(np.abs(f) < 1e-300, 1e-300, f)
    x = f
    return np.clip(y / np.clip(x, 1e-300, None), 0.0, 1.0 - 1e-15)

def nu_twoloop(y, w, beta):
    e1 = np.exp(-np.sqrt(y)); e2 = np.exp(-beta * np.sqrt(y))
    return w / (1.0 - e1) + (1.0 - w) / (1.0 - e2)

# ---------- mu(x) construction (same pattern as rar_mu_of_x) ----------
def mu_from_nu(nu_arr):
    from scipy.interpolate import interp1d
    x = YG * nu_arr
    mu = 1.0 / nu_arr
    keep = np.diff(np.concatenate(([-1e-300], x))) > 0
    f = interp1d(np.log10(x[keep]), mu[keep], kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda xx: np.clip(f(np.log10(np.clip(xx, 1e-300, None))), 0.0, 1.0 - 1e-15)

def mu_from_cf(delta, rho):
    from scipy.interpolate import interp1d
    mu_tab = cf_running_mu(YG, delta, rho)
    x = YG / np.clip(mu_tab, 1e-15, None)   # x = y/mu
    keep = np.diff(np.concatenate(([-1e-300], x))) > 0
    f = interp1d(np.log10(x[keep]), mu_tab[keep], kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda xx: np.clip(f(np.log10(np.clip(xx, 1e-300, None))), 0.0, 1.0 - 1e-15)

# ---------- gates (verbatim definitions from o15_map_feasibility) ----------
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
    from scipy.interpolate import interp1d
    f = interp1d(np.log10(y_arr[keep]), np.log10(x_arr[keep]),
                 kind="linear", fill_value="extrapolate", assume_sorted=True)
    return lambda y: 10.0 ** f(np.log10(np.clip(y, 1e-300, None)))

def chi2(x_of_y, g_bar, g_obs, e_g):
    return float(np.sum(((x_of_y(g_bar / A0) * A0 - g_obs) / e_g)**2))

def pole_coeff(nu_arr):
    """nu*sqrt(y) as y->0 = 1 preserves BTFR prefactor; !=1 shifts a0-eff."""
    return float((nu_arr * SQY)[0])

def run_member(name, mu_fn, nu_arr, g_bar, g_obs, e_g, mu_fn_rn=None):
    row = {"gate1": gate1(mu_fn),
           "chi2": chi2(build_inverse(mu_fn), g_bar, g_obs, e_g),
           "pole_coeff": pole_coeff(nu_arr) if nu_arr is not None else None}
    # Renormalized chi2: divide nu by its y->0 pole coefficient. The pole is
    # exactly an a0-rescaling (x ~ pole*sqrt(y) <-> a0_eff = a0/pole^2), so this
    # isolates the SHAPE the running kernel adds vs a constant-kernel member
    # evaluated at its own best a0.
    if mu_fn_rn is not None and row["pole_coeff"] not in (None, 0.0):
        row["chi2_renorm"] = chi2(build_inverse(mu_fn_rn), g_bar, g_obs, e_g)
    print(f"  {name:38s} chi2={row['chi2']:>10.0f}"
          + (f"  renorm={row['chi2_renorm']:>10.0f}" if "chi2_renorm" in row else " " * 17)
          + f"  g1={'PASS' if row['gate1']['pass'] else 'fail':4s}"
          + f" margin={row['gate1']['margin_factor']:9.3g}  "
          + f"pole={row['pole_coeff']}", flush=True)
    return row

def main():
    data_dir = os.environ.get("SPARC_DATA_DIR", "")
    if not (data_dir and os.path.isdir(data_dir)):
        print("SPARC_DATA_DIR required", flush=True); return 2
    g_obs, g_bar, e_g = load_sparc(data_dir)
    out = {"generated_utc": __import__("datetime").datetime.utcnow().isoformat() + "Z",
           "x_merc": X_MERC, "kill_line": KILL_LINE, "n_points": int(len(g_obs)),
           "families": {}}

    # --- controls ---
    out["families"]["control_rar"] = run_member(
        "control: mu_rar (const kernel)", mu_from_nu(nu_rar(YG)), nu_rar(YG), g_bar, g_obs, e_g)

    # --- F1: polylog / harmonic running (pole-EXPONENT shifts; renorm n/a) ---
    f1 = {}
    for gm in [-0.5, -0.25, -0.15, -0.1, -0.05, 0.1, 0.25, 0.5, 1.0]:
        nu = nu_polylog(YG, gm)
        f1[f"gamma_{gm}"] = run_member(f"F1 polylog g={gm}", mu_from_nu(nu), nu,
                                      g_bar, g_obs, e_g)
    out["families"]["F1_polylog_harmonic"] = f1

    # --- F2: transient running (q-Pochhammer orbit; pole-exponent preserved,
    #         pole COEFFICIENT rescaled by the infinite product -> renorm) ---
    f2 = {}
    for rho in [0.5, 0.333, 0.67]:
        for c in [-0.9, -0.5, -0.25, 0.25, 0.5, 0.9]:
            nu = nu_transient(YG, c, rho)
            pc = pole_coeff(nu)
            f2[f"c{c}_rho{rho}"] = run_member(
                f"F2 c={c} rho={rho}", mu_from_nu(nu), nu, g_bar, g_obs, e_g,
                mu_fn_rn=mu_from_nu(nu / max(pc, 1e-300)))
    out["families"]["F2_transient_qpochhammer"] = f2

    # --- F3: running-quotient continued fraction (KK side) ---
    f3 = {}
    for rho in [0.5, 0.333, 0.67]:
        for d in [-0.9, -0.5, -0.25, 0.25, 0.5, 0.9]:
            f3[f"d{d}_rho{rho}"] = run_member(
                f"F3 CF d={d} rho={rho}", mu_from_cf(d, rho), None, g_bar, g_obs, e_g)
    out["families"]["F3_running_cf"] = f3

    # --- F4: two-loop mixture (topology probe; pole coeff -> renorm) ---
    f4 = {}
    for beta in [0.5, 2.0, 3.0]:
        for w in [0.1, 0.25, 0.5, 0.75, 0.9]:
            nu = nu_twoloop(YG, w, beta)
            pc = pole_coeff(nu)
            f4[f"w{w}_b{beta}"] = run_member(
                f"F4 w={w} beta={beta}", mu_from_nu(nu), nu, g_bar, g_obs, e_g,
                mu_fn_rn=mu_from_nu(nu / max(pc, 1e-300)))
    out["families"]["F4_two_loop_mixture"] = f4

    out["nonclaims"] = ("Algebraic-level scan, same frozen-a0 errV-only chi2 as "
                        "the merged map — a falsifier for the running-kernel "
                        "resolvent hypothesis, not a ruling-grade fit.")
    dest = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "O15_RUNNING_KERNEL.json")
    with open(dest, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", dest)
    return 0

if __name__ == "__main__":
    sys.exit(main())
