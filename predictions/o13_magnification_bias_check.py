#!/usr/bin/env python3
"""O13 — Magnification-bias dipole sensitivity receipt for Euclid DR1 P1 test.

Computes exact idealized shot-noise variance on a spin-0 dipole amplitude
kappa_1 estimated from galaxy number counts delta_n = (5s - 2) * kappa + noise
over sky fraction f_sky, and checks the s = 0.4 null point.
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

FULL_SKY_DEG2 = 41252.96125
EUCLID_AREA_DEG2 = 14000.0
PROVISIONAL_MASK_DEG2 = 19438.0


def dipole_sigma_kappa1(
    n_gal_per_deg2: float,
    area_deg2: float,
    slope_s: float,
) -> float:
    """Idealized shot-noise 1-sigma error on dipole amplitude kappa_1.

    For delta_n = A * cos(theta) + noise with Var(noise) = 1/N_tot over full sky,
    Var(A) = 3 / N_tot. With partial sky fraction f_sky, Var(A) ~ 3 / (f_sky * N_full)
    = 3 / N_obs (ignoring mask mode-coupling penalty, noted in receipt).
    Since A = (5s - 2) * kappa_1, sigma(kappa_1) = sqrt(3 / N_obs) / |5s - 2|.
    """
    gain = abs(5.0 * slope_s - 2.0)
    if gain == 0.0:
        return math.inf
    n_obs = n_gal_per_deg2 * area_deg2
    return math.sqrt(3.0 / n_obs) / gain


def build_receipt() -> dict:
    # Representative Euclid-wide background densities (gal / arcmin^2 -> gal / deg^2)
    # 30 gal/arcmin^2 = 108,000 gal/deg^2; 1 gal/arcmin^2 = 3,600 gal/deg^2
    densities_deg2 = [3600.0, 18000.0, 108000.0]
    slopes = [0.2, 0.4, 0.6, 0.8]

    grid = []
    for n_deg2 in densities_deg2:
        for s in slopes:
            sig = dipole_sigma_kappa1(n_deg2, EUCLID_AREA_DEG2, s)
            grid.append(
                {
                    "n_gal_per_deg2": n_deg2,
                    "n_gal_per_arcmin2": n_deg2 / 3600.0,
                    "area_deg2": EUCLID_AREA_DEG2,
                    "f_sky": round(EUCLID_AREA_DEG2 / FULL_SKY_DEG2, 4),
                    "slope_s": s,
                    "mag_gain_5s_minus_2": round(5.0 * s - 2.0, 4),
                    "sigma_kappa1_shot_only": None if math.isinf(sig) else sig,
                    "min_detectable_3sigma_kappa1": (
                        None if math.isinf(sig) else 3.0 * sig
                    ),
                }
            )

    return {
        "protocol_id": "RN-EUCLID-DR1-O13",
        "status": "PROTOCOL_FILED_SHOT_NOISE_BASELINE",
        "notes": [
            "Shot-noise-only lower bound; mask coupling (M_ll') and intrinsic clustering variance increase sigma_kappa1.",
            "s = 0.4 gives 5s - 2 = 0 exactly and serves as the pre-registered null control.",
            f"Euclid area {EUCLID_AREA_DEG2:.0f} deg^2 vs provisional mask {PROVISIONAL_MASK_DEG2:.0f} deg^2.",
            "LOCKED_PREDICTIONS.json remains NOT_LOCKED. DOI 10.5281/zenodo.24109539 is mirrored at predictions/mirrors/zenodo-24109539/; the file is the forecast paper, not Euclid DR1 catalogs, and ots is not installed.",
        ],
        "grid": grid,
    }


def self_test() -> None:
    assert math.isinf(dipole_sigma_kappa1(108000.0, EUCLID_AREA_DEG2, 0.4))
    s_hi = dipole_sigma_kappa1(108000.0, EUCLID_AREA_DEG2, 0.8)
    s_lo = dipole_sigma_kappa1(108000.0, EUCLID_AREA_DEG2, 0.6)
    assert math.isclose(s_lo / s_hi, 2.0, rel_tol=1e-12)
    assert s_hi > 0.0 and math.isfinite(s_hi)
    print("O13 self-test PASS")


def main() -> int:
    if "--self-test" in sys.argv:
        self_test()
        return 0
    receipt = build_receipt()
    out_path = Path(__file__).with_name("O13_MAGNIFICATION_BIAS_RECEIPT.json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
