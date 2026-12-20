"""envelope-based boundary classifier: integrate cubic-FY runs to hard stop a=0.08,
extract swing-peak envelope of gamZ0 in ln-a bins, classify by envelope trend.
saturation = decisive envelope decay; runaway = stiff death or growing envelope."""
import json, math, sys
sys.path.insert(0, '.')
import numpy as np
from scipy.integrate import solve_ivp
from multiprocessing import Pool
import kq_flrw_nonlinear as nl

Z0 = nl.Z0

def classify(k, a_i=3e-4, a_stop=8e-2, rtol=1e-7, nbins=6):
    y0, _ = nl.ics_field(a_i, k)
    fun = lambda l, y: nl.rhs_nl(l, y, k, True, "cubic")
    sol = solve_ivp(fun, [math.log(a_i), math.log(a_stop)], y0, method="Radau",
                    rtol=rtol, atol=1e-30, dense_output=True)
    a_end = math.exp(sol.t[-1])
    completed = sol.success and a_end > 0.98 * a_stop
    ts = np.linspace(sol.t[0], sol.t[-1], 3000)
    ys = sol.sol(ts)
    gz = ys[1] / Z0
    la = ts
    edges = np.linspace(la[0], la[-1], nbins + 1)
    env = []
    for j in range(nbins):
        m = (la >= edges[j]) & (la < edges[j+1])
        if m.sum() == 0:
            continue
        env.append({"a_mid": float(math.exp((edges[j]+edges[j+1])/2)),
                    "maxabs_gamZ0": float(np.abs(gz[m]).max())})
    vals = [e["maxabs_gamZ0"] for e in env]
    if len(vals) >= 3:
        peak = max(vals)
        classification = ("saturates" if vals[-1] < 0.5 * peak and vals[-1] < 2.0
                          else "oscillation-not-decaying")
    else:
        classification = "undetermined"
    if not completed:
        classification = f"runaway/stiff-death at a={a_end:.3e} (gamZ0={float(ys[1,-1]/Z0):+.1f})"
    return {"k": k, "classification": classification, "a_end": a_end,
            "completed": completed, "envelope": env, "nfev": sol.nfev,
            "gam_over_Z0_end": float(ys[1, -1] / Z0)}

def work(k):
    try:
        return k, classify(k)
    except Exception as e:
        return k, {"k": k, "classification": "exception", "message": repr(e)}

if __name__ == "__main__":
    out = {}
    with Pool(3) as p:
        for k, r in p.imap_unordered(work, [0.35, 0.4, 0.45]):
            out[f"k{k}"] = r
            print(f"k{k}: {r.get('classification')} nfev={r.get('nfev')}", flush=True)
            json.dump(out, open("KQ_FLRW_NONLINEAR_BOUNDARY2.json", "w"), indent=1, default=float)
    print("done")
