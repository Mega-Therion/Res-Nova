"""Paired galaxy contrasts, same Tier-1 fitter as O15, external field off."""
import json
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np
import sparc_tier1_qumond_2d as q
from o15_capacity_relaxation_scan import nu_relax
from o15_relaxation_qumond import MODELS, YG, x_of_y_from_nu


def models():
    result = {"rar": q.mu_rar_x_of_y}
    for rate in (2.5, 3.0):
        pole = np.prod(1 - np.exp(-rate * np.arange(1, 50)))
        result[f"fixed_{rate}"] = MODELS[f"relax_lam{rate}"][1]
        result[f"matched_{rate}"] = x_of_y_from_nu(nu_relax(YG * pole**2, rate, 49))
    return result


def install_grid():
    grid = models()
    q.build_models = lambda: grid


def main(root):
    out = {"manifest": q.d9.verify_data_manifest(root, Path(__file__).resolve().parents[1])}
    manifest = out["manifest"]
    if any(manifest[k] for k in ("missing_files", "extra_files", "sha256_mismatches")):
        raise ValueError("SPARC files differ from the pinned manifest")
    meta = q.parse_sparc_mrt(root / "SPARC_Lelli2016c.mrt")
    tasks = [(p, meta, q.THICKNESS_H, q.N_QUAD) for p in sorted(root.glob("*_rotmod.dat"))]
    grid = models()
    with Pool(6, initializer=install_grid) as pool:
        data = dict(x for x in pool.map(q.fit_galaxy_worker, tasks) if x is not None)
    assert len(data) == 171
    for name, track, field in [("canon", "canon_tier1_374", "chi2_with_priors"),
                               ("all", "li2018_545", "chi2_total"),
                               ("clean", "li2018_545", "chi2_total")]:
        rows = [v[track] for v in data.values() if name != "clean" or v["clean_Q12_inc30"]]
        block = out[name] = {"n": len(rows)}
        for key in grid:
            d = np.array([r[key][field] - r["rar"][field] for r in rows])
            boot = np.random.default_rng(20261220).choice(d, (20000, len(d))).sum(axis=1)
            block[key] = dict(delta=d.sum(), wins=int((d < 0).sum()),
                              ci=np.percentile(boot, [2.5, 97.5]).tolist())
    print(json.dumps(out, indent=2, allow_nan=False))


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
