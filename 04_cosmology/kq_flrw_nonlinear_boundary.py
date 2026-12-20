"""boundary refinement: cubic FY saturation edge between k=0.3 and k=1."""
import json, math, sys
sys.path.insert(0, '.')
from multiprocessing import Pool
import kq_flrw_nonlinear as nl

def work(k):
    try:
        r = nl.run_one(k, True, "cubic")
    except Exception as e:
        r = {"k": k, "endpoint": "exception", "message": repr(e)}
    return k, r

if __name__ == "__main__":
    out = {}
    with Pool(3) as p:
        for k, r in p.imap_unordered(work, [0.5, 0.7, 0.4]):
            out[f"k{k}"] = r
            print(f"k{k}: {r.get('endpoint')} gamZ0max={r.get('gam_over_Z0_max', float('nan')):.3e} "
                  f"a_end={r.get('a_end', float('nan')):.3e} dmax={r.get('delta_max_abs', float('nan')):.2e}",
                  flush=True)
            json.dump(out, open("KQ_FLRW_NONLINEAR_BOUNDARY.json", "w"), indent=1, default=float)
    print("done")
