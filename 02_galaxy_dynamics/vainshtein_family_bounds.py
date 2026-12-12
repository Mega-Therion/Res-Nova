#!/usr/bin/env python3
"""Recompute the c_T=c Horndeski Vainshtein exponent bounds.

This is an exponent-level comparison, not a solution of the nested AeST field
equations. It uses the corrected Mercury-precession factor from
VAINSHTEIN_PREQ.md and the same unscreened-galaxy saturation convention as
TARGET_D7 §11.3.

For the G3 = X^n Box(phi) family:
  alpha_n = (2n - 1)/(4n - 1),  r_V(M) proportional to M**alpha_n
  p_available = 2 - 1/(2n).

For pure k-mouflage G2 with J'(Y) proportional to Y**(m/2), the static
flux equation gives r_V proportional to M**(1/2) and
p_available = 2m/(m+1), whose supremum is 2.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any

A0 = 1.1607e-10
G = 6.67430e-11
MSUN = 1.98847e30
GM_SUN = 1.32712e20
R_MERCURY = 5.7909e10
PC = 3.085677581e16
MERCURY_PERIOD_YR = 0.240846
MERCURY_ECCENTRICITY = 0.205630
EPM2011_MERCURY_RESIDUAL_ARCSEC_PER_CY = -0.002
EPM2011_MERCURY_UNCERTAINTY_ARCSEC_PER_CY = 0.003
# In the spherical D7 branch, grad(chi) is aligned with grad(Phi_N), while
# matter accelerates as -grad(Phi); the extra scalar force is Sunward and the
# perihelion shift is negative in the outward-positive Gauss convention.
# Use the negative 2-sigma EPM2011 edge, by sign.
BOUND_ARCSEC_PER_CY = abs(EPM2011_MERCURY_RESIDUAL_ARCSEC_PER_CY - 2.0 * EPM2011_MERCURY_UNCERTAINTY_ARCSEC_PER_CY)
M_GALAXY_SUN = 1.0e11
G3_N_VALUES = (1, 2, 3, 4, 5, 6, 8, 10, 20, 50, 100)


def mercury_precession_arcsec_per_century() -> float:
    """Exact orbit-averaged constant-tail precession, including Mercury's eccentricity."""
    angle_rad_per_orbit = (
        2.0 * math.pi * A0 * R_MERCURY**2 / GM_SUN
        * math.sqrt(1.0 - MERCURY_ECCENTRICITY**2)
    )
    orbits_per_century = 100.0 / MERCURY_PERIOD_YR
    return (
        angle_rad_per_orbit
        * orbits_per_century
        * (180.0 / math.pi)
        * 3600.0
    )


def required_exponent(m_galaxy_solar: float, alpha: float, factor: float) -> dict[str, float]:
    """p needed at Mercury when r_V(M_galaxy) saturates r_MOND(M_galaxy)."""
    if m_galaxy_solar <= 1.0 or alpha <= 0.0:
        raise ValueError("galaxy mass must exceed one solar mass and alpha must be positive")
    m_galaxy = m_galaxy_solar * MSUN
    r_mond_galaxy = math.sqrt(G * m_galaxy / A0)
    r_v_sun = r_mond_galaxy * (MSUN / m_galaxy) ** alpha
    g_newton_mercury = GM_SUN / R_MERCURY**2
    required_acceleration = A0 / factor
    ratio = required_acceleration / g_newton_mercury
    p_req = math.log(ratio) / math.log(R_MERCURY / r_v_sun)
    return {
        "r_mond_galaxy_pc": r_mond_galaxy / PC,
        "r_v_sun_pc": r_v_sun / PC,
        "p_required": p_req,
    }


def compute() -> dict[str, Any]:
    precession = mercury_precession_arcsec_per_century()
    factor = precession / BOUND_ARCSEC_PER_CY

    # Cubic-to-general G3 family, with the mass scaling tied to the same n.
    g3_rows = []
    for n in G3_N_VALUES:
        alpha = (2.0 * n - 1.0) / (4.0 * n - 1.0)
        p_available = 2.0 - 1.0 / (2.0 * n)
        req = required_exponent(M_GALAXY_SUN, alpha, factor)
        g3_rows.append({
            "n": n,
            "mass_exponent_alpha": alpha,
            **req,
            "p_available_supremum": p_available,
            "exponent_gap": req["p_required"] - p_available,
            "meets_precession_exponent": p_available >= req["p_required"],
        })

    # The n -> infinity limit: alpha -> 1/2 and p_available -> 2.
    g3_limit = {
        "mass_exponent_alpha": 0.5,
        **required_exponent(M_GALAXY_SUN, 0.5, factor),
        "p_available_supremum": 2.0,
    }
    g3_limit["exponent_gap"] = (
        g3_limit["p_required"] - g3_limit["p_available_supremum"]
    )

    # Pure k-mouflage: r^2 J'(g^2) g = const * M gives r_V ~ M^(1/2).
    g2 = {
        "mass_exponent_alpha": 0.5,
        **required_exponent(M_GALAXY_SUN, 0.5, factor),
        "p_available_supremum": 2.0,
        "p_available_for_m": "2m/(m+1), m>0",
    }
    g2["exponent_gap_to_supremum"] = (
        g2["p_required"] - g2["p_available_supremum"]
    )

    # Continuous-n monotonicity: Delta(n)=p_required(n)-p_available(n).
    # With alpha_n=(2n-1)/(4n-1), write
    # p_required=B*(4n-1)/(A*n+C), A=4D-2L, C=L-D.
    # Then Delta'=2*B*L/(A*n+C)^2 - 1/(2*n^2).
    m_galaxy = M_GALAXY_SUN * MSUN
    r_mond_galaxy = math.sqrt(G * m_galaxy / A0)
    D = math.log(r_mond_galaxy / R_MERCURY)
    L = math.log(M_GALAXY_SUN)
    required_acceleration = A0 / factor
    g_newton_mercury = GM_SUN / R_MERCURY**2
    B = -math.log(required_acceleration / g_newton_mercury)
    Alinear = 4.0 * D - 2.0 * L
    Clinear = L - D
    assert Alinear > 0.0 and Clinear > 0.0
    sqrt_4BL = math.sqrt(4.0 * B * L)
    AplusC = Alinear + Clinear
    # For n>=1, A*n+C <= (A+C)*n; this strict inequality proves Delta'>0.
    assert sqrt_4BL > AplusC
    delta_at_one = g3_rows[0]["exponent_gap"]
    assert delta_at_one > 0.0
    continuous_monotonicity = {
        "A": Alinear,
        "C": Clinear,
        "sqrt_4BL": sqrt_4BL,
        "A_plus_C": AplusC,
        "Delta_at_n1": delta_at_one,
        "proof_condition": "sqrt(4*B*L) > A+C, with A,C>0, implies Delta'(n)>0 for all real n>=1",
        "conclusion": "The complete continuous monomial family n>=1 fails under the stated assumptions; not only the sampled integer n values."
    }

    # Stronger unscreened-galaxy requirements at dwarf masses, retaining the
    # most permissive cubic G3 mass scaling alpha=1/3 for comparison.
    dwarf_rows = []
    for mass in (1.0e6, 1.0e3):
        dwarf_rows.append({
            "m_galaxy_solar": mass,
            **required_exponent(mass, 1.0 / 3.0, factor),
            "cubic_galileon_p": 1.5,
        })

    return {
        "schema_version": "1.0",
        "tier": "D",
        "purpose": "operator-family exponent comparison; not a field solution",
        "inputs": {
            "a0_m_s2": A0,
            "mercury_orbital_eccentricity": MERCURY_ECCENTRICITY,
            "mercury_precession_model": "Gauss secular average for constant radial acceleration: 2*pi*A*a^2*sqrt(1-e^2)/(G*M)",
            "mercury_precession_magnitude_arcsec_per_century": precession,
            "mercury_precession_signed_arcsec_per_century": -precession,
            "ephemeris_source": "EPM2011 supplementary perihelion residual: -0.002 +/- 0.003 arcsec/century",
            "ephemeris_residual_arcsec_per_century": EPM2011_MERCURY_RESIDUAL_ARCSEC_PER_CY,
            "ephemeris_uncertainty_arcsec_per_century": EPM2011_MERCURY_UNCERTAINTY_ARCSEC_PER_CY,
            "ephemeris_2sigma_interval_arcsec_per_century": [
                EPM2011_MERCURY_RESIDUAL_ARCSEC_PER_CY - 2.0 * EPM2011_MERCURY_UNCERTAINTY_ARCSEC_PER_CY,
                EPM2011_MERCURY_RESIDUAL_ARCSEC_PER_CY + 2.0 * EPM2011_MERCURY_UNCERTAINTY_ARCSEC_PER_CY,
            ],
            "sign_matched_sunward_2sigma_allowance_arcsec_per_century": BOUND_ARCSEC_PER_CY,
            "precession_bound_arcsec_per_century": BOUND_ARCSEC_PER_CY,
            "mercury_violation_factor": factor,
            "galaxy_saturation_mass_solar": M_GALAXY_SUN,
            "mass_radius_saturation": "r_V(M_galaxy) = r_MOND(M_galaxy)",
        },
        "G2_pure_k_mouflage": g2,
        "G3_Xn_box_phi": {
            "formula_mass_exponent": "(2n-1)/(4n-1)",
            "formula_available_exponent": "2-1/(2n)",
            "rows": g3_rows,
            "n_to_infinity": g3_limit,
            "continuous_n_ge_1_gap_monotonicity": continuous_monotonicity,
            "all_sampled_integer_n_fail": all(
                not row["meets_precession_exponent"] for row in g3_rows
            ),
        },
        "dwarf_mass_checks_at_alpha_one_third": dwarf_rows,
        "interpretation": [
            "The old p_req=2.34 value used the retracted 5.7e5 factor and is superseded.",
            "Mercury's orbital eccentricity is included in the Gauss secular-average precession: 2*pi*A*a^2*sqrt(1-e^2)/(G*M).",
            "The spherically symmetric D7 solution has grad(chi) aligned with grad(Phi_N), while matter acceleration is -grad(Phi); the scalar tail is inward/Sunward, so its perihelion shift is negative in the outward-positive Gauss convention.",
            "The comparison uses the EPM2011 supplementary residual -0.002 +/- 0.003 arcsec/cy; the sign-matched 2sigma edge for a negative prediction is -0.008 arcsec/cy. This is dataset-specific, not a universal bound.",
            "The EPM2011 supplementary residual is a legacy ephemeris result whose extraction fixes PPN parameters to GR and omits some dynamical terms; this is not a full ephemeris refit.",
            "The 0.0016 arcsec/cy uncertainty cited for Venus must not be assigned to Mercury; Mercury's residual is -0.002 +/- 0.003 arcsec/cy.",
            "For pure k-mouflage, p_req exceeds the p<2 supremum under the stated mass-saturation convention.",
            "For the G3=X^n Box(phi) family, the available p and the Vainshtein-radius mass scaling must be changed together; the required exponent rises faster than the available exponent in the sampled family and its n->infinity limit.",
            "This does not solve the nonlinear nested field equations, demonstrate a full Cassini pass, or select an AeST branch.",
            "The aether-projected non-Horndeski extension and its tensor-speed/degeneracy conditions remain open.",
        ],
    }


def main() -> None:
    result = compute()
    out = Path(__file__).with_name("VAINSHTEIN_FAMILY_BOUNDS.json")
    out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
