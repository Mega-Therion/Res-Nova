#!/usr/bin/env python3
"""RY's Venn intuition, machine check: mu_q(x) = x/(1+x^q)^(1/q) interpolates
the KK-fiber law (q=1) and mu_std (q=2). Gate-1 closed form:
1-mu ~ 1/(q x^q) -> residual ~ x^{1-q}/q (screens iff q>1). Gate-2: SPARC
algebraic chi2 over 175 rotmod via the checkout's sweep machinery."""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sparc_mu_shape_sweep as sw  # noqa
from scipy.interpolate import interp1d

X_MERC = 3.41e8
KILL = 1.0/193.06

def mu_q(x, q):
    x = np.asarray(x, float)
    return x / (1.0 + x**q)**(1.0/q)

def build_inverse_q(q):
    xs = np.logspace(-8, 12, 600000)
    ys = xs * mu_q(xs, q)
    keep = np.diff(np.concatenate(([-1e-300], ys))) > 0
    f = interp1d(np.log10(ys[keep]), xs[keep], kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda y: np.clip(f(np.log10(np.clip(y, 1e-300, None))), 0, np.inf)

data_dir = os.environ["SPARC_DATA_DIR"]
g_obs, g_bar, e_g, ledger, nfiles = sw.load_sparc(data_dir)
print(f"{nfiles} files, {len(g_obs)} points; references: rar=188542, (1,1.75)=188508, x/(1+x)=191898, mu_std=248557\n")

ROWS = []
for q in [1.0, 1.05, 1.1, 1.15, 1.2, 1.25, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 2.0]:
    resid = X_MERC**(1.0 - q) / q if q != 1.0 else 1.0
    g1 = resid < KILL
    chi2 = sw.chi2_model(build_inverse_q(q), g_bar, g_obs, e_g, sw.A0_FROZEN)
    ROWS.append((q, resid, bool(g1), chi2))
    print(f"q={q:4.2f}  resid@merc={resid:.3e}  gate1={'PASS' if g1 else 'FAIL'}  chi2={chi2:.0f}", flush=True)

out = {"generated_utc": __import__("time").strftime("%Y-%m-%dT%H:%M:%SZ", __import__("time").gmtime()),
       "family": "mu_q(x) = x/(1+x^q)^(1/q); q=1 = KK-fiber x/(1+x), q=2 = mu_std",
       "x_merc": X_MERC, "gate1_bound": KILL, "n_files": nfiles, "n_points": len(g_obs),
       "rows": [{"q": q_, "resid_frac_at_x_merc": r_, "gate1_pass": g_,
                 "chi2": c_} for q_, r_, g_, c_ in ROWS],
       "references": {"mu_rar": 188542, "pk_1_1.75": 188508,
                      "x_over_1plusx": 191898, "mu_std": 248557}}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                 "O15_Q_FAMILY.json"), "w"), indent=1)
print("\nwrote O15_Q_FAMILY.json")
