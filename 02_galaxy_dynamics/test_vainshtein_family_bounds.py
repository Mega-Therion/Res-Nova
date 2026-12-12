"""Checks for the corrected c_T=c Horndeski exponent comparison."""

from vainshtein_family_bounds import compute


def test_corrected_mercury_factor_and_spiral_baseline():
    result = compute()
    assert abs(result["inputs"]["mercury_violation_factor"] - 986.3873683898939) < 1e-9
    assert abs(result["G3_Xn_box_phi"]["rows"][0]["p_required"] - 1.8897265639931204) < 1e-10
    assert result["G3_Xn_box_phi"]["rows"][0]["p_available_supremum"] == 1.5


def test_pure_k_mouflage_exponent_bound_remains_excluded():
    result = compute()["G2_pure_k_mouflage"]
    assert result["p_required"] > result["p_available_supremum"] == 2.0


def test_g3_family_fails_when_mass_scaling_and_available_exponent_are_coupled():
    result = compute()["G3_Xn_box_phi"]
    assert result["all_sampled_integer_n_fail"] is True
    assert result["n_to_infinity"]["p_required"] > result["n_to_infinity"]["p_available_supremum"]
    assert all(row["exponent_gap"] > 0 for row in result["rows"])


def test_dwarf_unscreened_requirements_are_stronger_than_spiral_baseline():
    result = compute()
    spiral_p = result["G3_Xn_box_phi"]["rows"][0]["p_required"]
    dwarf_ps = [row["p_required"] for row in result["dwarf_mass_checks_at_alpha_one_third"]]
    assert all(p > spiral_p for p in dwarf_ps)
