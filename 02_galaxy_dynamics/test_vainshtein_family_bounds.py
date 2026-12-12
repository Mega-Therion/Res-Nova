"""Checks for the corrected c_T=c Horndeski exponent comparison."""

from vainshtein_family_bounds import compute


def main() -> None:
    result = compute()
    assert result["inputs"]["mercury_orbital_eccentricity"] == 0.205630
    assert result["inputs"]["ephemeris_source"] == "EPM2011 supplementary perihelion residual: -0.002 +/- 0.003 arcsec/century"
    assert result["inputs"]["ephemeris_2sigma_interval_arcsec_per_century"] == [-0.008, 0.004]\n    assert result["inputs"]["sign_matched_sunward_2sigma_allowance_arcsec_per_century"] == 0.008\n    assert result["inputs"]["mercury_precession_signed_arcsec_per_century"] < 0
    assert abs(result["inputs"]["mercury_violation_factor"] - 193.06161638917433) < 1e-9
    assert abs(result["inputs"]["mercury_precession_magnitude_arcsec_per_century"] - 1.544492931113394) < 1e-12
    assert abs(result["G3_Xn_box_phi"]["rows"][0]["p_required"] - 1.773597448627427) < 1e-10
    assert result["G3_Xn_box_phi"]["rows"][0]["p_available_supremum"] == 1.5

    g2 = result["G2_pure_k_mouflage"]
    assert g2["p_required"] > g2["p_available_supremum"] == 2.0

    g3 = result["G3_Xn_box_phi"]
    assert g3["continuous_n_ge_1_gap_monotonicity"]["conclusion"].startswith("The complete continuous monomial family")\n    assert g3["continuous_n_ge_1_gap_monotonicity"]["sqrt_4BL"] > g3["continuous_n_ge_1_gap_monotonicity"]["A_plus_C"]\n    assert g3["all_sampled_integer_n_fail"] is True
    assert g3["n_to_infinity"]["p_required"] > g3["n_to_infinity"]["p_available_supremum"]
    assert all(row["exponent_gap"] > 0 for row in g3["rows"])

    spiral_p = g3["rows"][0]["p_required"]
    dwarf_ps = [row["p_required"] for row in result["dwarf_mass_checks_at_alpha_one_third"]]
    assert all(p > spiral_p for p in dwarf_ps)
    print("Vainshtein family exponent tests: PASS")


if __name__ == "__main__":
    main()
