#!/usr/bin/env python3
"""Score PREREG_REMAINDER.md. Does not edit that file.

BAO only: DESI DR2, r_d from Aubourg et al. 2015 eq. 16, the same convention as
o3_ln2_cmb_bao_sn.py. No supernovae. No CMB likelihood.

Models, flat:
  w = -1
  remainder  rho_L(z) = rho_L0 * [1 + nu * (E_baseline(z)^2 - 1)]
  free CPL (w0, wa)

Decision rule is the pre-registration's, applied to these three minima.
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import cosmo_data as cd  # noqa: E402
from ceiling_model_bao_sn import load_bao  # noqa: E402
from ceiling_model_cmb_bao_sn import CKMS, dm_over, omega_r, rd_mpc  # noqa: E402

PENALTY = 1.0e9


def expansion(om, h, nu=0.0, w0=-1.0, wa=0.0):
    """Return E(z). nu != 0 builds the named remainder on the w = -1 baseline.
    A (w0, wa) pair other than (-1, 0) builds CPL and ignores nu.
    """
    orad = omega_r(om, h)
    ol = 1.0 - om - orad
    if ol <= 0.0 or orad <= 0.0:
        return None

    def e_base(z):
        z = np.asarray(z, float)
        return np.sqrt(orad * (1.0 + z) ** 4 + om * (1.0 + z) ** 3 + ol)

    if (w0, wa) != (-1.0, 0.0):

        def e_cpl(z):
            z = np.asarray(z, float)
            de = (
                ol
                * (1.0 + z) ** (3.0 * (1.0 + w0 + wa))
                * np.exp(-3.0 * wa * z / (1.0 + z))
            )
            arg = orad * (1.0 + z) ** 4 + om * (1.0 + z) ** 3 + de
            out = np.full(np.shape(z), np.nan)
            ok = np.isfinite(arg) & (arg > 0.0)
            out[ok] = np.sqrt(arg[ok])
            return out

        return e_cpl

    def e_rem(z):
        z = np.asarray(z, float)
        base = e_base(z)
        ol_z = ol * (1.0 + nu * (base**2 - 1.0))
        arg = orad * (1.0 + z) ** 4 + om * (1.0 + z) ** 3 + ol_z
        out = np.full(np.shape(z), np.nan)
        ok = (
            np.isfinite(arg)
            & (arg > 0.0)
            & np.isfinite(ol_z)
            & (ol_z > 0.0)
            & np.isfinite(base)
        )
        out[ok] = np.sqrt(arg[ok])
        return out

    return e_rem


def chi_bao(E, h, om, ob, zb, db, qb, cinv):
    if E is None or not (0.5 < h < 0.9 and 0.015 < ob < 0.03 and 0.05 < om < 0.7):
        return PENALTY
    try:
        rd = rd_mpc(ob, om * h * h)
        zprobe = np.concatenate([np.linspace(0.0, 3.0, 61), [float(np.max(zb))]])
        trial = E(zprobe)
    except (ValueError, ZeroDivisionError, FloatingPointError):
        return PENALTY
    if trial is None or rd <= 0.0 or not np.all(np.isfinite(trial)):
        return PENALTY
    dh0 = CKMS / (100.0 * h)
    DM = dm_over(E, zb) * dh0 / rd
    if not np.all(np.isfinite(DM)):
        return PENALTY
    DH = dh0 / E(zb) / rd
    DV = (zb * DM**2 * DH) ** (1.0 / 3.0)
    pred = np.array(
        [
            {"DM_over_rs": DM[i], "DH_over_rs": DH[i], "DV_over_rs": DV[i]}[qb[i]]
            for i in range(len(zb))
        ]
    )
    if not np.all(np.isfinite(pred)):
        return PENALTY
    resid = db - pred
    return float(resid @ cinv @ resid)


def fit(objective, starts):
    best = None
    for x0 in starts:
        opt = minimize(
            objective,
            x0,
            method="Nelder-Mead",
            options={"xatol": 1e-6, "fatol": 1e-4, "maxiter": 6000},
        )
        opt2 = minimize(
            objective,
            opt.x,
            method="Nelder-Mead",
            options={"xatol": 1e-6, "fatol": 1e-4, "maxiter": 4000},
        )
        chosen = opt2 if opt2.fun <= opt.fun else opt
        if best is None or chosen.fun < best.fun:
            best = chosen
    return best


def main():
    zb, db, qb, cov = load_bao(cd.path("desi_mean"), cd.path("desi_cov"))
    cinv = np.linalg.inv(cov)

    def chi_w(p):
        om, h, ob = p
        return chi_bao(expansion(om, h), h, om, ob, zb, db, qb, cinv)

    def chi_nu(p):
        om, h, ob, nu = p
        if not -1.5 < nu < 1.5:
            return PENALTY
        return chi_bao(expansion(om, h, nu=nu), h, om, ob, zb, db, qb, cinv)

    def chi_cpl(p):
        om, h, ob, w0, wa = p
        if not (-3.0 < w0 < 1.0 and -5.0 < wa < 5.0):
            return PENALTY
        return chi_bao(expansion(om, h, w0=w0, wa=wa), h, om, ob, zb, db, qb, cinv)

    base = fit(
        chi_w, [[0.30, 0.68, 0.02237], [0.32, 0.70, 0.0220], [0.28, 0.67, 0.0225]]
    )
    rem = fit(
        chi_nu,
        [
            [base.x[0], base.x[1], base.x[2], 0.0],
            [base.x[0], base.x[1], base.x[2], 0.05],
            [base.x[0], base.x[1], base.x[2], -0.05],
            [0.30, 0.68, 0.02237, 0.1],
        ],
    )
    cpl = fit(
        chi_cpl,
        [
            [base.x[0], base.x[1], base.x[2], -1.0, 0.0],
            [base.x[0], base.x[1], base.x[2], -0.8, -0.5],
            [base.x[0], base.x[1], base.x[2], -1.1, 0.4],
            [0.30, 0.67, 0.0222, -0.9, -0.8],
        ],
    )

    improve_rem = float(base.fun - rem.fun)
    improve_cpl = float(base.fun - cpl.fun)
    if improve_rem <= 1.0e-3:
        verdict = "LOSES"
        reading = "rho_Lambda stays a constant after nullification"
    elif improve_rem > improve_cpl:
        verdict = "WINS_AS_DISTURBANCE"
        reading = "the density is the disturbance"
    else:
        verdict = "INCONCLUSIVE"
        reading = "the constant reading is unchanged"

    out = {
        "protocol": "PREREG_REMAINDER.md",
        "executed": True,
        "data": "DESI DR2 BAO only, Aubourg 2015 r_d, no supernova, no CMB likelihood",
        "n_bao": int(len(db)),
        "w_minus_1": {
            "omega_m": float(base.x[0]),
            "h": float(base.x[1]),
            "omega_b": float(base.x[2]),
            "chi2": float(base.fun),
        },
        "remainder": {
            "omega_m": float(rem.x[0]),
            "h": float(rem.x[1]),
            "omega_b": float(rem.x[2]),
            "nu": float(rem.x[3]),
            "chi2": float(rem.fun),
            "improvement_over_w_minus_1": improve_rem,
        },
        "cpl": {
            "omega_m": float(cpl.x[0]),
            "h": float(cpl.x[1]),
            "omega_b": float(cpl.x[2]),
            "w0": float(cpl.x[3]),
            "wa": float(cpl.x[4]),
            "chi2": float(cpl.fun),
            "improvement_over_w_minus_1": improve_cpl,
        },
        "verdict": verdict,
        "reading": reading,
        "tier": "[D] test outcome. rho_Lambda is not derived. Omega_Lambda = ln 2 was not an input. No tier promotion.",
    }
    dest = HERE / "REMAINDER_BAO_RESULT.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(json.dumps(out, indent=2))


if __name__ == "__main__":
    main()
