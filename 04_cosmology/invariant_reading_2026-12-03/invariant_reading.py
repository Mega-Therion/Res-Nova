#!/usr/bin/env python3
"""Redshift-independent vacuum density against the moving density fraction.

No new fit. Cosmology inputs are the published O3 and O4 numbers. The conversion
constants are CODATA 2018 values used only to put a density in SI. Output is
invariant_reading.json next to this file.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

# CODATA 2018, conversion only.
G = 6.67430e-11
C = 299792458.0
HBAR = 1.054571817e-34
MPC = 3.0856775814913673e22

# Mass density equivalent of the Planck energy density, c^5 / (hbar G^2).
RHO_PLANCK = C**5 / (HBAR * G * G)


def h_to_si(h: float) -> float:
    return h * 100e3 / MPC


def rho_crit(h: float) -> float:
    hubble = h_to_si(h)
    return 3.0 * hubble * hubble / (8.0 * math.pi * G)


def omega_lambda_of_z(omega_m: float, omega_l: float, z: float) -> float:
    """Flat w = -1. The density per volume does not depend on z; this fraction does."""
    e2 = omega_m * (1.0 + z) ** 3 + omega_l
    return omega_l / e2


CASES = [
    {
        "name": "O3 free, CMB + DESI + Pantheon+",
        "source": "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.md",
        "h": 0.6840,
        "omega_m": 0.3018,
    },
    {
        "name": "O3 ln2 point, CMB + DESI + Pantheon+",
        "source": "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.md",
        "h": 0.6802,
        "omega_m": 0.3068,
    },
    {
        "name": "O3 free, CMB + DESI + DES-Dovekie",
        "source": "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.md",
        "h": 0.6836,
        "omega_m": 0.3023,
    },
    {
        "name": "O4 frozen flat LCDM inputs",
        "source": "04_cosmology/O4_HIGHZ_RESULT.json frozen_inputs",
        "h": 0.6736,
        "omega_m": 0.3153,
    },
    {
        "name": "exact ln 2 at H0 = 67.4",
        "source": "fraction fixed by hand; H0 is the Planck-scale anchor used for SPARC rescaling",
        "h": 0.674,
        "omega_l_exact": math.log(2),
    },
    {
        "name": "exact ln 2 at H0 = 73",
        "source": "same fraction, SPARC Hubble-flow H0",
        "h": 0.730,
        "omega_l_exact": math.log(2),
    },
]

REDSHIFTS = [0.0, 0.3, 0.5, 1.0, 2.0, 1100.0]


def main() -> None:
    cases_out = []
    for case in CASES:
        h = case["h"]
        if "omega_l_exact" in case:
            omega_l = case["omega_l_exact"]
            omega_m = 1.0 - omega_l
        else:
            omega_m = case["omega_m"]
            omega_l = 1.0 - omega_m
        rho = omega_l * rho_crit(h)
        cases_out.append(
            {
                "name": case["name"],
                "source": case["source"],
                "h": h,
                "H0_km_s_Mpc": h * 100.0,
                "omega_m": omega_m,
                "omega_l": omega_l,
                "rho_lambda_kg_m3": rho,
                "rho_planck_over_rho_lambda": RHO_PLANCK / rho,
            }
        )

    fraction_rows = []
    tracked = [cases_out[0], cases_out[1]]
    for z in REDSHIFTS:
        row = {"z": z}
        for case in tracked:
            row[case["name"]] = omega_lambda_of_z(case["omega_m"], case["omega_l"], z)
        fraction_rows.append(row)

    free = cases_out[0]["rho_lambda_kg_m3"]
    pinned = cases_out[1]["rho_lambda_kg_m3"]
    low = cases_out[4]["rho_lambda_kg_m3"]
    high = cases_out[5]["rho_lambda_kg_m3"]
    summary = {
        "rho_lambda_free_over_ln2_point": free / pinned,
        "rho_lambda_H73_over_H67_4_at_fixed_ln2": high / low,
        "note": (
            "Moving H0 at fixed fraction changes the density more than "
            "pinning the fraction to ln 2 changes it."
        ),
    }

    # Ledger anchors, restated so this file stands alone. Not refit.
    scale = {
        "source": "CURRENT_STATE_READ_THIS_FIRST.md 2026-12-03 scale-consistent addendum",
        "planck_scale_a0_over_cH0_over_2pi": 1.0352e-10 / 1.0422e-10,
        "ladder_scale_a0_over_cH0_over_2pi": 1.1807e-10 / 1.1288e-10,
        "o4_shape": {
            "source": "04_cosmology/O4_HIGHZ_RESULT.json shape_diagnostic",
            "shape_chi2_const": 0.6292219149316378,
            "shape_chi2_horizon": 17.185160234390075,
            "shape_delta_chi2_const_minus_horizon": -16.555938319458438,
            "reading": "normalization-free shape prefers a constant a0 over H(z) tracking",
        },
    }

    out = {
        "tier": "[D] arithmetic on published inputs; no tier change",
        "non_claims": [
            "does not derive rho_lambda",
            "does not amend CANON.md line 5, which remains an [A] present-epoch anchor",
            "does not promote Omega_Lambda = ln 2",
            "rho_planck uses the Planck energy density over c^2 and is an order-of-magnitude comparison",
        ],
        "constants": {"G": G, "c": C, "hbar": HBAR, "Mpc_m": MPC},
        "cases": cases_out,
        "omega_lambda_of_z_flat_w_minus_1": fraction_rows,
        "comparison": summary,
        "a0_scope": scale,
    }
    dest = Path(__file__).with_name("invariant_reading.json")
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(dest)


if __name__ == "__main__":
    main()
