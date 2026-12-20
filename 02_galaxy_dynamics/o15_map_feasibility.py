#!/usr/bin/env python3
"""O15 postulate->interpolation-law map repair, Stage 1: the two-gate feasibility map.

Context (R15/R16, MONOGRAPH_NAMED_OPENS O15): the EFE-inclusive Tier-1 2D QUMOND
refit superseded mu_std; the adopted galaxy interpolation-law slot is VACANT and
O15 is re-scoped to locating the postulate->law break. The corpus contains TWO
historical derivation routes to a galaxy law, each dead at a different end:

  Route A (KK fiber geodesic, flagship May): a^2 - a_b a - a_b a0 = 0
      -> mu = x/(1+x)   (SPARC winner; Cassini-dead 2026-09-12: residual -> a0)
  Route B (rapidity postulate): x = sinh psi -> mu = tanh psi = x/sqrt(1+x^2)
      (Cassini-green; SPARC-dead 2026-12-20)

This instrument maps the feasibility region: which interpolating laws survive
BOTH the solar-system screening gate and the SPARC shape gate.

Gate 1 (Cassini/solar screening): the anomalous residual is da = g(1-mu) =
a0*x*(1-mu(x)). TARGET_D7 SS4.3 calibrates the kill line: a constant residual
= a0 produces a 1.54449 arcsec/cy Mercury perihelion term vs the EPM2011
2-sigma allowance ~0.008 arcsec/cy (factor 193.06). Gate: the residual
fraction x*(1-mu(x)) evaluated at Mercury's acceleration
x_merc = GM_sun/(r_merc^2 a0) must be < 1/193.06, i.e. a residual at most the
allowance. Asymptotic screening exponent is also reported
(delta_a ~ x^e: e<0 screens, e=0 is the killed constant, e>0 diverges).

Gate 2 (SPARC shape): algebraic per-point chi^2 over the 175-rotmod sample at
frozen a0 = 1.1607e-10, Yd=0.5, Yb=0.7 (the shapes-only first pass of
sparc_mu_shape_sweep.py; the QUMOND+nuisance channel is the ruling-grade
recheck on the shortlist, not this map).

Family: dx/dmu = 1/(1-mu^p)^kappa  (contains mu_std at (2, 1.5) and the
(1,1.75) winner; x/(1+x) sits at the (1,2) screening boundary).
Named rivals: mu_std, x/(1+x), mu_exp, mu_tanh, mu_logistic, RAR (implicit
nu(y)=1-exp(-sqrt(y))), and the wrong-coordinate candidates
tanh(arsinh x / k) for k=2,3 (half/third rapidity).
"""
import glob, json, math, os, sys
import numpy as np

A0 = 1.1607e-10
YD, YB = 0.5, 0.7
KPC, KMS = 3.085677581e19, 1e3

GM_SUN = 1.32712440018e20          # m^3 s^-2
R_MERC = 0.387098 * 1.495978707e11  # m
X_MERC = GM_SUN / (R_MERC**2) / A0  # dimensionless acceleration at Mercury
KILL_LINE = 1.0 / 193.0616          # D7 SS4.3: residual=a0 -> factor 193.06 over allowance

# ---------- mu library ----------
def mu_std(x): return x / np.sqrt(1.0 + x**2)
def mu_simple(x): return x / (1.0 + x)
def mu_exp(x): return 1.0 - np.exp(-x)
def mu_tanh(x): return np.tanh(x)
def mu_logistic(x): return 2.0 / (1.0 + np.exp(-2.0 * x)) - 1.0
def mu_half_rap(x): return x / (1.0 + np.sqrt(1.0 + x**2))          # tanh(arsinh x / 2)
def mu_third_rap(x):
    s = np.sinh(np.arcsinh(x) / 3.0); return s / np.sqrt(1.0 + s**2)  # tanh(arsinh x / 3)

NAMED = {"mu_std": mu_std, "x/(1+x) [mu_dual]": mu_simple, "mu_exp": mu_exp,
         "mu_tanh": mu_tanh, "mu_logistic": mu_logistic,
         "half-rapidity": mu_half_rap, "third-rapidity": mu_third_rap}

# ---------- (p,kappa) family: dx/dmu = 1/(1-mu^p)^kappa ----------
def x_of_mu_pk(p, kappa, nmu=400000):
    """Closed-ish ODE via cumulative trapezoid on dense mu grid (endpoint
    singular only for kappa>=1 handled by truncation at 1-1e-10)."""
    from scipy.integrate import solve_ivp
    sol = solve_ivp(lambda m, x: [1.0 / (1.0 - m**p)**kappa], [0.0, 1.0 - 1e-10],
                    [0.0], dense_output=True, rtol=1e-10, atol=1e-14, first_step=1e-6)
    mu = np.concatenate(([1e-15], np.linspace(1e-7, 1.0 - 1e-9, nmu)))
    return mu, sol.sol(mu)[0]

def mu_of_x_pk(p, kappa):
    mu_arr, x_arr = x_of_mu_pk(p, kappa)
    from scipy.interpolate import interp1d
    f = interp1d(np.log10(np.clip(x_arr, 1e-300, None)), mu_arr,
                 kind="linear", fill_value="extrapolate", assume_sorted=True)
    return lambda x: np.clip(f(np.log10(np.clip(x, 1e-300, None))), 0.0, 1.0 - 1e-15)

def tail_exponent_pk(kappa):
    """delta_a ~ x^e asymptotically for the ODE family; e = (kappa-2)/(kappa-1)."""
    return (kappa - 2.0) / (kappa - 1.0)

# ---------- Gate 1 ----------
def residual_fraction(mu_fn, x):
    return float(x * (1.0 - float(mu_fn(x))))

def gate1_named(name, fn):
    xs = np.array([1e3, 1e5, 1e7, X_MERC, 1e9, 1e11])
    fr_vals = [residual_fraction(fn, x) for x in xs]
    fr_merc = residual_fraction(fn, X_MERC)
    e = np.polyfit(np.log10(xs[-2:]), np.log10(np.clip(fr_vals[-2:], 1e-300, None)), 1)[0]
    return {"residual_frac_at_x_merc": fr_merc,
            "bound": KILL_LINE,
            "margin_factor": KILL_LINE / max(fr_merc, 1e-300),
            "asymp_exponent_fit": float(e),
            "pass": fr_merc < KILL_LINE}

def gate1_pk(p, kappa):
    """Closed-form asymptotic residual for dx/dmu=(1-mu^p)^-kappa, kappa>1:
    x ~ p^-kappa (1-mu)^{1-kappa}/(kappa-1)  =>
    1-mu = [p^kappa (kappa-1) x]^{-1/(kappa-1)},
    residual fraction x(1-mu) = [p^kappa(kappa-1)]^{-1/(kappa-1)} x^{(kappa-2)/(kappa-1)}.
    kappa=2 -> constant residual (the 2026-09-12 kill); kappa>2 diverges;
    kappa<=1 -> x(mu->1) finite, mu plateaus below 1 (divergent residual)."""
    if kappa <= 1.0:
        return {"residual_frac_at_x_merc": float("inf"), "bound": KILL_LINE,
                "margin_factor": 0.0, "asymp_exponent": float("inf"),
                "pass": False}
    coef = (p**kappa * (kappa - 1.0)) ** (-1.0 / (kappa - 1.0))
    expn = (kappa - 2.0) / (kappa - 1.0)
    fr = coef * X_MERC**expn if kappa != 2.0 else coef * 1.0
    return {"residual_frac_at_x_merc": fr, "bound": KILL_LINE,
            "margin_factor": KILL_LINE / max(fr, 1e-300),
            "asymp_exponent": expn,
            "pass": fr < KILL_LINE}

# ---------- mu_rar (implicit nu(y) = 1/(1 - exp(-sqrt y))) ----------
def rar_mu_of_x():
    """RAR: g = g_N nu(y), nu(y) = (1 - e^{-sqrt(y)})^{-1}; x = y nu(y),
    mu(x) = y/x = 1/nu(y) evaluated by monotone table inversion."""
    from scipy.interpolate import interp1d
    y = np.logspace(-8, 14, 400000)
    nu = 1.0 / (1.0 - np.exp(-np.sqrt(y)))
    x = y * nu
    mu = 1.0 / nu
    keep = np.diff(np.concatenate(([-1e-300], x))) > 0
    f = interp1d(np.log10(x[keep]), mu[keep], kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda xx: np.clip(f(np.log10(np.clip(xx, 1e-300, None))), 0.0, 1.0 - 1e-15)

# ---------- Gate 2: algebraic SPARC chi^2 ----------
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

def build_inverse(mu_fn=None, pk=None):
    if pk is not None:
        mu_arr, x_arr = x_of_mu_pk(*pk, nmu=40000)
        y_arr = x_arr * mu_arr
    else:
        x_arr = np.concatenate(([1e-9], np.logspace(-6, 8, 200000)))
        y_arr = x_arr * mu_fn(x_arr)
    keep = np.diff(np.concatenate(([-1e-300], y_arr))) > 0
    from scipy.interpolate import interp1d
    f = interp1d(np.log10(y_arr[keep]), np.log10(x_arr[keep]),
                 kind="linear", fill_value="extrapolate", assume_sorted=True)
    return lambda y: 10.0 ** f(np.log10(np.clip(y, 1e-300, None)))

def chi2(x_of_y, g_bar, g_obs, e_g):
    return float(np.sum(((x_of_y(g_bar / A0) * A0 - g_obs) / e_g)**2))

def main():
    data_dir = os.environ.get("SPARC_DATA_DIR", "")
    have_data = bool(data_dir) and os.path.isdir(data_dir)
    out = {"generated_utc": __import__("datetime").datetime.utcnow().isoformat() + "Z",
           "x_merc": X_MERC, "kill_line_residual_frac": KILL_LINE,
           "gate1_named": {}, "gate2_chi2": {}, "pk_map": {}}

    # Gate 1: named laws
    for name, fn in NAMED.items():
        out["gate1_named"][name] = gate1_named(name, fn)
    mu_rar = rar_mu_of_x()
    out["gate1_named"]["mu_rar"] = gate1_named("mu_rar", mu_rar)

    # (p,kappa) map: Gate 1 everywhere; Gate 2 only if data present
    ps = [0.75, 1.0, 1.25, 1.5, 2.0, 2.5]
    kappas = [1.25, 1.5, 1.6, 1.7, 1.75, 1.8, 1.85, 1.9, 1.95, 2.0, 2.25]
    g_obs = g_bar = e_g = None
    if have_data:
        g_obs, g_bar, e_g = load_sparc(data_dir)
        out["n_points"] = int(len(g_obs))
    else:
        print("  (no SPARC_DATA_DIR: Gate 2 skipped)", flush=True)

    for p in ps:
        for kappa in kappas:
            key = f"p{p}_k{kappa}"
            row = {"gate1": gate1_pk(p, kappa)}
            if have_data:
                row["chi2"] = chi2(build_inverse(pk=(p, kappa)), g_bar, g_obs, e_g)
            out["pk_map"][key] = row
            print(f"  {key}: resid@xmerc={row['gate1']['residual_frac_at_x_merc']:.3e}"
                  f" pass={row['gate1']['pass']}"
                  + (f" chi2={row['chi2']:.0f}" if have_data else ""), flush=True)

    if have_data:
        for name, fn in NAMED.items():
            out["gate2_chi2"][name] = chi2(build_inverse(mu_fn=fn), g_bar, g_obs, e_g)
        out["gate2_chi2"]["mu_rar"] = chi2(
            build_inverse(mu_fn=mu_rar), g_bar, g_obs, e_g)

    out["nonclaims"] = ("Algebraic-level map: Gate 2 is the shapes-only chi2 "
                        "(frozen a0, fixed ML, errV-only) — ranking signal, "
                        "not a ruling-grade fit. Gate 1 is the D7 pointwise-"
                        "residual calibration, not a full ephemeris refit.")
    dest = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "O15_MAP_FEASIBILITY.json")
    with open(dest, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", dest)
    return 0

if __name__ == "__main__":
    sys.exit(main())
