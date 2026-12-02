# Release Checklist & Reproducibility Package

**Manuscript:** *Dual-Channel Variational Closure, Covariant Completion, and a Reproducible SPARC Benchmark* (`res_nova_manuscript.tex`; title kept for the deposit lineage, content is the μ_std galaxy law)
**Author:** R.W. Yett
**Last checked:** 2026-12-02 (this revision of the checklist; the 2026-10-09 version is in git history)
**Deposit status:** the latest deposited version is the release archive `v1.7.0`, DOI 10.5281/zenodo.23444890 (2026-10-17), concept 10.5281/zenodo.21969120. The 2026-12-02 revision of the manuscript is **not deposited yet**.
**Journal:** a Physical Review D package sits in [`SUBMISSION/`](SUBMISSION/). Its cover letter predates the 2026-11-21 scope ruling and needs the author's revision before any send. No submission record is kept in this repository.

A box is ticked only when it was re-verified on the date above, with the receipt named in the line.

---

### Phase 1: Formal kernel (Lean 4)
- [x] **The gate builds from a fresh clone.** `05_lean_formalization/verify_all_proofs.sh` covers **128 targets** (lakefile, gate, and on-disk modules agree: `check_target_inventory.py` PASS). The nightly fresh-clone workflow passed on 2026-12-02 (run 46813609023 on `a0ab7241`; run 46801255290 on `34641e74`). Issue #281, the 2026-11-30 failure, was closed after it did not reproduce.
- [x] **Axiom hygiene.** The gate confines axiom footprints to `[propext, Classical.choice, Quot.sound]` (same runs).
- [x] **No `sorry` behind a [P].** `scripts/check_claim_gate.py`: 237 [P] claims in 11 claim-bearing files, 0 errors.
- [x] **Table 2 matches the repository.** `05_lean_formalization/check_manuscript_inventory.py` PASS: 29 manuscript modules, no phantom rows. The check was repointed on 2026-12-02 from a missing `final_manuscript.tex` to `res_nova_manuscript.tex`, so it had not been guarding Table 2 before. `SovereignRegularity.lean` (removed 2026-12-01) is gone from the table.
- [x] **Physics grounding.** `scripts/grounding_audit.py --check` PASS: every module the manuscript cites has a denotation entry in `docs/grounding_ledger.yaml`.

---

### Phase 2: SPARC reproduction and parameter accounting
- [x] **Raw input data authenticated.** 175 `*_rotmod.dat` files; `sha256sum *_rotmod.dat | sha256sum` = `e78c1d6883a7843ca69a6a6f23ebad228e4a362c4861e9cd81a01c43fae9a4e7`, recomputed locally 2026-12-02. (Versions of this checklist up to 2026-10-09 printed `e76e6752…`, whose definition was never recorded; the manuscript already carries the correction.) The `d9-sparc-profile` workflow fetched and checked the tables on `main` on 2026-12-02.
- [x] **Working measurement.** a₀ = 1.1607×10⁻¹⁰ m/s² under μ_std, bootstrap 95% [0.972, 1.295]×10⁻¹⁰, 175 galaxies / 3,391 points (`02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json`, treatment T1; T2 1.098, T3 1.163, re-read 2026-12-02).
- [x] **Benchmark tables.** Tier 1 GOD: N_par = 374 (171 × 2 + 32), median $\chi^2_{\text{data}}/N_g = 3.36$; constrained NFW: 5.62 at N_par = 716. The manuscript table is generated from the result JSONs (`scripts/sparc_benchmark_tables.py`), and the gate's "sparc benchmark tables in sync" check PASS.
- [x] **No preference for a finite λ_s.** Profiled λ_s does not beat λ_s = 0 on held-out galaxies (`02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md`, #291). Stated in the manuscript as O11.
- [x] **Terminology.** χ²_data/N_g is the per-galaxy metric. No "zero free parameters" language: the theory has two irreducible inputs, the a₀ scale and the choice of μ (dead-branch scan PASS).

---

### Phase 3: Epistemic boundary
- [x] **Scope ruling applied (Erratum E-16, 2026-11-21).** μ_std with the measured a₀ is the galaxy law, scored on galaxies. Newtonian gravity and GR govern the high-acceleration regime. The Cassini quadrupole is not a gate on μ_std, a₀, or SPARC. The manuscript's abstract, §I A, §XI A, the Table II caption, the scope box, and the conclusion say so.
- [x] **No Cassini claim either way.** No live sentence says μ_std fails Cassini or clears it. The Saturn numbers appear only as out-of-domain extrapolation measurements with their files.
- [x] **Inputs tagged as inputs.** μ_std is an adopted axiom [A] (the live action does not select it; `audits/2026-12-01/constitutive-selection-and-scope-audit.md`). The anchor a₀ = cH₀/2π is a declared input [A]; its 2π is open [O]; KMS matching gives a = cH with the 2π cancelling [P] (`HorizonScale.lean`).
- [x] **Retired branch fenced.** μ_dual = x/(1+x) is falsified (2026-09-12), and its Padé, odds-ratio and Fisher routes are retired [X] (2026-11-18). The void RMOND F(𝒦) sections carry [X] banners and their [P] tags are withdrawn. The closed form for g is now the μ_std root. Dead-branch scan PASS.
- [x] **New results carried with their tiers.** Cosmology: computed with CLASS plus an AeST transfer dressing, the AeST Q⁴ sector fits Planck plik_lite with DESI DR2 BAO at Δχ² = +1.8 relative to ΛCDM [D] (undressed, χ²_plik ≈ 662); the Cosh tracker fails at equality [X]. Clusters: the hydrostatic AeST route is [X] at R₂₀₀. JWST a₀(z) is confounded. The P-OM-1 lensing test failed blind. Ω_Λ = ln 2 is consistent with the data but stays [O].
- [x] **Overclaim purge.** No "grand unified theory", "proves dark matter", "confirmed", or "all galaxies fit". The tier legend check PASS.

---

### Phase 4: Production artifacts
- [x] [`res_nova_manuscript.tex`](res_nova_manuscript.tex) and [`res_nova_manuscript.pdf`](res_nova_manuscript.pdf): rebuilt 2026-12-02 with `latexmk -pdf`, 44 pages, no undefined references or citations, no overfull boxes. The PDF in git had been built on 2026-10-18, before the 11-18 text changes.
- [x] [`publication/jewel_scope.tex`](publication/jewel_scope.tex): the in/out box, rewritten to the scope ruling.
- [x] [`reproducibility_appendix.tex`](reproducibility_appendix.tex): module count 29, gate 128 targets, D9 row added.
- [x] [`references.bib`](references.bib): BibTeX ran with 0 warnings.
- [x] [`CURRENT_STATE_READ_THIS_FIRST.md`](CURRENT_STATE_READ_THIS_FIRST.md): the live claim ledger. It wins if the PDF disagrees.
- [x] [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md): this file.
- Not rebuilt and not deliverables: the smoky-quartz variant (`res_nova_manuscript_smoky_quartz.pdf`, `build_smoky_quartz/`) still carries the pre-ruling scope box.
- Not a deliverable of this paper: `build/STATUS_AND_SCOPE.tex` is a summary sheet for an older monograph (last edited 2026-10-09) and is not part of the manuscript build.

---

### Phase 5: Release
- [ ] **New Zenodo version of concept 10.5281/zenodo.21969120.** Awaits R.W. Yett's go. The version label is chosen at deposit time. Repository tags run to `v1.9.0`; the remote has no `v1.7.0` or `v2.0.0` tag, although `CHANGELOG.md` still describes a `v2.0.0` tag.
- [ ] **Cover letter** (`SUBMISSION/COVER_LETTER_PRD.md`) revised by the author to the scope ruling, if the PRD route is taken.
