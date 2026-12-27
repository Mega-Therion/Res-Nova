"""segmented cubic-FY boundary classifier: does k saturate or run away?
integrates in ln-a segments, inspecting between them — terminates as soon as
the runaway (|gamZ0| >= 9) or saturation-reversal (sign flip after peak >= 1.5)
signature appears. avoids the stiff ringdown integration entirely."""
import json, math, sys
sys.path.insert(0, '.')
import numpy as np
from scipy.integrate import solve_ivp
from multiprocessing import Pool
import kq_flrw_nonlinear as nl

Z0 = nl.Z0
SEG = 0.6          # ln-a segment length
A_STOP = 8e-2      # hard stop


def classify(k, a_i=3e-4, a_stop=A_STOP, rtol=1e-7):
    y0, _ = nl.ics_field(a_i, k)
    fun = lambda l, y: nl.rhs_nl(l, y, k, True, "cubic")
    l0 = math.log(a_i)
    l_stop = math.log(a_stop)
    y = y0.copy()
    l = l0
    maxabs = 0.0
    peak_sign = 0
    nfev_tot = 0
    traj = []
    outcome = "undetermined"
    while l < l_stop:
        l1 = min(l + SEG, l_stop)
        sol = solve_ivp(fun, [l, l1], y, method="Radau", rtol=rtol, atol=1e-30,
                        dense_output=True)
        nfev_tot += sol.nfev
        if not sol.success:
            # stiff death mid-segment: examine where it died
            a_die = math.exp(sol.t[-1])
            gz = sol.y[1, -1] / Z0
            traj.append((a_die, gz))
            if abs(gz) > 3:
                outcome = f"runaway (stiff death at a={a_die:.3e}, gamZ0={gz:+.1f})"
            else:
                outcome = f"integration-failed a={a_die:.3e} gamZ0={gz:+.2f}"
            break
        # sample the segment for max tracking
        ts = np.linspace(sol.t[0], sol.t[-1], 25)
        ys = sol.sol(ts)
        gz_series = ys[1] / Z0
        for a_s, gz in zip(np.exp(ts), gz_series):
            traj.append((float(a_s), float(gz)))
        maxabs = max(maxabs, float(np.abs(gz_series).max()))
        gz_end = float(gz_series[-1])
        # runaway test
        if abs(gz_end) >= 9.0 or maxabs >= 9.0 and abs(gz_end) > 5:
            outcome = f"runaway (gamZ0 {gz_end:+.1f} at a={math.exp(sol.t[-1]):.3e})"
            l = sol.t[-1]
            y = sol.y[:, -1]
            break
        # reversal test: sign flip relative to the sign at which peak occurred
        if maxabs >= 1.5:
            # determine peak sign retrospectively
            arr = np.array([t[1] for t in traj])
            pk = arr[np.argmax(np.abs(arr))]
            if gz_end != 0 and np.sign(gz_end) != np.sign(pk):
                outcome = (f"saturates (reversal: peak {pk:+.1f} -> end {gz_end:+.2f}, "
                           f"a={math.exp(sol.t[-1]):.3e})")
                l = sol.t[-1]
                y = sol.y[:, -1]
                break
        l = sol.t[-1]
        y = sol.y[:, -1]
    else:
        outcome = f"completed-a-stop (no runaway/reversal by a={a_stop}; maxabs gamZ0={maxabs:.2f})"
    return {
        "k": k, "classification": outcome, "a_end": math.exp(l),
        "gam_over_Z0_end": float(y[1] / Z0), "gam_over_Z0_maxabs": maxabs,
        "nfev": nfev_tot, "traj_tail": traj[-12:],
    }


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
