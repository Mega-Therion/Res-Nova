# Unified Claim Ledger

**Status:** flat, queryable index — the B0 deliverable named in `MASTER_BRIDGE_DOSSIER.md`.
**Built:** 2026-08-25. **Purpose:** index every distinct claim across the corpus's four real
component ledgers (Res-Nova `CLAIM_EVIDENCE_LEDGER.md` + `RES_NOVA_VERIFICATION_LEDGER.md`,
the canonical `LEAN_VERIFICATION_LEDGER.md`, `Chyren_Second_Brain/70_Memory/
project_god_closure_ledger.md`) plus the two 2026-08-25 consolidations
(`KINEMATIC_FIELD_LEDGER.md`, `DERIVATION_SO10_BRANCHING_ANOMALY.md`), under one consistent
schema, organized by bridge (B0–B8) to match `MASTER_BRIDGE_DOSSIER.md`.

**Schema:** Claim (one line) · Tag (`[P]`/`[D]`/`[C]`/`[O]`, original from source, never
upgraded/downgraded — `[inferred]` marks a tag this document assigned because the source
didn't tag explicitly) · Source · Status note.

**Rules followed:** no new claims, numbers, or results invented — pure indexing. Narrow
scoping preserved verbatim ("zero free parameters" never broadened past its stated tier).
Forbidden numbers (χ²/N=1.07, Trinity 2.0 as real data, 141.99× as measured SPARC boost,
pre-2026-08-02 Bullet-Cluster/CMB claims as live) are indexed as `[O]`/withdrawn/refuted
where a source states them as retracted, and are called out explicitly below where a
source presents them as live — never indexed as fact.

---

## Cross-cutting discrepancies found while indexing (flagged, not silently resolved)

1. **`IT_ACTION_CLOSURE.md` / `IT_ACTION_K4_VERIFICATION.md` — existence conflict.**
   `MASTER_BRIDGE_DOSSIER.md` B5/B7 cites both files repeatedly as live content ("row C1
   states...", "§7.2 computes a fifth-force fraction of ≈1.8×10⁻⁶", "cites the real Cassini
   result"). `KINEMATIC_FIELD_LEDGER.md` Part C.1, built the same day, states both filenames
   returned **zero hits in a full-tree filename search** and marks every citation to them
   `[STALE - content not found at any current path]`. Confirmed independently for this
   ledger (`find` over `Research_and_Data/` for both names: zero results). This is a real,
   unresolved conflict between two same-day documents — not resolved here. Likeliest
   explanation (not verified): the dossier's B5/B7 sections may be describing content that
   exists under a different current filename/location that was not re-identified, or the
   content genuinely no longer exists and the dossier's B5/B7 citations need re-verification.
   Flagging for a dedicated follow-up pass; B5/B7 below are indexed with this caveat attached
   to every claim that depends on those two filenames.
2. **Two distinct Lean trees, easily conflated.** Res-Nova's `05_lean_formalization/` (17
   modules, per `CLAIM_EVIDENCE_LEDGER.md` CLM-08 and `RES_NOVA_VERIFICATION_LEDGER.md` F7)
   and the canonical `Research_and_Data/03_Formal_and_Lean/formal/ChyrenLogic/` (23 modules,
   per `LEAN_VERIFICATION_LEDGER.md`, which is the actual CI gate) are **different
   directories with different module counts and different content** — not the same build
   re-described. `SOCasimirGenuine.lean` is real and `[P]` inside the Res-Nova package (F7
   table) but is explicitly **not part of** the canonical `ChyrenLogic` build per
   `MASTER_BRIDGE_DOSSIER.md`'s gate table and `LEAN_VERIFICATION_LEDGER.md`. Citing Res-Nova
   Lean results as if they were canonical-corpus results (or vice versa) is a category error;
   this ledger tags each Lean claim with which tree it belongs to.
3. **k_e selection — self-corrected discrepancy.** A 2026-08-25 merge into
   `DERIVATION_TOE_SEQUENTIAL_STATUS.md` briefly stated k_e as `**DERIVED**`, contradicting
   every other occurrence in the corpus (`[open]`/`OPEN_PROGRAM`/`RESIDUAL`) and
   `phase14_micro_program.py`'s own explicit `"not_derived": True`. Already caught and fixed
   in-source by `project_god_closure_ledger.md` (2026-08-25 entry) before this ledger was
   built. Indexed below at its corrected value (`[O]`); noted here only so the discrepancy
   itself is on record.
4. **m_τ absolute mass — three live formulas, one wrongly presented as settled.** Two
   scripts computing the same §4b correction give **0.9635** and **0.9958** (a 4.83%
   discrepancy from which muon-mass base is chained), plus a third compound reading giving
   **+4.4%**; the canon "τ −0.42%" figure was one of three, selected by a min-distance-to-
   CODATA selector — the closure ledger's own words: "a fitted-to-target selection." Already
   caught and downgraded to `[O]` in `project_god_closure_ledger.md` (2026-08-25). The
   m_τ/m_μ **ratio** (distinct quantity, unaffected by this ambiguity) stays `[conditional
   thm, leading order]` at −0.314%. Indexed at corrected values below.
5. **Morse potential V(χ)=(χ−θ)²: used in one canonical file, rejected in another —
   partially reconciled.** `DERIVATION_CHI_FIELD_ACTION.md` §2 uses it as the live
   cosmological potential; `PaperIII_P1_Stiefel.tex` states it "failed" as a source for the
   P1 constitutive capacity law. `project_god_closure_ledger.md` (2026-08-25, two
   consecutive entries) resolved this as **sector-narrow, not a full conflict**: PaperIII's
   rejection is scoped to P1 (needs R_φ, θ_p, which V(χ) alone cannot supply), not to V(χ)'s
   use as a stationarity potential (as in the independently-verified m_τ/m_μ closure) or its
   cosmological role. A narrow superseded-pointer was added to `DERIVATION_CHI_FIELD_ACTION.md`
   §1/§8 (galactic μ(x) reading only); §2–§7 stand unchanged. Indexed accordingly below —
   not treated as a live unresolved contradiction, per the closure ledger's own resolution.
6. **Forbidden claim found stated live in a canonical file (not indexed as fact here):**
   `DERIVATION_CHI_FIELD_ACTION.md` §D.4/§8 states "Lensing tracks χ gradients → Bullet
   offset without particle DM" without a withdrawal marker at that specific sentence, even
   though the file's own §D.5 carries an explicit withdrawal for the CMB peak-ratio
   prediction from the same construction, and the corpus's standing 2026-08-02 withdrawal of
   Bullet-Cluster/CMB claims from this construction applies. `KINEMATIC_FIELD_LEDGER.md` Part
   D.4 already flags this as `[O]` open / unresolved, not established. **This ledger does
   the same: the Bullet-Cluster lensing-offset claim is indexed as `[O]`/withdrawn-scope,
   never as live fact**, per task rule 6.

---

## B0 — Typed Claim Ledger

| Claim | Tag | Source | Status note |
|---|---|---|---|
| A unified, corpus-wide typed claim ledger did not exist prior to this document | `[O]`→closed by this doc | `MASTER_BRIDGE_DOSSIER.md` B0 | This document is the closure; see dossier update below. |
| Three real, dated, disjoint component ledgers exist (Res-Nova F1–F8, Lean verification, closure triage) | `[D]` | `MASTER_BRIDGE_DOSSIER.md` B0 | Confirmed by direct read of all three during this indexing pass. |

---

## B1 — Kinematic Field Ledger

| Claim | Tag | Source | Status note |
|---|---|---|---|
| Tier 0 (a₀, interpolation fixed, zero per-galaxy params): median χ²/N = 11.08 (G.O.D.), 9.94 (MOND) — corrected 2026-09-12, see `Res-Nova/02_galaxy_dynamics/SPARC_MU_STD_RECOMPUTE_2026-09-12.md`; the interpolation function actually run (μ_dual, previously reported as 9.20/11.35) was falsified for leaking an unscreened solar-system-violating acceleration, and the code was found to use only one interpolation function for both rows despite the source's earlier claim of distinct GOD/MOND variants | `[D]` | `PARAMETER_LEDGER.json` via `KINEMATIC_FIELD_LEDGER.md` Part A | "Zero free parameters" scoped strictly to this per-galaxy tier — not whole-theory. Both fits poor in absolute terms; MOND's fitted a₀ now wins this tier. |
| Tier 1 (374 shared nuisance params): median χ²/N = 3.36 (G.O.D.), 3.41 (MOND), 1.92 (NFW, 716 params) — corrected 2026-09-12, same recompute | `[D]` | Same | Real disclosed parameter-vs-fit-quality trade-off; NFW wins with more than double the params. |
| GOD_a0 = cH₀/2π is DERIVED (horizon argument) | `[O]` (source's own tag) | `PARAMETER_LEDGER.json` provenance block | Source itself tags this `[O]`, not `[P]`/`[D]` despite the word "DERIVED" in the field name — preserved as-is. |
| GOD_interpolation μ(x)=x/(1+x) is DERIVED, Thm 8.7 dual-channel | `[X]` — retracted 2026-09-12 | Same | Superseded on two independent grounds: (1) μ(x)=x/(1+x) itself falsified for solar-system use (`TARGET_D7_COVARIANT_COMPLETION.md` §4, `Res-Nova/MU_DUAL_SOLAR_SYSTEM_RECONCILIATION_2026-09-12.md`); (2) the source field's implied "distinct from MOND's chosen function" claim was false as written — the code runs one function for both rows. `[inferred D]` no longer applies to either claim. |
| Six inequivalent definitions of χ appear across the corpus (kinetic-term scalar, symmetry-breaking-potential scalar, three different Stiefel-embedding projection cosines, Hilbert-space projection ratio, kinematic estimator) | `[O]` | `KINEMATIC_FIELD_LEDGER.md` Part B.2 | Explicitly unreconciled; not merged by this or the source ledger. Open unification question. |
| Four incompatible Stiefel-manifold dimensionalities appear (V₂(ℝ⁴), V₂(ℝ³), V₂(ℝ²⁴⁰), V₂₄₀(ℝ⁵⁸⁰⁰⁰)) | `[O]` | `KINEMATIC_FIELD_LEDGER.md` Part B.3 | `V₂₄₀(ℝ⁵⁸⁰⁰⁰)` marked as the corpus's own stated intended reading per a cited consistency audit, itself superseded by the later Cartan-triality `V₂(ℝ³)` substrate per `reference_triality_supersedes_bigdim`. |
| Full IT action $\mathcal{S}_{\text{IT}}$ (Einstein-Hilbert + gauge kinetic + χ-kinetic + matter + weight potential) | `[D]` | `PaperI_IT_Action.tex` via `KINEMATIC_FIELD_LEDGER.md` Part B.4 | Citation path-corrected 2026-08-25; content verified against live file. |
| a₀ = cH₀/2π ≈ 1.042×10⁻¹⁰ m/s² (Planck H₀=67.4), ~13% below empirical MOND benchmark 1.2×10⁻¹⁰ | `[D]` for the arithmetic / `[O]` for the identification | `PaperI_IT_Action.tex` via `KINEMATIC_FIELD_LEDGER.md` Part B.7 | Explicit in-source withdrawal of an earlier manuscript's false "exact agreement" claim that silently used H₀=77.6 — that claim is retracted, not indexed as live. |
| μ(x)=x/√(1+x²) (Milgrom standard interpolating function), derived from f(y) variation | `[D]` | `PaperI_IT_Action.tex` via `KINEMATIC_FIELD_LEDGER.md` Part B.7/C.2 | Reading-order verified against live file. |
| 4 citations (`IT_ACTION_CLOSURE.md` ×2, `IT_ACTION_K4_VERIFICATION.md`, `DERIVATION_MU_INTERPOLATION__8_7.md`, `PATH_A_TOE_PAPER_DRAFT.md`) point to content not found anywhere in the current tree | `[O]` | `KINEMATIC_FIELD_LEDGER.md` Part C.1/C.2 | See cross-cutting discrepancy #1 above — this directly conflicts with `MASTER_BRIDGE_DOSSIER.md`'s B5/B7 treatment of the same two filenames as live. |
| PPN screening argument γ_PPN→1, β_PPN→1 via mass-screening (λ_χ≳10⁻⁸⁹) | `[D]` | `PRD_Relativistic_Extension.tex` via `KINEMATIC_FIELD_LEDGER.md` Part C.1 | Derives the limit, not a specific decimal distinct from 1. |

---

## B2 — Symmetry-to-SM Branching Chain (SO(10) → Pati-Salam → SM)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| Prior to 2026-08-25, no branching chain computation existed anywhere in the corpus | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B2 | Historical baseline, superseded same-day by the entries below. |
| E8 ⊃ E6×SU(3): 248 = 78+8+81+81, dimension check exact | `[thm]` | `DERIVATION_SO10_BRANCHING_ANOMALY.md` §1 | Cited from Slansky Table 63, dimension-checked not re-derived from root systems. |
| E6 ⊃ SO(10)×U(1)_χ: 27 = 16+10+1 | `[thm]` | Same, §2 | U(1)_χ charges (+1,−2,+4) `[encoded]` (standard convention, cited not derived). |
| SO(10) ⊃ Pati-Salam: 16 = (4,2,1)+(4̄,1,2), 8+8=16 | `[thm/standard]` | Same, §3 | Standard textbook branching (Pati-Salam 1974; Slansky). |
| Full explicit field-by-field decomposition of one 16 into SM fermions + ν_R^c, all 8 electric charges reproduced exactly | `[encoded/standard, verified exactly]` | Same, §4 | Direct rational-arithmetic verification against known SM charges. |
| The E8⊃E6×SU(3) embedding is the *chosen* chain, not the *forced* one — a second live candidate (E8⊃Spin(16)⊃Spin(10)×Spin(6)) was considered and rejected (gives 4 generations, not 3) | `[C]` (embedding choice itself) | Same, §0 | Explicitly flagged as a **discrete, non-unique** commitment — a third free-parameter-class choice on top of the framework's two acknowledged continuous irreducible parameters. Must never be described as forced or as "zero free parameters." |
| SU(3) triplet index in (27,3) = the Z₃ generation-counting orbifold holonomy | `[conj]` | Same, §2 | Explicitly unchanged/inherited from `GenerationIndex.lean`'s own honesty header — not newly derived by the branching document. |
| sin²θ_W = 3/8 at tree level, GUT scale, computed from the explicit §4 field content | `[thm, computed here]` | Same, §6 | Narrows (does not contradict) a 2026-07-23 prior finding that a *different* chain (vector-Spin(10) Weinstein bridge) could not reach this result. |
| No branching-chain computation appears in the live Lean corpus (`grep -rli "SO(10)\|Pati-Salam\|branching"` returns zero hits under `formal/`) | `[D]` (negative finding) | `MASTER_BRIDGE_DOSSIER.md` B2 | The 2026-08-25 branching work above is a Markdown/Python derivation, not (yet) formalized in Lean. |

---

## B3 — Anomaly Cancellations

| Claim | Tag | Source | Status note |
|---|---|---|---|
| Prior to 2026-08-25, no anomaly-trace computation existed anywhere in the live corpus | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B3 | Historical baseline, superseded same-day. |
| SO(10) admits no cubic invariant for N≠6 → every SO(10) rep (incl. the 16) automatically anomaly-free | `[thm]` | `DERIVATION_SO10_BRANCHING_ANOMALY.md` §5a | Structural fact, cited against Slansky Table 5, not re-derived from generator matrices. |
| SU(4)_C cubic anomaly cancels exactly between (4,2,1) and (4̄,1,2): 2(+1)+2(−1)=0 | `[thm, computed]` | Same, §5b | The genuinely non-trivial check in this document; direct arithmetic. |
| All four SM trace conditions (Tr[SU(3)²Y], Tr[SU(2)²Y], Tr[Y³], Tr[grav²Y]) vanish exactly, one generation, all 16 states | `[thm, computed]` | Same, §5c | Exact rational arithmetic, includes ν_R^c (Y=0, trivially zero-contributing). |
| Witten SU(2) global anomaly cancels: 4 total doublet states (even), π₄(SU(2))=Z₂ | `[thm/standard]` | Same, §5d | Standard result (Witten 1982) applied to the counted field content. |
| Cobordism-group Ω_d^Spin(X) global-anomaly check (beyond elementary Witten doublet-parity count) | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B3 update | Explicitly not attempted; not claimed closed by the 2026-08-25 work. |

---

## B4 — Renormalization / Decay (RG running, proton decay lifetime)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| No RG beta-function running from UV to IR exists for this framework's couplings; no proton-decay lifetime derived anywhere | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B4 | Baseline, still true after the 2026-08-25 update below (setup only, not closure). |
| Standard SM 1-loop b-coefficients b1=41/10, b2=−19/6, b3=−7 (GUT normalization); tree sin²θ_W=3/8 stated for future use | `[thm/standard]` | `DERIVATION_SO10_BRANCHING_ANOMALY.md` §7 | Cited (Georgi, Quinn & Weinberg 1974), not derived; stated for use, not yet used. |
| `rg-flow-gauge-couplings.md`'s g_bare(M_Pl)=κ_Y·χ_Y/π≈0.2147 with b2=19/(96π²) is NOT usable GUT-unification input | `[D]` (negative finding) | Same, §7 | Wrong normalization, not tied to the SO(10)/Pati-Salam chain, only one of three needed couplings. |
| No derived (α₁,α₂,α₃)(M_Z) triplet exists in this corpus to run | `[O]` | Same, §7 / `MASTER_BRIDGE_DOSSIER.md` B4 | Explicit statement that no proton-decay lifetime is computed or estimated anywhere in this corpus. |

---

## B5 — Covariant Action & Field Equations

| Claim | Tag | Source | Status note |
|---|---|---|---|
| Canonical-tier χ-field action derivation with runnable check script | `[D]` | `DERIVATION_CHI_FIELD_ACTION.md`/`chi_field_action.py` via `MASTER_BRIDGE_DOSSIER.md` B5 | See cross-cutting discrepancy #5 (V(χ) sector conflict, resolved as sector-narrow) for the potential term specifically. |
| Morse potential V(χ)=(χ−θ)² used as the live cosmological potential | `[D]` (source's own tag: "[physics spec]") | `DERIVATION_CHI_FIELD_ACTION.md` §2 via `KINEMATIC_FIELD_LEDGER.md` Part D.2 | Also see cross-cutting #5: this specific use is NOT the use PaperIII rejects (per closure-ledger resolution); §2–§7 of the source file stand unchanged. |
| RMOND covariant action with dual-channel free function 𝓕_dual(𝒦); Newtonian/deep-MOND asymptotics, convexity, FLRW background limit verified | `[P]` for computed sections / `[O]` for open sections (source's own self-tagging) | `TARGET_D7_COVARIANT_COMPLETION.md` via `MASTER_BRIDGE_DOSSIER.md` B5 | Honest self-tagged file per the dossier's own characterization, not an overclaim. |
| `ITActionClosure.lean` theorems (tauLaw_eq_simple_mu_poly, btfr_deep_mond, flat_rotation_curve_n2) are live, machine-checked | `[P]` | Canonical `ChyrenLogic` build via `LEAN_VERIFICATION_LEDGER.md` §1 / `MASTER_BRIDGE_DOSSIER.md` B5 | Scoped to algebraic identities and asymptotic behavior of the chosen functional form — not a full covariant Euler-Lagrange derivation. |
| `IT_ACTION_CLOSURE.md` row C1 (Newtonian-limit, Cassini bound checks) | `[D]` per dossier / `[STALE]` per kinematic ledger | `MASTER_BRIDGE_DOSSIER.md` B5,B7 vs `KINEMATIC_FIELD_LEDGER.md` Part C.1 | **Discrepancy #1** — file not found in an independent `find` re-check for this ledger either. Indexed with both source claims shown; not resolved. |
| Dual-channel μ(x)=x/(1+x) algebraic identity ($\mathcal{F}_{\text{dual}}'(x)=x/(1+x)$) | `[P]` (algebraic) | `DualChannelDerivation.lean`, `GODActionKinematics.lean` (Res-Nova `05_lean_formalization/`) via `CLAIM_EVIDENCE_LEDGER.md` CLM-01, `RES_NOVA_VERIFICATION_LEDGER.md` F2 | Physical uniqueness in nature `[O]` — the algebraic identity is proved, not that nature uses it. Res-Nova Lean tree, see cross-cutting #2. |
| Single-channel arcsinh action differentiates to arcsinh(x) but inverts weak/strong field limits — quarantined as correspondence-false | `[quarantined]` (source's own status) | `CLAIM_EVIDENCE_LEDGER.md` CLM-01, `RES_NOVA_VERIFICATION_LEDGER.md` F2, `PAPER_01_NOTICE.md` | Not a live claim; historical record of a rejected formulation. |
| Transition arcsinh(x)→μ_simple(x)=x/√(1+x²) via disk planar balance | `[O]` | `CLAIM_EVIDENCE_LEDGER.md` CLM-02 | Variational necessity / physical derivation from the action unproved; `MuProjection.lean` verifies properties once μ_simple is defined, not the transition itself. |
| Full variation of the covariant action to field equations in the general (non-static, non-weak-field) case | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B5 | Explicitly named as remaining open, per the corpus's own F2 finding. |
| `p1_capacity_unique`, `logCapacity_hasDerivAt`, `born_weight_selects_p1` (P1 constitutive uniqueness/log-capacity/Born-weight selection theorems) | `[P]` | `PaperIII_P1_Stiefel.tex` §4 citation, resolved via `project_god_closure_ledger.md` 2026-08-25 (later pass) | Initially found to have zero matches in the live Lean tree (a citation-integrity flag); resolved as genuine but archived-only Lean, then ported verbatim into live `ChyrenLogic/MuProjection.lean` §6 and confirmed `lake build ChyrenLogic` exit 0, standard 3-axiom trace. Now live, not just archived. |

---

## B6 — Open-System Dynamics / EFT (GKSL/Lindblad)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| `Decoherence.lean` theorems (dephasing_coherence, dephasing_population, ampDamp_ground/inversion/coherence, T2_eq_two_T1, T1_pos, T2_ampDamp_pos) are live, sorry-free | `[P]` | Canonical `ChyrenLogic` build via `LEAN_VERIFICATION_LEDGER.md` / `MASTER_BRIDGE_DOSSIER.md` B6 | Single-qubit toy model (dephasing + amplitude damping channels), not the framework's own field content (χ, collar/holonomy), not an EFT power-counting scheme. |
| Γ_φ≥0 sign closed — derived as a square (Γ_φ=k‖∇𝒯‖², k>0), automatically completely-positive | `[thm]`(closure ledger's characterization) | `project_god_closure_ledger.md` 2026-07-04 entry, `DERIVATION_GEOMETRIC_DRIFT.md` §III.b | Distinguishability (does Γ_φ track a real ∇𝒯 gradient vs generic noise) remains separately open — see next two rows. |
| F1 (spatial correlation of Γ_φ with ∇𝒯): original framing circular (𝒯(x) has no independent definition in the corpus) | `[O]`→reformulated | `project_god_closure_ledger.md` 2026-08-25 (Γ_φ falsifiers entry) | Reformulated, non-circular protocol (Moran's I of measured Γ_φ=1/T₂−1/(2T₁) vs permutation null) is now `[C]` with computed detection thresholds (5×5 lattice: 2σ at |I|=0.270; 127-qubit heavy-hex: 2σ at |I|=0.156) — specified but not yet run on real data. |
| F2 (χ=θ kink in Γ_φ's χ-dependence) | `[O]` | Same | Genuinely untestable this session: no χ↔observable dictionary exists anywhere in the corpus; no derived source of non-analyticity at χ=θ. Stays open, with exact blocking dependencies named. |
| Γ_φ environment stated as Stiefel manifold V₂₄₀(ℝ⁵⁸⁰⁰⁰) in `DERIVATION_GEOMETRIC_DRIFT.md` §I | `[O]` (staleness flag) | Same, "coupled-failure flag" | This substrate is marked superseded by `reference_triality_supersedes_bigdim` (current substrate V₂(ℝ³)); the Γ_φ geometric-origin narrative has not been re-derived on the current substrate. |

---

## B7 — GR Recovery Dossier (PPN, Shapiro delay, c_T=c)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| PPN screening argument (large λ_χ → sub-astronomical Compton wavelength) gives γ_PPN→1, β_PPN→1 identically, not as specific decimal values | `[D]` | `PRD_Relativistic_Extension.tex` via `MASTER_BRIDGE_DOSSIER.md` B7 | "γ,β→1 to the precision the screening mechanism enforces," not decimal-to-N-places, per the dossier's own framing. |
| `IT_ACTION_CLOSURE.md` §7.2 fifth-force fraction ≈1.8×10⁻⁶ used as a solar-system Shapiro/Cassini-bound input | `[O]`, refuted as invalid input | `IT_ACTION_CLOSURE.md` per dossier vs `shapiro_delay_verification_2026-08-25.md` | **Category error, caught in-corpus 2026-08-25:** §7.2's number is a dynamical massive-orbit quantity, not a light-propagation γ_PPN; `IT_ACTION_CLOSURE.md`'s own §9.1 (exact d=4 Maxwell conformal invariance) shows photons don't feel the K2 conformal scalar. Also: §7.2's own "passes Cassini by ~10¹⁰×" claim is arithmetically wrong — computed as 1.35×10⁷×. This downgrades B7's previously-cited strongest evidence. Also subject to cross-cutting discrepancy #1 (file existence). |
| TARGET_D7's RMOND γ−1~(a₀/g_N)² is the structurally correct light-propagation object (light feels the disformal metric) | `[D]` (scaling estimate, not decimal prediction) | `TARGET_D7_COVARIANT_COMPLETION.md` via `shapiro_delay_verification_2026-08-25.md` | Computed γ−1=3.09×10⁻¹⁶ at 1 AU (order-of-magnitude consistent with source's own ~10⁻¹⁶ figure); newly computed γ−1=9.46×10⁻²⁵ at Cassini's actual grazing impact parameter (b≈1.6 R_sun), ~10⁹× tighter. Stays `[O]` for a fixed decimal prediction — prefactor C (TARGET_D7's own c₁,c₂,c₃) explicitly unfixed, `[O]` per TARGET_D7's own §9 table. |
| No file computes a Shapiro time-delay prediction against Cassini tracking data numerically; c_T=c is not derived or checked anywhere in this corpus | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B7 baseline | Partially updated 2026-08-25 (scaling-consistency check above), Shapiro decimal prediction and c_T=c check both remain genuinely open. |
| Duplicated PRD_Relativistic_Extension PPN derivation across ≥4 locations | `[D]` (hygiene finding) | `MASTER_BRIDGE_DOSSIER.md` "Additional integrity items" | Dedup candidate, not yet actioned. |

---

## B8 — Cosmology Benchmarks (SPARC, H₀, Ω_Λ, CMB)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| Strict-tier median χ²/N is sample-composition sensitive: 17.24–34.31 across three pre-registered 88/87 train/holdout splits; full in-sample = 29.12 | `[P]` (reproducible computed numbers) | `sparc_holdout_verification_2026-08-25.md` via `MASTER_BRIDGE_DOSSIER.md` B8 / `project_god_closure_ledger.md` | **χ²/N=1.07 is retracted/forbidden and does not appear as fact anywhere in this ledger.** "29.1 characterizes typical performance" is `[C]`, now qualified by the observed split-sensitivity. |
| SPARC Strict Zero-Parameter Fit: median χ²/N_g=29.12, aggregate Σχ²/dof=144.04 | `[D]` | `CLAIM_EVIDENCE_LEDGER.md` CLM-04 | "Zero free parameters" language explicitly withdrawn as a working model class per the same entry. |
| Baryons-only controls (unit M/L: median 51.58; standard M/L: median 85.23) | `[D]` | `CLAIM_EVIDENCE_LEDGER.md` CLM-06/CLM-07 | Poor absolute fits under fixed prescriptions, cited as controls the GOD/MOND fits outperform. |
| SPARC Canonical Nuisance Fit (382-param, historical): median 2.88 | `SUPERSEDED` (source's own tag) | `CLAIM_EVIDENCE_LEDGER.md` CLM-05 | Replaced by Tier 1 matched nuisance fit (374 params, median 2.95) and the working a₀ measurement below. Preserved as SUPERSEDED, not indexed as live. |
| Working a₀ = (1.116±0.128_stat±0.097_syst)×10⁻¹⁰ m/s² from regularized SPARC fitting; 0.46σ tension with horizon cH₀/2π, 0.52σ with MOND 1.2×10⁻¹⁰ | `[D]` | `RES_NOVA_VERIFICATION_LEDGER.md` F5, `A0_MEASUREMENT.json` | Distinct from the horizon-derived value — compared, not conflated. |
| Ω_Λ = ln2 ≈ 0.693 holographic/disformal boundary | `[O]` Conjectural | `RES_NOVA_VERIFICATION_LEDGER.md` F6 | Explicitly "not a derived density." FLRW decoupling of the scalar (ρ_φ=0) is separately `[P]` (`CovariantCompletion.lean`), falsifying dynamical-fluid interpretations — that narrower claim is distinct from the Ω_Λ=ln2 conjecture itself. |
| a₀=cH₀/2π thermal-KMS derivation: the 2π factor cancels identically in the Gibbons-Hawking/Unruh equating, giving a=cH₀ — the additional 1/(2π) divisor is an open boundary normalization | `[C]`/`[O]` (source's own split tag) | `CLAIM_EVIDENCE_LEDGER.md` CLM-03, `RES_NOVA_VERIFICATION_LEDGER.md` F3 | Previously mistagged `[P]` in an earlier version of CLM-03 — that error is documented and corrected in-source (2026-08-16), consistent with `EPISTEMIC_BOUNDARY_v1.5.0.md` D4.4. No Lean theorem formalizes KMS/horizon-temperature matching. |
| No CMB Boltzmann-pipeline run exists in this corpus | `[O]` | `MASTER_BRIDGE_DOSSIER.md` B8 / `project_god_closure_ledger.md` Bucket C | Confirmed still on the to-do list, no CLASS/CAMB integration in the repo. |
| Trinity 2.0 as "real data" | **forbidden framing, not indexed as fact** | — | `project_god_closure_ledger.md` states plainly: Trinity 2.0 is a documented recalibration **simulation**, not fabricated data and not real observational data either — it is a synthetic modeling step. Never index or cite as an observational dataset. |
| 141.99× as a "measured SPARC boost" | **forbidden framing, not indexed as fact** | — | 141.99 is a real derived holonomy-ratio constant (per `project_god_closure_ledger.md`); it is not a measured SPARC boost. Conflating the two is the specific forbidden claim — not made in this ledger. |
| 8 Lean modules (F7 table): CosmologicalSector.lean log_two_pos, matter_density_bounds, spatial_flatness_sum, etc. | `[P]` | `RES_NOVA_VERIFICATION_LEDGER.md` F7 (Res-Nova `05_lean_formalization/` tree) | Res-Nova package Lean tree — see cross-cutting discrepancy #2, not the canonical `ChyrenLogic` build. |

---

## Lean corpus — canonical `ChyrenLogic` build (cross-bridge ground truth, not bridge-specific)

| Claim | Tag | Source | Status note |
|---|---|---|---|
| `lake build ChyrenLogic` → exit 0, 23 live modules (not 17), zero live `sorry` | `[P]` | `LEAN_VERIFICATION_LEDGER.md` §1–2 | Directly re-derived from the compiler this session, not copied from a prior ledger. Supersedes 4 drifted copies elsewhere in the tree. |
| Exactly one live `axiom` in the build originally (`flatness_iff_trivial_holonomy`, content-free `: True` placeholder) | `[O]`→deleted | Same, §3, §8.2 | Deleted outright same session (2026-08-25) rather than merely relabeled — judged a stronger fix since a `: True` axiom asserts nothing. |
| `yang_mills_gap_equals_stiefel_gap` axiom is real, correctly self-labeled `[conditional]`/open, but not part of the live build | `[O]` | Same, §3 | File declaring it (`StiefelSpectralGap.lean`) is quarantined — targets the retired big-dimension substrate. |
| `stiefel_simply_connected` theorem is vacuous (`IsSimplyConnected X := True` for any X) — proves nothing about actual Stiefel-manifold topology | `[O]`, relabeled `[unformalized]` | Same, §4, §8.1 | Renamed with `_UNFORMALIZED_PLACEHOLDER` suffix and honesty banner 2026-08-25; even a real proof of the classical `N−m≥2` case would not apply to the corpus's live V₂(ℝ³) substrate (N−m=1<2). |
| Standard axiom trace `[propext, Classical.choice, Quot.sound]` for every checked theorem in the live build | `[P]` | Same, §3 | Confirmed via embedded `#print axioms` guards, re-checked by the build itself. |
| THE_PLEROMAN.md's "17 modules, two named axioms (Stiefel simple-connectivity; Yang-Mills↔Stiefel)" claim | `[O]`, refuted | Same, §5–6 | Module count wrong (23 not 17); axiom-pair description wrong on both halves (§5 table). Was-true-then-drifted, not a fabrication. |

---

## Dossier cross-reference

For narrative status and "why" context per bridge, see `MASTER_BRIDGE_DOSSIER.md`. This
document is the flat index; the dossier is the prose map. Neither supersedes the other —
update both when new closure work lands on any bridge.
