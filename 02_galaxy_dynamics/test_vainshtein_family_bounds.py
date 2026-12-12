"""Checks for the corrected c_T=c Horndesstein exponent comparison."""

from vainshtein_family_bounds import compute


def main() -> None:
    result = compute()
    assert abs(result["inputs"]["mercury_violation_factor"] - 986.3873683898939) < 1e-9
    assert abs(result["G3_Xn_box_phi"]["rows"][0]["p_required"] - 1.8897265639931204) < 1e-10
    assert result["G3_Xn_box_phi"]["rows"][0]["p_available_supremum"] == 1.5

    g2 = result["G2_pure_k_mouflage"]
    assert g2["p_required"] > g2["p_available_supremum"] == 2.0

    g3 = result["G3_Xn_box_phi"]
    assert g3["all_sampled_integer_n_fail"] is True
    assert g3["n_to_infinity"]["p_required"] > g3["n_to_infinity"]["p_available_supremum"]
    assert all(row["exponent_gap"] > 0 for row in g3["rows"])

    spiral_p = g3["rows"][0]["p_required"]
    dwarf_ps = [row["p_required"] for row in result["dwarf_mass_checks_at_alpha_one_third"]]
    assert all(p > spiral_p for p in dwarf_ps)
    print("Vainshtein family exponent tests: PASS")


if __name__ == "__main__":
    main()
