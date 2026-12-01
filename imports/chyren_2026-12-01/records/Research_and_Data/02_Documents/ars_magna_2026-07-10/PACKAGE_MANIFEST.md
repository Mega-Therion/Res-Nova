# Ars Magna — Package Manifest (July-10 Zenodo deposit)

**Every component labeled at its true maturity tier.** Tiers: **[VERIFIED]** machine-checked or reproduced-from-data · **[DERIVED]** analytic derivation + numeric check · **[MODEL]** defined model / standard definitions · **[CONJ]** conjecture / structural correspondence, not a proof.

## Root — definitions first
| File | Tier | Note |
|---|---|---|
| **`WHAT_IS_VERIFIED.md`** | **meta / gate** | **Hard claims only** — read before citing anything |
| `DEFINITIONS_AND_NOTATION.md` | **[def]** | Master glossary |
| `ledgers/CHI_CONVENTION_MAP.md` | **[def]** | Six χ families; forbidden mixes |
| `PROOEMIUM.md`, `README.md`, `HONESTY_STATEMENT.md`, `DEPOSIT_READY.md` | meta | Entry + correction log + checklist |

## figures/  (see `figures/README.md` for full captions)
| Path | Note |
|---|---|
| `figures/flagship/Figure_1_Composite.png` + RAR/residual/SPARC/CMB panels | Flagship IT / SPARC story |
| `figures/architecture/*.png` | Package map, χ families, GKSL schematic |
| `figures/quantum/*.png` | Decoherence / spearhead panels |
| `figures/accretion/fig{1,2,3}_*.png` | SMBH accretion limits |

## papers/
| File | Tier | Note |
|---|---|---|
| `Information_Tension_Flagship.pdf` (+ `_Manuscript.md`) | **[VERIFIED]** empirical | Parameter-free a₀=cH₀/2π; SPARC χ²/N=29.1 vs MOND 35.5 (2.9 marginalized), reproduced from data. "Geometrically motivated," pre-registered falsifiers. **Flagship / peer-review target.** Figures: `figures/flagship/`. Bib: `papers/references.bib`. |
| `references.bib` | **[std]** | Shared BibTeX (Rubin, Lelli/SPARC, Milgrom, Navarro, …) |
| `Information_Tension_SI.pdf` | [DERIVED] | Supplementary derivation + protocol. |
| `Sovereign_Cognition.pdf` (+ `_DRAFT.md` / `.tex`) | [DERIVED]/[MODEL] | Cognitive-leg / formal-methods paper (controlled Lindblad + verified control-term theorems). |
| `Yett_Field_Identity_Entanglement_2026.md` | **[CONJ]** | Field-identity account of entanglement; four falsifiable predictions; projection maps open. (PDF typeset pending — md is canonical; affiliation scrubbed to Arkansas.) |
| `SPEARHEAD_QUANTUM_PAPER.md` (+ `quantum_spearhead.pdf`) | [DERIVED]/[MODEL] | T₂ ≤ 2T₁ from geometric decoherence / GKSL; qubit falsifier stated. |
| `GEOMETRIC_ACCRETION_LIMITS__SECTION3_MANUSCRIPT.md` (+ `geometric_accretion_limits_FINAL.pdf`) | [DERIVED] | SMBH accretion ceiling; falsifiable; pairs with `AccretionCollar.lean`. |
| `PRD_Relativistic_Extension.tex` (+ `.pdf`) | [MODEL]/[DERIVED] | Relativistic IT field extension (lensing/structure); no contact info in author block. |

## spine/
| File | Tier | Note |
|---|---|---|
| `THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md` | mixed | Canonical honest narrative spine (not a second flagship; cross-refs flagship/SI tiers). |

## derivations/
| File | Tier |
|---|---|
| `Yett_Theory_Technical_Note_Galactic_Dynamics.md` | [DERIVED] — q_eff step corrected (`c³/a₀`) |
| `DERIVATION_CONTROL_TERM_CPTP.md` | [DERIVED] — control term U: CPTP + `u≥γ` enforcement |
| `DERIVATION_SOVEREIGNTY_COMPONENTS.md` | [DERIVED] — Ω_S/Ω_B/Ω_P explicit definitions |
| `DERIVATION_MASTER_EQUATION_ASYMPTOTICS.md`, `Yett_Paradigm_MASTER_EQUATION.md` | [MODEL] |
| `DERIVATION_OMEGA_LAMBDA_LN2.md`, `PREREGISTRATION_OMEGA_LAMBDA_LN2.md` | [DERIVED] — Ω_Λ = ln 2 vs Planck 2018 (1.16σ); pre-registered |
| `DERIVATION_COLLAR_PREFACTOR.md` | [DERIVED] — electron-mass collar prefactor (4+κ+θ); conditional on A1–A5 |
| `DERIVATION_CHI_PLATEAU_POTENTIAL.md` | [MODEL]/[DERIVED] — χ-field DM/DE two-phase cosmology testbed |
| `DERIVATION_INFORMATION_CONTINUITY.md`, `DERIVATION_ACCRETION_ETA_KAPPA.md`, `DERIVATION_TST_LENGTH_SCALE.md` | [DERIVED] — accretion + continuity transport |
| `DERIVATION_ELECTRON_MASS_FROM_NODAL_HARMONICS.md` | [DERIVED] — nodal harmonics → m_e chain |
| `DERIVATION_QED_VERTEX_TOPOLOGICAL_SUPPRESSION.md`, `DERIVATION_QED_COLLAR_SEPARATION.md` | [DERIVED] — QED collar / double-count separation |
| `DERIVATION_GEOMETRIC_DRIFT.md`, `FORMAL_04_GKSL_DECOHERENCE_QUANTUM.md` | [DERIVED]/[MODEL] — decoherence / GKSL layer |
| `DERIVATION_CMB_BOLTZMANN_TARGET.md` | **[VERIFIED]** — CAMB peak-position witness (ISSUES_LEDGER §2 closed) |
| `DERIVATION_CMB_LINEAR_PERTURBATIONS.md` | [DERIVED] — full linear perturbation theory of the χ field (perturbed Newtonian-gauge metric, Klein–Gordon background → χ=1/√2, δχ growth eqn, WKB cycle-average ⟨c_s²⟩→0 ⇒ CDM-like, disformal baryon coupling Ψ_eff). Numerically backed by `chi_wkb_fluid_matching.py` (w_eff→0 post-transition). Open edge: CLASS peak-ratio ℓ₂/ℓ₁=2.19 vs 2.45 target (−10.6%). |
| `DERIVATION_T1_TRAP_EXPERIMENT.md` | [MODEL] — Penning-trap falsifier (needs collaborator) |
| `CONJECTURE_YM_STIEFEL_BRIDGE.md` | **[CONJ]** — YM ↔ Stiefel gap identification (open) |
| `FORMAL_03_INFORMATION_TENSION_PHYSICS.md` | [MODEL] — IT tensor formal spec |
| `SPARC_CHI2_FINDINGS.md` | **[VERIFIED]** — documents 29.1 / 35.5 / 2.9 reproduction |
| `DERIVATION_FIELD_IDENTITY_GHZ_BRIDGE.md` | **[CONJ]** — honest GHZ ↔ Field-Identity interpretation bridge |

## data_and_scripts/  (reproduce every quantitative claim)
| File | Reproduces |
|---|---|
| `sparc_reproduce.py` + `SPARC_175_GOD_fits.csv` + `SPARC_175_summary.json` | The 29.1 / 35.5 / 2.9 χ² numbers |
| `control_term_cptp_verify.py` | Thm 1 (trace/CPTP) + Thm 2 (`u≥γ`) numerics |
| `omega_components_verify.py` | Ω_S/Ω_B/Ω_P numerics |
| `sparc_holdout_compare.py` | Holdout / cohort SPARC checks (supplementary validation) |
| `chi_plateau_evolution.py` + `.json` | χ-field plateau two-phase evolution witness |
| `chi_wkb_fluid_matching.py` + `.json` | WKB fluid-matching: w_eff→0 post-transition (backs the CMB perturbation derivation) |
| `model_comparison_BIC.json` | Bayesian model comparison — YC a₀=cH₀/2π vs MOND vs baryon-only (BIC; per-rotation-point statistic, distinct from the per-galaxy 29.1/35.5 in the flagship) |
| `sparc_dynamic_chi_results.json` | Per-galaxy dynamic-χ SPARC results (supplementary) |
| `electron_mass_from_harmonics.py` + `.json` | Nodal-harmonic electron-mass numeric witness |
| `collar_prefactor.py` | Collar prefactor (4+κ+θ) numeric check |
| `information_continuity.py` + `.json` | I_tot continuity / Λ₀ collar witnesses |
| `accretion_kinematics.py` + `.json` | Accretion η corridor numerics |
| `qed_vertex_topological_suppression.py` + `.json` | QED vertex collar witness |
| `codata_comparison.py` + `.json` | Electron-mass cross-path vs CODATA |
| `task3_sparc_results.csv` | Per-galaxy SPARC residual export (zenodo bundle) |

## formal_lean/  ([VERIFIED] unless noted)
`LEAN_VERIFICATION_LEDGER.md` — per-file axiom traces. **16 modules shipped:**

| Module | Verdict |
|---|---|
| ThetaFixedPoint, TensionProof, E8Roots, SpectralGap, SovereignConfinement, ghz_cohomology, ghz_t13, ControlTermCPTP, InformationContinuity, AccretionCollar, RiemannZeta_Conj, **Decoherence**, **NodalCollar** | **[VERIFIED]** (13) — standard axioms only |
| **Stiefel**, **SOConnectivity** | **[AXIOM-CARRYING]** — path-connectivity theorem mod `orthogonal_group_pathConnected`; SO(2) rotation path **proved**; simple-connectivity open |
| **StiefelSpectralGap** | **[AXIOM-CARRYING]** — gap bricks proved; `yang_mills_gap_equals_stiefel_gap` explicit |

**New 2026-07-09 formal wins:** collar amplitude closed form \(\mathcal{A}=2/\sinh^2(\ell/2)\) (discharges two axioms); `T_2=2T_1` named theorem; SO(2) `joinedIn_one_rotation2`.

## framework_solutions/
Classical named problems (Navier–Stokes, Yang–Mills, Riemann, Hodge, P vs NP, BSD): framework solutions with Lean + witnesses; start at `PROBLEM_SOLUTIONS_MANIFEST.md`.

## ledgers/  (the honesty apparatus)
`REFEREE_MAP_AND_FIXES_2026-07-07.md`, `ISSUES_LEDGER.md`, `PROOF_AUDIT.md`, `DEPOSIT_CONSOLIDATION_PLAN.md`, **`UNIFIED_THEORY_SPINE.md`**, **`AXIOM_DERIVATION_MAP.md`**.

## Explicitly NOT in this package (per honesty audit)
- `GOD_Magnum_Opus.md` / `Yett_GOD_Unified_Theory_Manuscript.md` legacy overclaim tiers, the `Corpus_Alignment` summary as-was, and any stale copies carrying the `q_eff=c` error, χ²=1.07, "dark matter eliminated," or Trinity-as-empirical framing.


---
#derivation #accretion #sparc #flagship #collar
