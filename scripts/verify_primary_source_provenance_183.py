#!/usr/bin/env python3
"""Verify primary-source provenance for Cassini EFE, a0 calibration, nu6, and C (Issue #183).

Programmatically checks that the canonical JSON and Markdown artifacts on disk match
the exact input-specific numbers, sample sizes, proxy boundaries, and governing scope
notices reconciled in `02_galaxy_dynamics/PRIMARY_SOURCE_PROVENANCE_AUDIT_183_2026-11-28.md`.

Usage:
    python3 scripts/verify_primary_source_provenance_183.py --check
    python3 scripts/verify_primary_source_provenance_183.py --self-test
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
GAL = ROOT / "02_galaxy_dynamics"

AUDIT_DOC = GAL / "PRIMARY_SOURCE_PROVENANCE_AUDIT_183_2026-11-28.md"


def _close(actual: float, expected: float, rel_tol: float = 1e-12, abs_tol: float = 1e-22) -> bool:
    return math.isclose(actual, expected, rel_tol=rel_tol, abs_tol=abs_tol)


def check_cassini_provenance(
    second_field: dict[str, Any],
    screen_mass: dict[str, Any],
    cassini_2026_09_27_md: str,
) -> list[str]:
    """Finding 1: Input-specific provenance across Cassini EFE artifacts."""
    errors: list[str] = []

    # 1. SECOND_FIELD_GATES.json (a0 = 1.1607e-10, bare mu_std inverse)
    if not _close(float(second_field.get("a0", 0.0)), 1.1607e-10, abs_tol=1e-18):
        errors.append(f"SECOND_FIELD_GATES.json a0={second_field.get('a0')!r} != 1.1607e-10")
    if second_field.get("nu") != "mu_std inverse":
        errors.append(f"SECOND_FIELD_GATES.json nu={second_field.get('nu')!r} != 'mu_std inverse'")
    if second_field.get("cassini_verdict") != "fail":
        errors.append(
            f"SECOND_FIELD_GATES.json cassini_verdict={second_field.get('cassini_verdict')!r} != 'fail'"
        )

    win = second_field.get("cassini_window_2026", {})
    c26 = float(win.get("center", 0.0))
    s26 = float(win.get("sigma", 0.0))
    if not _close(c26, 1.6e-27, abs_tol=1e-39):
        errors.append(f"SECOND_FIELD_GATES.json cassini_window_2026.center={c26} != 1.6e-27")
    if not _close(s26, 1.8e-27, abs_tol=1e-39):
        errors.append(f"SECOND_FIELD_GATES.json cassini_window_2026.sigma={s26} != 1.8e-27")

    ge = second_field.get("ge", {})
    expected_ge = {
        "1.9e-10": {
            "Q2": 1.9017920212899443e-26,
            "minus_q": 0.11680108642795509,
            "sigma_2026": 9.67662234049969,
            "sigma_older_3pm3": 5.339306737633147,
        },
        "2.4e-10": {
            "Q2": 2.0008788928811452e-26,
            "minus_q": 0.12288663843524004,
            "sigma_2026": 10.227104960450806,
            "sigma_older_3pm3": 5.669596309603817,
        },
    }
    for key, exp in expected_ge.items():
        row = ge.get(key)
        if not isinstance(row, dict):
            errors.append(f"SECOND_FIELD_GATES.json missing ge[{key!r}]")
            continue
        for field, val in exp.items():
            got = float(row.get(field, float("nan")))
            if not _close(got, val, rel_tol=1e-12, abs_tol=1e-39):
                errors.append(f"SECOND_FIELD_GATES.json ge[{key!r}].{field}={got} != {val}")
        # Verify internal window arithmetic
        q2 = float(row.get("Q2", 0.0))
        if s26 > 0:
            calc_26 = (q2 - c26) / s26
            if not _close(calc_26, exp["sigma_2026"], rel_tol=1e-12):
                errors.append(
                    f"SECOND_FIELD_GATES.json ge[{key!r}] (Q2-1.6e-27)/1.8e-27={calc_26} != {exp['sigma_2026']}"
                )
        calc_14 = (q2 - 3.0e-27) / 3.0e-27
        if not _close(calc_14, exp["sigma_older_3pm3"], rel_tol=1e-12):
            errors.append(
                f"SECOND_FIELD_GATES.json ge[{key!r}] (Q2-3e-27)/3e-27={calc_14} != {exp['sigma_older_3pm3']}"
            )

    # 2. screen_mass_cassini.json (distinct S=1 boundary run at anchor_a0_m_s2 = 1.163e-10)
    if screen_mass.get("epistemic_status") != "[O]":
        errors.append(
            f"screen_mass_cassini.json epistemic_status={screen_mass.get('epistemic_status')!r} != '[O]'"
        )
    if screen_mass.get("lambda_and_M_fixed_in_corpus") is not False:
        errors.append("screen_mass_cassini.json lambda_and_M_fixed_in_corpus must be false")
    anchor_a0 = float(screen_mass.get("anchor_a0_m_s2", 0.0))
    if not _close(anchor_a0, 1.163e-10, abs_tol=1e-18):
        errors.append(f"screen_mass_cassini.json anchor_a0_m_s2={anchor_a0} != 1.163e-10")
    if _close(anchor_a0, float(second_field.get("a0", 0.0)), rel_tol=1e-4, abs_tol=1e-15):
        errors.append("screen_mass_cassini.json anchor_a0_m_s2 unexpectedly equals SECOND_FIELD_GATES a0")

    sf = screen_mass.get("suppression_factors", {})
    if not _close(float(sf.get("repaired_disformal_coupling_S", 0.0)), 1.0):
        errors.append("screen_mass_cassini.json repaired_disformal_coupling_S != 1.0")

    rows = screen_mass.get("suppressed_Q2_and_residuals", [])
    by_ge = {round(float(r["g_e_m_s2"]) * 1e10, 2): r for r in rows if isinstance(r, dict) and "g_e_m_s2" in r}
    exp_sm = {
        1.9: (1.91e-26, 5.366666666666666, 9.722222222222221),
        2.4: (2.01e-26, 5.7, 10.277777777777779),
    }
    for ge_10, (q2_u, sig14, sig26) in exp_sm.items():
        r = by_ge.get(ge_10)
        if r is None:
            errors.append(f"screen_mass_cassini.json missing g_e={ge_10}e-10 row")
            continue
        if not _close(float(r["Q2_unscreened_s_minus_2"]), q2_u, abs_tol=1e-39):
            errors.append(f"screen_mass_cassini.json g_e={ge_10}e-10 Q2={r['Q2_unscreened_s_minus_2']} != {q2_u}")
        if not _close(float(r["unscreened_S_eq_1_sigma_2014"]), sig14):
            errors.append(
                f"screen_mass_cassini.json g_e={ge_10}e-10 sigma_2014={r['unscreened_S_eq_1_sigma_2014']} != {sig14}"
            )
        if not _close(float(r["unscreened_S_eq_1_sigma_2026"]), sig26):
            errors.append(
                f"screen_mass_cassini.json g_e={ge_10}e-10 sigma_2026={r['unscreened_S_eq_1_sigma_2026']} != {sig26}"
            )

    # 3. Historical derived-a0 (1.042e-10 -> Q2 = 16.7 / 17.2e-27, +8.7 sigma) in CASSINI_EFE_QUADRUPOLE_2026-09-27.md
    for token in ("1.042", "16.7", "17.2", "+8.7", "GALAXY_LAW_SCOPE_2026-11-21.md"):
        if token not in cassini_2026_09_27_md:
            errors.append(
                f"CASSINI_EFE_QUADRUPOLE_2026-09-27.md missing expected provenance token {token!r}"
            )

    return errors


def check_a0_sample_separation(
    a0_dc: dict[str, Any],
    param_ledger: dict[str, Any],
    sparc_summary: dict[str, Any],
) -> list[str]:
    """Finding 2: Distinct SPARC sample definitions (175 / 3,391 vs 171 / 3,375 vs 78 / 1,406)."""
    errors: list[str] = []

    counts = a0_dc.get("provenance", {}).get("counts", {})
    if counts.get("flow_H0_73") != 97 or counts.get("non_flow") != 78:
        errors.append(f"A0_DISTANCE_CORRECTED counts={counts!r} != {{flow_H0_73: 97, non_flow: 78}}")

    treatments = a0_dc.get("treatments", {})
    t1 = treatments.get("T1_baseline_175", {})
    if t1.get("n_galaxies") != 175 or t1.get("n_points") != 3391:
        errors.append(
            f"A0_DISTANCE_CORRECTED T1 sample=({t1.get('n_galaxies')}, {t1.get('n_points')}) != (175, 3391)"
        )
    if not _close(float(t1.get("a0_best", 0.0)), 1.1606685226e-10, rel_tol=1e-9, abs_tol=1e-20):
        errors.append(f"A0_DISTANCE_CORRECTED T1 a0_best={t1.get('a0_best')} != 1.1606685226e-10")
    ci95 = t1.get("bootstrap_95", [0.0, 0.0])
    if len(ci95) != 2 or not (
        _close(float(ci95[0]), 0.9724622e-10, rel_tol=1e-6, abs_tol=1e-17)
        and _close(float(ci95[1]), 1.2949643e-10, rel_tol=1e-6, abs_tol=1e-17)
    ):
        errors.append(f"A0_DISTANCE_CORRECTED T1 bootstrap_95={ci95!r} != [0.9724622e-10, 1.2949643e-10]")

    t3 = treatments.get("T3_nonflow_only", {})
    if t3.get("n_galaxies") != 78 or t3.get("n_points") != 1406:
        errors.append(
            f"A0_DISTANCE_CORRECTED T3 sample=({t3.get('n_galaxies')}, {t3.get('n_points')}) != (78, 1406)"
        )
    if not _close(float(t3.get("a0_best", 0.0)), 1.1630564344814754e-10, rel_tol=1e-9, abs_tol=1e-20):
        errors.append(f"A0_DISTANCE_CORRECTED T3 a0_best={t3.get('a0_best')} != 1.1630564345e-10")

    # SPARC_175_summary.json also covers the full 175-galaxy / 3,391-point sample
    if sparc_summary.get("n_galaxies") != 175 or sparc_summary.get("n_points") != 3391:
        errors.append(
            f"SPARC_175_summary.json sample=({sparc_summary.get('n_galaxies')}, {sparc_summary.get('n_points')}) != (175, 3391)"
        )

    # PARAMETER_LEDGER.json uses the matched 171-galaxy / 3,375-point subset
    for tier_key in ("tier0_GOD", "tier0_MOND", "tier1_GOD", "tier1_MOND", "tier1_NFW"):
        block = param_ledger.get(tier_key, {})
        if block.get("total_points") != 3375:
            errors.append(f"PARAMETER_LEDGER.json {tier_key}.total_points={block.get('total_points')} != 3375")

    # 171 galaxies confirmed via 716 NFW params - 374 shared baryon/distance nuisances = 342 = 2 * 171
    p_god = param_ledger.get("tier1_GOD", {}).get("total_free_params")
    p_nfw = param_ledger.get("tier1_NFW", {}).get("total_free_params")
    if p_god != 374 or p_nfw != 716 or (p_nfw - p_god) != 2 * 171:
        errors.append(
            f"PARAMETER_LEDGER.json parameter counts (tier1_GOD={p_god}, tier1_NFW={p_nfw}) do not match 171-galaxy subset"
        )

    med_checks = [
        ("tier0_GOD", 11.077217800789212, 11.08),
        ("tier0_MOND", 9.934842514972893, 9.93),
        ("tier1_GOD", 3.360067142081648, 3.36),
        ("tier1_MOND", 3.4115597992754125, 3.41),
    ]
    for key, exact_val, rounded_2dp in med_checks:
        got = float(param_ledger.get(key, {}).get("median_reduced_chi2", float("nan")))
        if not _close(got, exact_val, rel_tol=1e-12) or round(got, 2) != rounded_2dp:
            errors.append(
                f"PARAMETER_LEDGER.json {key}.median_reduced_chi2={got} != {exact_val} (2dp {rounded_2dp})"
            )

    if t1.get("n_points") == param_ledger.get("tier0_GOD", {}).get("total_points"):
        errors.append("Sample separation violated: T1 n_points equals PARAMETER_LEDGER total_points")

    return errors


def check_nu6_proxy_scopes(
    oort_md: str,
    oort_json: dict[str, Any],
    wb_md: str,
    wb_json: dict[str, Any],
    dwarf_md: str,
    dwarf_json: dict[str, Any],
) -> list[str]:
    """Finding 3: nu6 files state explicit proxy scopes and decision rules."""
    errors: list[str] = []

    # 1. Oort binding proxy
    for phrase in (
        "Survival of the real long-period-comet catalog is not claimed",
        "this proxy is not VNT's simulation",
        "PREREG_NU6_OORT_2026-10-16.md",
    ):
        if phrase not in oort_md:
            errors.append(f"NU6_OORT_2026-10-16.md missing proxy-scope statement: {phrase!r}")
    oort_fields = oort_json.get("fields", [])
    if len(oort_fields) != 2:
        errors.append(f"NU6_OORT_BINDING.json expected 2 external-field rows, got {len(oort_fields)}")
    else:
        if not _close(float(oort_fields[0]["inv_a_au"]), 1.7959640889925608e-6, rel_tol=1e-9):
            errors.append(f"NU6_OORT_BINDING.json g_e=1.9e-10 inv_a_au={oort_fields[0]['inv_a_au']}")
        if not _close(float(oort_fields[1]["inv_a_au"]), 8.330544028100316e-7, rel_tol=1e-9):
            errors.append(f"NU6_OORT_BINDING.json g_e=2.32e-10 inv_a_au={oort_fields[1]['inv_a_au']}")
        for row in oort_fields:
            if row.get("verdict") != "preserves the peak in this proxy":
                errors.append(f"NU6_OORT_BINDING.json verdict={row.get('verdict')!r}")
            if row.get("outward_r_kau") != []:
                errors.append(f"NU6_OORT_BINDING.json outward_r_kau={row.get('outward_r_kau')!r} != []")

    # 2. Wide-binary check (clean C3 cut vs loose cut shared with Newton)
    for phrase in (
        "El-Badry+2021 sample under the Amendment C cuts",
        "not a new Gaia DR4 pre-registration",
        "excluded_C3",
        "C3 excludes only when both cuts have calibrated",
        "The loose failure is shared with the Newtonian control",
    ):
        if phrase not in wb_md:
            errors.append(f"NU6_WIDE_BINARY_2026-10-16.md missing proxy-scope statement: {phrase!r}")
    if wb_json.get("newton_control_informative") is not True:
        errors.append("NU6_WIDE_BINARY.json newton_control_informative is not true")
    if wb_json.get("nu6", {}).get("excluded_C3") is not False:
        errors.append("NU6_WIDE_BINARY.json nu6.excluded_C3 is not false")
    clean_chi2_n = float(wb_json.get("cuts", {}).get("clean", {}).get("chi2", {}).get("N", 0.0))
    clean_cal_nu6 = float(
        wb_json.get("nu6", {}).get("calibration", {}).get("clean", {}).get("chi2_calibrated", 0.0)
    )
    loose_chi2_n = float(wb_json.get("cuts", {}).get("loose", {}).get("chi2", {}).get("N", 0.0))
    loose_chi2_nu6 = float(wb_json.get("cuts", {}).get("loose", {}).get("chi2", {}).get("nu6", 0.0))
    if not _close(clean_chi2_n, 7.860699272229938, rel_tol=1e-9):
        errors.append(f"NU6_WIDE_BINARY.json clean Newton chi2={clean_chi2_n}")
    if not _close(clean_cal_nu6, 7.138164609504082, rel_tol=1e-9):
        errors.append(f"NU6_WIDE_BINARY.json clean calibrated nu6 chi2={clean_cal_nu6}")
    if not (_close(loose_chi2_n, 72.02817092063081, rel_tol=1e-9) and _close(loose_chi2_nu6, 71.41512263918686, rel_tol=1e-9)):
        errors.append(f"NU6_WIDE_BINARY.json loose chi2 mismatch (N={loose_chi2_n}, nu6={loose_chi2_nu6})")

    # 3. Dwarf M/L estimator (Wolf / McGaugh estimator vs full Jeans model; inconclusive under BLK-39)
    for phrase in (
        "Wolf / McGaugh line-of-sight estimator on the Local Volume Database rows, not a Jeans model of each dwarf",
        "Inconclusive.",
        "The BLK-39 rule passes only if all four are ≤ 3 and fails only if all four are ≥ 5.",
    ):
        if phrase not in dwarf_md:
            errors.append(f"NU6_DWARF_ML_2026-10-16.md missing proxy-scope statement: {phrase!r}")
    if dwarf_json.get("verdict") != "inconclusive":
        errors.append(f"NU6_DWARF_ML.json verdict={dwarf_json.get('verdict')!r} != 'inconclusive'")
    d_rows = {r["name"]: float(r["ML_nu6_1sig_low"]) for r in dwarf_json.get("rows", [])}
    exp_dwarfs = {
        "Crater II": 1.8510296575978067,
        "Carina": 2.2093221236405127,
        "Leo II": 6.557837363088462,
        "Sculptor": 3.255547872729292,
    }
    for dname, dval in exp_dwarfs.items():
        if dname not in d_rows or not _close(d_rows[dname], dval, rel_tol=1e-9):
            errors.append(f"NU6_DWARF_ML.json {dname} ML_nu6_1sig_low={d_rows.get(dname)} != {dval}")

    return errors


def check_screened_c_and_scope(
    screened_c_md: str,
    screened_c_json: dict[str, Any],
    galaxy_scope_md: str,
    outside_galaxies_md: str,
    readme_md: str,
    current_state_md: str,
    audit_md: str | None,
) -> list[str]:
    """Finding 4 & governing scope alignment across surfaces."""
    errors: list[str] = []

    for phrase in (
        "GALAXY_LAW_SCOPE_2026-11-21.md",
        "OUTSIDE_GALAXIES.md",
        "E-16",
        "`C = 0` stays the failed pre-registered case `[X]`",
        "One-field `χ` is still impossible",
        "0.579125",
    ):
        if phrase not in screened_c_md:
            errors.append(f"SCREENED_C_WINDOW_2026-10-16.md missing expected text: {phrase!r}")

    tier = screened_c_json.get("tier", {})
    if not str(tier.get("C_eq_0", "")).startswith("[X]"):
        errors.append(f"SCREENED_C_SOLUTIONS.json tier.C_eq_0={tier.get('C_eq_0')!r} must start with '[X]'")
    if not str(tier.get("C_oort_peak", "")).startswith("[O]"):
        errors.append(
            f"SCREENED_C_SOLUTIONS.json tier.C_oort_peak={tier.get('C_oort_peak')!r} must start with '[O]'"
        )

    fields = screened_c_json.get("fields", [])
    ge19 = next((f for f in fields if _close(float(f.get("g_e_m_s2", 0.0)), 1.9e-10)), None)
    if ge19 is None:
        errors.append("SCREENED_C_SOLUTIONS.json missing g_e=1.9e-10 entry")
    else:
        c_peak = float(ge19.get("C_oort_peak", {}).get("C", 0.0))
        if not _close(c_peak, 0.579124707982253, rel_tol=1e-12) or round(c_peak, 6) != 0.579125:
            errors.append(f"SCREENED_C_SOLUTIONS.json C_oort_peak.C={c_peak} != 0.579124707982253")
        if ge19.get("C_zero", {}).get("sign_change_outward") is not True:
            errors.append("SCREENED_C_SOLUTIONS.json C_zero.sign_change_outward must be true")

    for phrase in ("R.W. Yett", "2026-11-21", "scored on galaxy catalogs", "withdrawn"):
        if phrase not in galaxy_scope_md:
            errors.append(f"GALAXY_LAW_SCOPE_2026-11-21.md missing {phrase!r}")

    for phrase in ("GALAXY_LAW_SCOPE_2026-11-21.md", "screen_mass_cassini.json", "ordinary Newtonian gravity and GR"):
        if phrase not in outside_galaxies_md:
            errors.append(f"OUTSIDE_GALAXIES.md missing {phrase!r}")

    for phrase in (
        "GALAXY_LAW_SCOPE_2026-11-21.md",
        "175 galaxies / 3,391 points",
        "171 galaxies / 3,375 points",
        "A0_DISTANCE_CORRECTED_2026-09-16.json",
        "PARAMETER_LEDGER.json",
    ):
        if phrase not in readme_md:
            errors.append(f"README.md missing provenance citation {phrase!r}")

    for phrase in (
        "GALAXY_LAW_SCOPE_2026-11-21.md",
        "Erratum E-16",
        "A0_DISTANCE_CORRECTED_2026-09-16.json",
        "PARAMETER_LEDGER.json",
        "SCREENED_C_WINDOW_2026-10-16.md",
    ):
        if phrase not in current_state_md:
            errors.append(f"CURRENT_STATE_READ_THIS_FIRST.md missing provenance citation {phrase!r}")

    if audit_md is None:
        errors.append(f"Missing audit document: {AUDIT_DOC.relative_to(ROOT)}")
    else:
        required_audit_tokens = (
            "SECOND_FIELD_GATES.json",
            "1.9017920212899443e-26",
            "9.67662234049969",
            "5.339306737633147",
            "2.0008788928811452e-26",
            "10.227104960450806",
            "5.669596309603817",
            "screen_mass_cassini.json",
            "CASSINI_EFE_QUADRUPOLE_2026-09-27.md",
            "A0_DISTANCE_CORRECTED_2026-09-16.json",
            "1.1606685226",
            "PARAMETER_LEDGER.json",
            "3,391",
            "3,375",
            "NU6_OORT_2026-10-16.md",
            "NU6_WIDE_BINARY_2026-10-16.md",
            "NU6_DWARF_ML_2026-10-16.md",
            "SCREENED_C_WINDOW_2026-10-16.md",
            "0.579125",
            "GALAXY_LAW_SCOPE_2026-11-21.md",
            "E-16",
            "R.W. Yett",
        )
        for tok in required_audit_tokens:
            if tok not in audit_md:
                errors.append(f"{AUDIT_DOC.name} missing required reconciliation token {tok!r}")

    return errors


def _load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8"))


def _load_corpus_bundle() -> dict[str, Any]:
    return {
        "second_field": _load_json(GAL / "SECOND_FIELD_GATES.json"),
        "screen_mass": _load_json(GAL / "screen_mass_cassini.json"),
        "cassini_md": (GAL / "CASSINI_EFE_QUADRUPOLE_2026-09-27.md").read_text(encoding="utf-8"),
        "a0_dc": _load_json(GAL / "A0_DISTANCE_CORRECTED_2026-09-16.json"),
        "param_ledger": _load_json(GAL / "PARAMETER_LEDGER.json"),
        "sparc_summary": _load_json(GAL / "SPARC_175_summary.json"),
        "oort_md": (GAL / "NU6_OORT_2026-10-16.md").read_text(encoding="utf-8"),
        "oort_json": _load_json(GAL / "NU6_OORT_BINDING.json"),
        "wb_md": (GAL / "NU6_WIDE_BINARY_2026-10-16.md").read_text(encoding="utf-8"),
        "wb_json": _load_json(GAL / "NU6_WIDE_BINARY.json"),
        "dwarf_md": (GAL / "NU6_DWARF_ML_2026-10-16.md").read_text(encoding="utf-8"),
        "dwarf_json": _load_json(GAL / "NU6_DWARF_ML.json"),
        "screened_c_md": (GAL / "SCREENED_C_WINDOW_2026-10-16.md").read_text(encoding="utf-8"),
        "screened_c_json": _load_json(GAL / "SCREENED_C_SOLUTIONS.json"),
        "galaxy_scope_md": (GAL / "GALAXY_LAW_SCOPE_2026-11-21.md").read_text(encoding="utf-8"),
        "outside_galaxies_md": (ROOT / "OUTSIDE_GALAXIES.md").read_text(encoding="utf-8"),
        "readme_md": (ROOT / "README.md").read_text(encoding="utf-8"),
        "current_state_md": (ROOT / "CURRENT_STATE_READ_THIS_FIRST.md").read_text(encoding="utf-8"),
        "audit_md": AUDIT_DOC.read_text(encoding="utf-8") if AUDIT_DOC.exists() else None,
    }


def evaluate_bundle(b: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    errors.extend(check_cassini_provenance(b["second_field"], b["screen_mass"], b["cassini_md"]))
    errors.extend(check_a0_sample_separation(b["a0_dc"], b["param_ledger"], b["sparc_summary"]))
    errors.extend(
        check_nu6_proxy_scopes(
            b["oort_md"],
            b["oort_json"],
            b["wb_md"],
            b["wb_json"],
            b["dwarf_md"],
            b["dwarf_json"],
        )
    )
    errors.extend(
        check_screened_c_and_scope(
            b["screened_c_md"],
            b["screened_c_json"],
            b["galaxy_scope_md"],
            b["outside_galaxies_md"],
            b["readme_md"],
            b["current_state_md"],
            b["audit_md"],
        )
    )
    return errors


def self_test() -> int:
    """Verify both live pass and fail-closed detection across synthetic sabotages."""
    base = _load_corpus_bundle()
    live_errors = evaluate_bundle(base)
    if live_errors:
        print("SELF-TEST FAIL: live corpus bundle failed baseline check:", file=sys.stderr)
        for err in live_errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    sabotages: list[tuple[str, Any]] = [
        (
            "perturb SECOND_FIELD_GATES Q2 at g_e=1.9e-10",
            lambda d: d["second_field"]["ge"]["1.9e-10"].__setitem__("Q2", 1.70e-26),
        ),
        (
            "merge screen_mass_cassini anchor_a0 into SECOND_FIELD_GATES a0",
            lambda d: d["screen_mass"].__setitem__("anchor_a0_m_s2", 1.1607e-10),
        ),
        (
            "conflate PARAMETER_LEDGER 3,375 subset with 3,391 full sample",
            lambda d: d["param_ledger"]["tier0_GOD"].__setitem__("total_points", 3391),
        ),
        (
            "strip Oort proxy disclaimer from NU6_OORT_2026-10-16.md",
            lambda d: d.__setitem__(
                "oort_md",
                d["oort_md"].replace("Survival of the real long-period-comet catalog is not claimed", "claimed"),
            ),
        ),
        (
            "flip NU6_WIDE_BINARY excluded_C3 to True",
            lambda d: d["wb_json"]["nu6"].__setitem__("excluded_C3", True),
        ),
        (
            "upgrade NU6_DWARF_ML verdict from inconclusive to pass",
            lambda d: d["dwarf_json"].__setitem__("verdict", "pass"),
        ),
        (
            "promote SCREENED_C_SOLUTIONS C_oort_peak from [O] to [D]",
            lambda d: d["screened_c_json"]["tier"].__setitem__("C_oort_peak", "[D] derived"),
        ),
        (
            "remove Erratum E-16 scope notice from SCREENED_C_WINDOW_2026-10-16.md",
            lambda d: d.__setitem__("screened_c_md", d["screened_c_md"].replace("E-16", "NONE")),
        ),
    ]

    fails = 0
    for name, mutate in sabotages:
        clone = copy.deepcopy(base)
        mutate(clone)
        errs = evaluate_bundle(clone)
        if not errs:
            print(f"SELF-TEST FAIL: sabotage {name!r} was not caught", file=sys.stderr)
            fails += 1

    if fails:
        return 1

    print(
        f"verify_primary_source_provenance_183 self-test: PASS "
        f"(baseline clean + {len(sabotages)}/{len(sabotages)} sabotages caught)"
    )
    return 0


def run_check() -> int:
    bundle = _load_corpus_bundle()
    errors = evaluate_bundle(bundle)
    sf = bundle["second_field"]
    t1 = bundle["a0_dc"]["treatments"]["T1_baseline_175"]
    pl = bundle["param_ledger"]
    sc = next(f for f in bundle["screened_c_json"]["fields"] if _close(float(f["g_e_m_s2"]), 1.9e-10))

    print("PRIMARY SOURCE PROVENANCE AUDIT (#183)")
    print("-" * 38)
    print(
        f"Cassini SECOND_FIELD_GATES (a0={sf['a0']:.4e}): "
        f"g_e=1.9e-10 Q2={sf['ge']['1.9e-10']['Q2']:.16e} "
        f"({sf['ge']['1.9e-10']['sigma_2026']:.6f}s / {sf['ge']['1.9e-10']['sigma_older_3pm3']:.6f}s); "
        f"g_e=2.4e-10 Q2={sf['ge']['2.4e-10']['Q2']:.16e} "
        f"({sf['ge']['2.4e-10']['sigma_2026']:.6f}s / {sf['ge']['2.4e-10']['sigma_older_3pm3']:.6f}s)"
    )
    print(
        f"SPARC T1 calibration: {t1['n_galaxies']} galaxies / {t1['n_points']} points, "
        f"a0={t1['a0_best']:.10e}, 95% CI=[{t1['bootstrap_95'][0]:.7e}, {t1['bootstrap_95'][1]:.7e}]"
    )
    print(
        f"PARAMETER_LEDGER matched subset: 171 galaxies / {pl['tier0_GOD']['total_points']} points, "
        f"Tier 0 GOD={pl['tier0_GOD']['median_reduced_chi2']:.2f} vs MOND={pl['tier0_MOND']['median_reduced_chi2']:.2f}; "
        f"Tier 1 GOD={pl['tier1_GOD']['median_reduced_chi2']:.2f} vs MOND={pl['tier1_MOND']['median_reduced_chi2']:.2f}"
    )
    print(
        f"nu6 proxies: Oort peak-proxy |Delta(1/a)|=1.796e-6/8.331e-7 au^-1; "
        f"Wide-binary excluded_C3={bundle['wb_json']['nu6']['excluded_C3']}; "
        f"Dwarf M/L verdict={bundle['dwarf_json']['verdict']}"
    )
    print(
        f"Screened C window: C=0 -> {bundle['screened_c_json']['tier']['C_eq_0']}; "
        f"C_oort_peak={sc['C_oort_peak']['C']:.6f} -> {bundle['screened_c_json']['tier']['C_oort_peak']} "
        f"(withdrawn as a gate on mu_std per Erratum E-16)"
    )
    if errors:
        print(f"\nFAIL: {len(errors)} provenance mismatch(es) detected:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("STATUS: PASS (0 provenance mismatches)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify primary-source provenance for Issue #183")
    ap.add_argument("--check", action="store_true", help="Verify live corpus provenance and exit 1 on mismatch")
    ap.add_argument("--self-test", action="store_true", help="Run baseline check plus sabotage unit tests")
    args = ap.parse_args()

    if args.self_test:
        return self_test()
    return run_check()


if __name__ == "__main__":
    raise SystemExit(main())
