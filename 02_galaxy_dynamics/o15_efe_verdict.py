#!/usr/bin/env python3
"""Aggregate the O15 EFE sweep and evaluate the armed R15 falsification trigger.

Reads the frozen baseline SPARC_TIER1_QUMOND_2D.json (eta=0) plus every
SPARC_TIER1_QUMOND_2D_EFE_<eta>.json in this directory and reports, per
protocol and rival: delta chi2(rival - mu_std), rival wins, 95% bootstrap CI,
as a function of the uniform external-field amplitude eta.

Trigger (R15): the deficit "reproduces" under EFE inclusion iff at every
physically plausible eta the rival-vs-mu_std CI still strictly excludes zero.
Note eta -> 1 is degenerate (S -> small for every law: all models converge to
Newtonian), so the informative band is eta <= ~0.3.
"""
import glob
import json
import os

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                    "SPARC_TIER1_QUMOND_2D.json")
TRACKS = ("canon_tier1_374_all_171", "li2018_545_all_171",
          "li2018_545_clean_Q12_inc30")


def cells(path):
    d = json.load(open(path))
    out = {}
    for tr in TRACKS:
        blk = d.get(tr)
        if not blk:
            continue
        out[tr] = {
            "models": {m: ms["median_reduced_chi2"] for m, ms in blk["models"].items()},
            "pairwise": blk["pairwise_vs_mu_std"],
            "n_gal": blk["n_galaxies"],
        }
    return out


def main():
    rows = {0.0: cells(BASE)}
    for p in sorted(glob.glob(os.path.join(os.path.dirname(BASE),
                                           "SPARC_TIER1_QUMOND_2D_EFE_*.json"))):
        d = json.load(open(p))
        rows[float(d["efe"]["eta"])] = cells(p)

    for tr in TRACKS:
        print(f"\n=== {tr} ===")
        rivals = sorted(set(r for v in rows.values() for r in v[tr]["pairwise"]))
        for rv in rivals:
            print(f"  {rv}:")
            for eta in sorted(rows):
                pw = rows[eta][tr]["pairwise"].get(rv)
                if not pw:
                    continue
                ci = pw["bootstrap_95ci_total_chi2"]
                flag = "  <-- CI includes 0" if ci[0] <= 0 <= ci[2] else ""
                print(f"    eta={eta:>5}: dChi2={pw['delta_total_chi2']:+9.1f} "
                      f"wins={pw['rival_wins_galaxies']:>3}/{rows[eta][tr]['n_gal']} "
                      f"CI95=[{ci[0]:+9.1f},{ci[2]:+9.1f}]{flag}")
        print("  median chi2_red by model:")
        for eta in sorted(rows):
            ms = rows[eta][tr]["models"]
            print(f"    eta={eta:>5}: " + "  ".join(f"{m}={v:.3f}" for m, v in ms.items()))

    # verdict
    print("\n=== trigger evaluation (informative band eta <= 0.3) ===")
    surviving = []
    closing = []
    for rv in set(r for v in rows.values() for tr in TRACKS for r in v[tr]["pairwise"]):
        still_excludes = True
        for tr in TRACKS:
            for eta in sorted(rows):
                if eta > 0.3:
                    continue
                pw = rows[eta][tr]["pairwise"].get(rv)
                if pw:
                    ci = pw["bootstrap_95ci_total_chi2"]
                    if ci[0] <= 0 <= ci[2]:
                        still_excludes = False
        (surviving if still_excludes else closing).append(rv)
    print(f"rivals whose advantage survives physical eta: {surviving}")
    print(f"rivals whose gap closes inside physical eta: {closing}")


if __name__ == "__main__":
    main()
