#!/usr/bin/env python3
"""Sensitivity analysis for the compressed LLR active-coupling exclusion.

The calculation is deliberately analytic. It tests how the likelihood-ratio
penalty changes when the adopted LLR scale is multiplied by large factors,
when each active-scan value is used, and when the prior half-width changes.
It does not replace a full LLR ephemeris likelihood.
"""
from __future__ import annotations
import json
import math
from pathlib import Path

OUT = Path(__file__).parent
ETA_MIN = 9.02e-3
SIGMA_LLR = 3.9e-14
SCAN_VALUES = [0.00902, 0.0093, 0.0142, 0.0144, 0.0166, 0.0172,
               0.0333, 0.0334, 0.0744, 0.0799]
SCALE_FACTORS = [1e-6, 1e-3, 1e-2, 1e-1, 1, 10, 1e3, 1e6,
                 1e9, 1e10, 1e11, 1.18e11, 2.31e11, 1e12]
PRIOR_HALFWIDTHS = [1e-3, 1e-2, 1e-1, 1, 10]


def penalty(eta: float, sigma: float) -> dict[str, float]:
    z = eta / sigma
    log_likelihood_ratio = -0.5 * z * z
    return {
        "z": z,
        "log_likelihood_ratio": log_likelihood_ratio,
        "log10_likelihood_ratio": log_likelihood_ratio / math.log(10),
    }


def main() -> None:
    scale_table = []
    for factor in SCALE_FACTORS:
        sigma = factor * SIGMA_LLR
        row = {"scale_factor": factor, "sigma": sigma}
        row.update(penalty(ETA_MIN, sigma))
        scale_table.append(row)

    scan_table = []
    for eta in SCAN_VALUES:
        row = {"eta_active_scan": eta}
        row.update(penalty(eta, SIGMA_LLR))
        scan_table.append(row)

    thresholds = {}
    for z in [1, 1.96, 3, 5, 10]:
        sigma_required = ETA_MIN / z
        thresholds[str(z)] = {
            "sigma_required": sigma_required,
            "scale_factor_relative_to_adopted": sigma_required / SIGMA_LLR,
        }

    prior_table = [
        {"prior_halfwidth": w, "scan_minimum_inside_prior": ETA_MIN <= w}
        for w in PRIOR_HALFWIDTHS
    ]

    result = {
        "status": "analytic sensitivity of conditional compressed LLR likelihood",
        "model": "log L(eta) = -0.5*(eta/sigma_LLR)^2 with y_LLR=0",
        "eta_active_scan_minimum": ETA_MIN,
        "adopted_sigma_LLR": SIGMA_LLR,
        "scale_sensitivity": scale_table,
        "active_scan_sensitivity_at_adopted_scale": scan_table,
        "sigma_thresholds": thresholds,
        "prior_halfwidth_sensitivity": prior_table,
        "interpretation": {
            "baseline": "The retired active scan minimum is excluded by the compressed model.",
            "robustness": "The exclusion remains multi-sigma until sigma_LLR is inflated by approximately 1.18e11 for the 95% threshold.",
            "limitation": "This is not a full empirical LLR likelihood or a proof about the live minimal AeST action.",
        },
    }
    (OUT / "llr_scale_compression_sensitivity.json").write_text(
        json.dumps(result, indent=2) + "\n"
    )
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
