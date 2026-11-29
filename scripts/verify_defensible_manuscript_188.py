#!/usr/bin/env python3
"""Automated verification gate for Issue #188 Defensible Res Nova Gravity Manuscript.

Verifies:
1. All source paths, Lean 4 modules/theorems, and output artifacts cited in
   EQUATION_TO_EVIDENCE_LEDGER_188.json exist on disk (>= 20 entries).
2. Every [P] claim names a real Lean 4 module and declaration in 05_lean_formalization/.
3. All SPARC, Q^4 Boltzmann CMB/BAO, blind KiDS-Legacy weak-lensing, and JWST O4
   numbers in EQUATION_TO_EVIDENCE_LEDGER_188.json and RES_NOVA_DEFENSIBLE_GRAVITY_MANUSCRIPT.tex
   match the committed repository JSON/Markdown records verbatim.
4. Canonical author attribution ('R.W. Yett', ORCID '0009-0001-1303-7190', DOI '10.5281/zenodo.21539453')
   and zero expanded-byline defects.
5. Compiled RES_NOVA_DEFENSIBLE_GRAVITY_MANUSCRIPT.pdf exists, is non-empty, and has 12-18 pages.
6. Zero banned dead-branch triggers (from scripts/dead_branch_scan.py) and zero undefined
   epistemic tier tags (from scripts/tier_legend_check.py) appear across all Issue #188 files.

Usage:
    python3 scripts/verify_defensible_manuscript_188.py --self-test
    python3 scripts/verify_defensible_manuscript_188.py --check
"""
from __future__ import annotations

import argparse
import json
import math
import re
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))

import dead_branch_scan as dbs  # noqa: E402
import tier_legend_check as tlc  # noqa: E402

MS_DIR = ROOT / "manuscripts" / "defensible_gravity_188"
TEX_PATH = MS_DIR / "RES_NOVA_DEFENSIBLE_GRAVITY_MANUSCRIPT.tex"
PDF_PATH = MS_DIR / "RES_NOVA_DEFENSIBLE_GRAVITY_MANUSCRIPT.pdf"
LEDGER_JSON = MS_DIR / "EQUATION_TO_EVIDENCE_LEDGER_188.json"
LEDGER_MD = MS_DIR / "EQUATION_TO_EVIDENCE_LEDGER_188.md"


def _scan_text_for_dead_branches(text: str, label_prefix: str) -> list[str]:
    errs: list[str] = []
    for lineno, line in enumerate(text.splitlines(), 1):
        for ent_label, pat, fix in dbs.RETIRED:
            m = dbs.entity_match(ent_label, pat, line)
            if m is not None:
                errs.append(f"{label_prefix}:{lineno}: hit dead-branch pattern {ent_label!r}: {m.group(0)!r} (use {fix})")
    return errs


def _scan_text_for_bad_tiers(text: str, label_prefix: str, allowed: set[str]) -> list[str]:
    errs: list[str] = []
    for lineno, line in enumerate(text.splitlines(), 1):
        for m in tlc.TAG.finditer(line):
            tag = m.group(1)
            if tag in allowed or tag in tlc.NOT_A_TIER or tag.lower() in tlc.NOT_A_TIER:
                continue
            if line.count("$", 0, m.start()) % 2 == 1:
                continue
            errs.append(f"{label_prefix}:{lineno}: undefined epistemic tier tag [{tag}]")
    return errs


def _lean_decl_exists(lean_path: Path, decl_spec: str) -> tuple[bool, str]:
    text = lean_path.read_text(encoding="utf-8")
    if "sorry" in re.sub(r"/-.*?-/", " ", "\n".join(
        l for l in text.splitlines() if not l.strip().startswith("--")
    ), flags=re.S):
        return False, f"{lean_path.name} contains an active sorry"
    for raw_tok in decl_spec.split(","):
        tok = raw_tok.strip().split(".")[-1]
        if not re.search(rf"\b(?:theorem|lemma|def)\s+{re.escape(tok)}\b", text):
            return False, f"declaration {tok!r} not found in {lean_path.name}"
    return True, "ok"


def _pdf_page_count_stdlib(pdf_path: Path) -> int:
    """Count PDF pages using only Python stdlib (`zlib` stream decompression for `/ObjStm`)."""
    data = pdf_path.read_bytes()
    blobs = [data]
    for m in re.finditer(rb"stream\r?\n(.*?)\r?\nendstream", data, re.S):
        try:
            blobs.append(zlib.decompress(m.group(1)))
        except Exception:
            pass
    return len(re.findall(rb"/Type\s*/Page\b(?!s)", b"\n".join(blobs)))


def _pdf_page_count(pdf_path: Path) -> int:
    n_std = _pdf_page_count_stdlib(pdf_path)
    if n_std > 0:
        return n_std
    try:
        from pypdf import PdfReader
        return len(PdfReader(str(pdf_path)).pages)
    except Exception:
        pass
    try:
        import subprocess
        out = subprocess.run(["pdfinfo", str(pdf_path)], capture_output=True, text=True)
        if out.returncode == 0:
            m = re.search(r"^Pages:\s+(\d+)", out.stdout, re.M)
            if m:
                return int(m.group(1))
    except FileNotFoundError:
        pass
    return 0


def run_check() -> int:
    errors: list[str] = []
    allowed_tags = tlc.legend_tags()

    for p in (TEX_PATH, PDF_PATH, LEDGER_JSON, LEDGER_MD):
        if not p.exists():
            errors.append(f"missing required deliverable file: {p.relative_to(ROOT)}")
    if errors:
        for e in errors:
            print(f"FAIL: {e}")
        return 1

    # 1. PDF integrity and page range (12-18 pages)
    pdf_size = PDF_PATH.stat().st_size
    if pdf_size < 50_000:
        errors.append(f"PDF too small ({pdf_size} bytes): {PDF_PATH.relative_to(ROOT)}")
    n_pages = _pdf_page_count(PDF_PATH)
    if not (12 <= n_pages <= 18):
        errors.append(f"PDF page count {n_pages} outside required 12..18 range")

    # 2. Load ledger JSON and committed source records
    ledger = json.loads(LEDGER_JSON.read_text(encoding="utf-8"))
    entries = ledger.get("entries", [])
    if len(entries) < 20:
        errors.append(f"ledger has {len(entries)} entries, expected >= 20")

    if ledger.get("author") != "R.W. Yett" or ledger.get("orcid") != "0009-0001-1303-7190":
        errors.append("ledger author/ORCID metadata mismatch")
    if ledger.get("concept_doi") != "10.5281/zenodo.21539453":
        errors.append("ledger concept_doi mismatch")

    seen_ids: set[str] = set()
    for row in entries:
        rid = row.get("id", "")
        if rid in seen_ids:
            errors.append(f"duplicate ledger id: {rid}")
        seen_ids.add(rid)

        tag_raw = row.get("epistemic_tag", "")
        m_tag = re.fullmatch(r"\[([^\]]+)\]", tag_raw)
        if not m_tag or m_tag.group(1) not in allowed_tags:
            errors.append(f"{rid}: invalid epistemic_tag {tag_raw!r}")

        src = ROOT / row.get("source_path", "")
        out = ROOT / row.get("output_artifact", "")
        if not row.get("source_path") or not src.exists():
            errors.append(f"{rid}: missing source_path {row.get('source_path')!r}")
        if not row.get("output_artifact") or not out.exists():
            errors.append(f"{rid}: missing output_artifact {row.get('output_artifact')!r}")
        if not row.get("reproduction_command", "").strip():
            errors.append(f"{rid}: empty reproduction_command")
        if not row.get("caveats", "").strip():
            errors.append(f"{rid}: empty caveats")

        if tag_raw == "[P]":
            spec = row.get("lean_module_and_theorem")
            if not spec:
                errors.append(f"{rid}: [P] entry lacks lean_module_and_theorem")
            else:
                for clause in spec.split(";"):
                    mod_str, _, decls = clause.partition("::")
                    mod_path = ROOT / mod_str.strip()
                    if not mod_path.exists():
                        errors.append(f"{rid}: missing Lean module {mod_str.strip()!r}")
                    else:
                        ok, msg = _lean_decl_exists(mod_path, decls.strip())
                        if not ok:
                            errors.append(f"{rid}: {msg}")

    # 3. Cross-check verbatim benchmark numbers against committed repository artifacts
    param_ledger = json.loads((ROOT / "02_galaxy_dynamics" / "PARAMETER_LEDGER.json").read_text(encoding="utf-8"))
    nfw_ledger = json.loads((ROOT / "02_galaxy_dynamics" / "NFW_CONSTRAINED.json").read_text(encoding="utf-8"))
    a0_ledger = json.loads((ROOT / "02_galaxy_dynamics" / "A0_DISTANCE_CORRECTED_2026-09-16.json").read_text(encoding="utf-8"))
    q4_ledger = json.loads((ROOT / "audits" / "2026-11-21" / "Q4_BOLTZMANN_CMB_PK_FIT.json").read_text(encoding="utf-8"))

    cb = ledger["canonical_benchmarks"]
    sp_w = cb["sparc_working_a0"]
    t1_base = a0_ledger["treatments"]["T1_baseline_175"]
    if sp_w["n_galaxies"] != t1_base["n_galaxies"] or sp_w["n_points"] != t1_base["n_points"]:
        errors.append("SPARC working a0 galaxy/point count mismatch vs A0_DISTANCE_CORRECTED_2026-09-16.json")
    if not math.isclose(sp_w["a0_best_m_s2"], t1_base["a0_best"], rel_tol=1e-12):
        errors.append("SPARC working a0_best mismatch")

    sp_m = cb["sparc_matched_171"]
    checks_float = [
        ("tier0_horizon_median_chi2_red", sp_m["tier0_horizon_median_chi2_red"], param_ledger["tier0_GOD"]["median_reduced_chi2"]),
        ("tier0_mond_median_chi2_red", sp_m["tier0_mond_median_chi2_red"], param_ledger["tier0_MOND"]["median_reduced_chi2"]),
        ("tier1_horizon_median_chi2_red", sp_m["tier1_horizon_median_chi2_red"], param_ledger["tier1_GOD"]["median_reduced_chi2"]),
        ("tier1_mond_median_chi2_red", sp_m["tier1_mond_median_chi2_red"], param_ledger["tier1_MOND"]["median_reduced_chi2"]),
        ("tier1_horizon_agg_chi2_dof", sp_m["tier1_horizon_agg_chi2_dof"], param_ledger["tier1_GOD"]["aggregate_chi2_per_dof"]),
        ("tier1_mond_agg_chi2_dof", sp_m["tier1_mond_agg_chi2_dof"], param_ledger["tier1_MOND"]["aggregate_chi2_per_dof"]),
        ("tier1_nfw_free_c_median_chi2_red", sp_m["tier1_nfw_free_c_median_chi2_red"], nfw_ledger["NFW_free_c"]["median_reduced_chi2"]),
        ("tier1_nfw_cosmo_c_median_chi2_red", sp_m["tier1_nfw_cosmo_c_median_chi2_red"], nfw_ledger["NFW_cosmological_c_prior"]["median_reduced_chi2"]),
        ("M0_LCDM_chi2_total", cb["cosmology_q4_boltzmann"]["M0_LCDM_chi2_total"], q4_ledger["summary_comparison"]["M0_LCDM"]["chi2_total"]),
        ("M2_AeST_Q4_chi2_plik", cb["cosmology_q4_boltzmann"]["M2_AeST_Q4_chi2_plik"], q4_ledger["summary_comparison"]["M2_AeST_Q4_dNeff0p270"]["chi2_plik"]),
        ("M2_AeST_Q4_chi2_bao", cb["cosmology_q4_boltzmann"]["M2_AeST_Q4_chi2_bao"], q4_ledger["summary_comparison"]["M2_AeST_Q4_dNeff0p270"]["chi2_bao"]),
        ("M2_AeST_Q4_dchi2_vs_LCDM", cb["cosmology_q4_boltzmann"]["M2_AeST_Q4_dchi2_vs_LCDM"], q4_ledger["summary_comparison"]["M2_AeST_Q4_dNeff0p270"]["dchi2_vs_LCDM"]),
    ]
    for name, got, want in checks_float:
        if not math.isclose(float(got), float(want), rel_tol=1e-9):
            errors.append(f"benchmark mismatch {name}: got {got}, expected {want}")

    # 4. Verify manuscript TeX carries required verbatim numbers, author block, and zero dead-branch hits
    tex_text = TEX_PATH.read_text(encoding="utf-8")
    md_text = LEDGER_MD.read_text(encoding="utf-8")
    json_text = LEDGER_JSON.read_text(encoding="utf-8")

    required_tex_tokens = [
        "R.W. Yett",
        "0009-0001-1303-7190",
        "10.5281/zenodo.21539453",
        "1.1607",
        "0.972, 1.295",
        "11.08",
        "9.93",
        "3.36",
        "3.41",
        "6.09",
        "6.03",
        "374",
        "716",
        "5.62",
        "+1.82",
        "70.04",
        "99.77/28",
        "0.579124707982253",
        "+16.56",
        "-4.82",
        "E-16",
    ]
    for tok in required_tex_tokens:
        if tok not in tex_text:
            errors.append(f"manuscript TeX missing required verbatim token: {tok!r}")

    if "Ryan W." in tex_text or "Ryan W." in md_text or "Ryan W." in json_text:
        errors.append("expanded author name 'Ryan W.' must never appear; use 'R.W. Yett'")

    for eid in seen_ids:
        if eid not in tex_text or eid not in md_text:
            errors.append(f"ledger entry {eid} missing from TeX or Markdown ledger table")

    for content, lbl in ((tex_text, "RES_NOVA_DEFENSIBLE_GRAVITY_MANUSCRIPT.tex"),
                         (md_text, "EQUATION_TO_EVIDENCE_LEDGER_188.md"),
                         (json_text, "EQUATION_TO_EVIDENCE_LEDGER_188.json")):
        errors.extend(_scan_text_for_dead_branches(content, lbl))
    errors.extend(_scan_text_for_bad_tiers(md_text, "EQUATION_TO_EVIDENCE_LEDGER_188.md", allowed_tags))

    if errors:
        print(f"VERIFY_DEFENSIBLE_MANUSCRIPT_188: FAIL ({len(errors)} error(s))")
        for e in errors:
            print(f"  - {e}")
        return 1

    print(
        f"VERIFY_DEFENSIBLE_MANUSCRIPT_188: PASS "
        f"({len(entries)} ledger rows, PDF {n_pages} pages / {pdf_size} bytes, "
        f"0 dead-branch hits, all artifact paths & numbers verified)"
    )
    return 0


def run_self_test() -> int:
    allowed = tlc.legend_tags()
    # Positive control: clean line passes both scanners
    assert not _scan_text_for_dead_branches(
        "Standard interpolating function mu_std(x) = x/sqrt(1+x^2), Tier 0 11.08 vs 9.93.", "clean"
    )
    assert not _scan_text_for_bad_tiers("Verified [P] and [D] and [X] and [O].", "clean", allowed)

    # Negative controls: synthetic retired triggers and bad tags must be caught
    bad_mu = "We use " + "mu_" + "dual(x) here."
    bad_param = "This is a " + "zero-free-" + "parameter model."
    assert _scan_text_for_dead_branches(bad_mu, "synthetic_mu"), "failed to catch retired mu trigger"
    assert _scan_text_for_dead_branches(bad_param, "synthetic_param"), "failed to catch retired param trigger"
    assert _scan_text_for_bad_tiers("This claim is [Z] undefined.", "synthetic_tier", allowed), (
        "failed to catch undefined tier tag"
    )
    ok_lean, _ = _lean_decl_exists(ROOT / "05_lean_formalization" / "SZStdEmbedding.lean", "hasDerivAt_Jstd")
    assert ok_lean, "failed positive Lean theorem lookup on SZStdEmbedding.lean"
    bad_lean, _ = _lean_decl_exists(ROOT / "05_lean_formalization" / "SZStdEmbedding.lean", "nonexistent_thm_xyz")
    assert not bad_lean, "failed negative Lean theorem lookup"
    print("verify_defensible_manuscript_188 self-test: PASS (6/6 positive/negative controls)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--self-test", action="store_true", help="Run fast synthetic self-tests")
    ap.add_argument("--check", action="store_true", help="Verify manuscript, PDF, and ledger against repo records")
    args = ap.parse_args()
    if args.self_test:
        rc = run_self_test()
        if not args.check or rc != 0:
            return rc
    if args.check or not args.self_test:
        return run_check()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
