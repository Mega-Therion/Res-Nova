#!/usr/bin/env python3
"""POST-HOC completion of the stopped check named in RECORD.md (2026-12-03):

  "Not done: a direct refit of route B with Salpeter masses. It was started and
   then stopped, because the machine ran low on memory."

Route B's primary settings use the observed SPS M/L converted Salpeter -> Chabrier
by subtracting dimf = 0.24 dex (`run_dynpop_anchor.DIMF`). The direct Salpeter
refit sets dimf = 0.0, i.e. the observed M/L_SPS,Salp enters unconverted.
Everything else is the frozen primary: jam = "PLcyl", mu_gas_late = 0.10,
same 500-galaxy matched sample (same seed), same estimator and grid.

This is a post-hoc diagnostic, not pre-registered; the O4 verdict is unchanged.
Writes SALPETER_REFIT_ROUTE_B.json.
"""

import json
from pathlib import Path

import numpy as np

import run_dynpop_anchor as R

HERE = Path(__file__).resolve().parent


def main():
    hz, lng_t, lm_t = R.rc100_level()
    a0_hz = hz["rescaled_h0p677"]
    d = R.load_extract(HERE / "dynpop_extract.csv")
    e = R.derive(d)
    need = ["logMLobs_Re_SPS_Salp", "logMLdyn_Re_PLcyl", "logMLdyn_Re_PLsph", "logMt_Re_PLcyl",
            "logMt_Re_PLsph", "logMt_rhalf_PLcyl", "rhalf_arcsec_PLcyl", "logMt_Re_NFWcyl",
            "nsa_elpetro_mass", "nsa_sersic_n", "DA", "Re_arcsec_MGE"] + ["fdm_Re_" + t for t in R.HALO_TAGS]
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.all([np.isfinite(d[k]) for k in need], axis=0) & (e["Re_kpc"] > 0) & (e["rhalf_kpc"] > 0)
    q &= d["nsa_elpetro_mass"] > 0
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    with np.errstate(invalid="ignore"):
        win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
        win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    prim, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    assert len(prim) == 500, len(prim)

    runs = []
    # the stopped refit: Salpeter M/L (dimf = 0), primary JAM and gas settings
    for tag, jam, dimf, mu in [
        ("salpeter_PLcyl_mu0.10", "PLcyl", 0.0, 0.10),
        ("salpeter_PLcyl_mu0.00", "PLcyl", 0.0, 0.0),
        ("salpeter_PLsph_mu0.10", "PLsph", 0.0, 0.10),
        ("chabrier_PLcyl_mu0.10_check", "PLcyl", R.DIMF, 0.10),
    ]:
        r = R.fit(R.route_B(d, e, prim, jam=jam, dimf=dimf, mu_late=mu))
        p = R.phi(r["a0"], a0_hz)
        r.update({"tag": tag, "jam": jam, "dimf_salp_to_chab": dimf,
                  "mu_gas_late": mu, "a0_over_ref": r["a0"] / R.A0_REF,
                  "phi": p, "category": R.category(p)})
        runs.append(r)
        print(tag, "a0/ref", round(r["a0_over_ref"], 3), "phi", round(p, 3),
              r["category"], "n_fit", r["n_fit"], "n_drop", r["n_dropped_f"])

    out = {
        "note": "POST-HOC completion of the Salpeter refit named as 'not done' in RECORD.md. "
                "dimf = 0.0 uses logMLobs_Re_SPS_Salp unconverted (Salpeter M/L); "
                "dimf = 0.24 is the frozen Chabrier primary (check row reproduces B_primary).",
        "a0_ref": R.A0_REF, "a0_hz": a0_hz, "n_matched": int(len(prim)),
        "runs": runs,
        "epistemic_tag": "[D] diagnostic; verdict unchanged",
    }
    (HERE / "SALPETER_REFIT_ROUTE_B.json").write_text(json.dumps(out, indent=2) + "\n")
    print("wrote SALPETER_REFIT_ROUTE_B.json")


if __name__ == "__main__":
    main()
