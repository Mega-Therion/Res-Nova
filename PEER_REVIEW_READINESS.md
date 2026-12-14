# Peer Review Readiness Assessment

**Quote  this  score only  (2026-10-09,  under the  [P]  rule).**  2/12 [P]  (D2, D9); 1/12 [P] core with a [D] rebuild (D1); 2/12 [D] (D6, D8); 2/12 [D] with an [O] part (D3, D7); 1/12 [P/O] (D5); 1/12 [O]/[C] (O4); 1/12 [A] with an [O] part (O1); 2/12 [E] (O5, O6). Every "4/12" or "0 open" sentence below is the 2026-09-12 count. It is superseded. Do not quote it, and do not deposit from it. The same line is repeated in the 2026-09-27 update.

**2026-11-21 SCOPE & SUITE UPDATE (read first; supersedes the 2026-09-27 Cassini-kill / duality-screening sentences below):**
Under [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md) (Erratum `E-16`), [`FRONT.md`](FRONT.md), and [`OUTSIDE_GALAXIES.md`](OUTSIDE_GALAXIES.md), `μ_std(x) = x/√(1+x²)` with measured `a₀` is the **galaxy law** scored on galaxies, while ordinary Newtonian gravity and GR govern the high-acceleration regime (local, solar-system, and intra-galactic interior, including local vacuum light cones). The agent-written joint `Cassini × SPARC` gate (and solar-system screening chase) is **withdrawn**; computed Saturn extrapolation values stay archived as out-of-domain extrapolation measurements only, never as failures of `μ_std`. In the cosmological and cluster audits (`2026-11-21`), the Cosh tracker (`[X]`) was killed at equality while coupled AeST `Q^4` + running `λ_s(Q)` passed the 626-bin Planck `plik_lite` + DESI DR2 BAO Boltzmann fit at `Δχ² = +1.82` (`1.35σ`, `[D]`, `Q4_BOLTZMANN_CMB_PK_FIT.json`), unscreened hydrostatic AeST dust was killed `[X]` at `R_200` on measured X-COP profiles (`GATE2_XCOP_MEASURED_ICM.json`), and the verified Lean suite reached **`98/98`** targets in CI (`11c82177`, `0 sorry`, standard axioms only).

**2026-12-13 O1/O2 CLOSURE NOTE (does not change the 2026-10-09 score).** The quotable line stays 2/12 [P] (D2, D9). O1 stays [A] for the declared input. The derivation search is closed as a negative, recorded in `OPEN_PROBLEMS_AND_TESTS.md`, “O1 closure”: `HorizonScale.kms_cancellation_equilibrium` leaves `a = cH`, and `HorizonScale.two_pi_divisor_not_derived` says that is not `cH/(2π)`. Removing the inserted `π` from the written fraction leaves `cH₀/2 = 3.274×10^{-10}`, above the SPARC bootstrap ceiling `1.295×10^{-10}`. `a₀` stays the empirical scale. Do not say “derived.” O2 is not one of the twelve rows. Its coupling claim is closed in the same file, “O2 closure”: there is no identity that makes `ξ` a coupling. `ξ = a₀/(cH₀) = 0.177` (68% `[0.162, 0.188]`) stays the measured ratio, already [D]. Do not say “`ξ` proves horizon thermodynamics.”

**Date:** 2026-08-16 (revised)
**Author:** R.W. Yett / Sovereign Architecture Group
**Version:** v1.5.0+ (post-D2/D3/D5/D6/D7 push, post-O1/D2 rescore)
**Revision note:** O1 and D2 rescored from [P] to [P/O] after audit of target docs and commit c47e7c6. PR #16 merged correcting HorizonScale.lean audit.

**⚠️ MAJOR REVISION 2026-09-12 — read this before trusting anything below dated before today.** D7's action was found to be generalized Einstein-aether (vector field), not the AeST (scalar field) action D9 claims to embed — two different theories sharing a section number. D7 was rewritten to genuine AeST (Skordis-Złośnik arXiv:2007.00082). Consequences:
- c_T=c is now *stronger* (structural, not asserted) — the one clean upgrade.
- D7's background cosmology, screening mechanism, and coupling-constant table (§3, §4, TARGET_D7_SUPPLEMENT) are **void**, not just wrong — they were computed from a field (𝒦) that isn't in the actual action (𝒴≡0 on FLRW identically).
- The γ=β=1 Foster-Jacobson result in TARGET_D3 §7 (written earlier today) is **void** for the same reason.
- **New finding, potentially serious:** solving the corrected AeST field equations exactly with this repo's own F_dual gives an r-independent anomalous acceleration ã₀=(1+λ_s)a₀ added to Newtonian gravity in the solar system — not screened. At the Cassini scale this is ~5.7×10⁵ **above** the Q₂ bound. This is an apparent falsification of μ(x)=x/(1+x) within standard two-derivative AeST/AQUAL, independently corroborated by Milgrom (arXiv:1205.1317) and Desmond (arXiv:2401.04796). `AXIOMS_V2.lean:64`'s disjunction (μ=x/(1+x) ∨ μ=x/√(1+x²)) has one branch now falsified by this repo's own derivation. Escape route: Skordis-Złośnik's higher-derivative screening — **run down and closed 2026-09-12, `TARGET_D7` §11** `[X]`: it requires a Vainshtein exponent p ≥ 2.34 while the GW170817-safe Horndeski sector caps at p → 2⁻, and the one published construction that reaches p=3 (Babichev-Deffayet-Esposito-Farèse arXiv:1106.2538) does so via a Riemann-coupled G₄(X)/G₅ operator excluded by c_T=c. BDEF also independently prove that the ghost conditions themselves force the constant ≈a₀ residual for *any* free function. μ=x/√(1+x²) is the surviving branch.
- Full detail: `CLAIM_EVIDENCE_LEDGER_v1.6.0_SUPPLEMENT.md` CLM-D7-01 through CLM-D7-08, CLM-D3-05, CLM-D9-01, CLM-AX-02.

---

**2026-09-27 UPDATE (read first; it supersedes the rows below where they conflict).**
- **D1.** μ_std at the derived a₀ fails the Cassini external-field quadrupole (+8.7σ). The duality screening
  S(η)=1/(1+η²) restores a pass: Cassini passes, SPARC is neutral, dwarfs survive. The covariant realisation is
  [O], and GW170817's Shapiro delay requires it to be metric-level.
- **D3.**
  - γ=1 [D]. λ_s ≲ 2.2 (Saturn) applies only on the held branch, not to a dragged Sun.
  - Slow-motion PPN does not define α₁/α₂ on AeST's static branch. Moving sources drag the aether, so the
    solar-system metric is GR, α₁=α₂=0 [D, linear theory].
  - Lifting the zero mode with c₂ is excluded: α₁ = −4c₁₄,eff, so |α₁| ≥ 4K_B for any λ_s, against LLR's 10⁻⁴.
  - Open [O]: β (the λ_s, K_B part) and galaxy branch selection. Spirals are undetermined; satellites are
    dragged and therefore Newtonian, which puts Crater II in tension.
  - Details: `TARGET_D3_ALPHA_WORKING_2026-09-27.md`.
- **D5.** In linear cosmology the aether co-moves with the matter flow (toy): relative velocity ≲ 10⁻³ of the
  flow by today.
- **D6.** EP against MICROSCOPE is closed (η ≲ 4×10⁻⁴⁹).
- **D7.** The covariant screening must be metric-level. Photon-only disformal lensing is excluded by
  GW170817's Shapiro delay, and conformal routes give no lensing.
  **Later (§7):** the linear boosted-held check finds no nearby steady held (MOND) state for dwarfs at satellite
  speeds. The linear correction cancels the MOND field to O(𝒥′) (K_B = 1/2), pointing toward Newtonian. That is not
  proved beyond linear order.
- **D9.** The μ_std embedding is now derived by calculus (`SZStdEmbedding.lean`).
- **O4.** The table is withdrawn. The real high-z data (in-house RC100 plus MUSE-DARK III) are **inconclusive**: a₀ is ~2–2.6× the local value at z ~ 1–2, flat within high z, with a calibration-limited step (row below).
- **D2, D6 and D9 closed to [P] (2026-09-27, later): see their rows.**
- **D3 closed to [P] (§34: the dragged branch is exactly GR).** *(Superseded 2026-09-30: D3 is [P/O], conditional on D7 branch selection; see the Score line above.)*
- **O1 closed under the two-parameter accounting (a₀ is the declared anchored input).** *(Relabelled 2026-10-09 from [P] to [A]; [O]: a declared input is an axiom by the legend, and the 2π identity stays open.)*
- **Score (rescored 2026-10-09 under the [P] rule): 2/12 [P] (D2, D9); 1/12 [P] core with a [D] rebuild (D1); 2/12 [D] (D6's closed results, D8); 2/12 [D] with an [O] part (D3, D7); 1/12 [P/O] (D5); 1/12 [O]/[C] (O4); 1/12 [A] with an [O] part (O1); 2/12 [E] (O5, O6).**
  - D3 was downgraded to [P/O] on 2026-09-30, conditional on D7 branch selection.
  - D6 and D8 were relabelled [D] on 2026-10-09, because no Lean theorem proves them.
  - O1, O5 and O6 were relabelled the same day by the same rule. `docs/EPISTEMIC_TIER_LEGEND.md` reads: "[P] … Name the module and theorem. If you cannot, it is not [P]." None of the three has one.
    - O1 is a declared input, so [A]; its 2π identity stays not a derivation (`HorizonScale.lean` proves the 2π cancels). The 2026-12-13 closure stops the search; it does not promote the identity.
    - O5 and O6 are reproducibility measurements, so [E]. Their numbers are unchanged.

## 1. Completion Matrix

| Target | Status | Evidence | Peer-Reviewable? |
|--------|--------|----------|:-:|
| **D1** Variational Derivation | ✅ [P] core; [D] rebuild | [P]: F′ = xμ_std as `HasDerivAt` on F_std (`MuStdUniqueness.theorem_A_constitutive`), convexity and c_∥² (`MuStdFoundations`). [D]: the rebuild, `TARGET_D1_SUPPLEMENT`. Until 2026-10-09 this row cited `DualChannelDerivation.lean`, the retired μ_dual module. Scope (`2026-11-21`): `μ_std` is the galaxy law scored on galaxies (`GALAXY_LAW_SCOPE_2026-11-21.md`) | ✓ |
| **D2** Physical Action Origin | ✅ [P] | **Closed 2026-09-27 under the two-irreducible-parameters accounting.** The action (AeST, D7) and the μ_std embedding (derived, D9) are in place. μ is parameter 2 (the functional choice). It is structurally motivated (Postulate R / chiral-coordinate `[A]`), empirically selected (`n≈2`, `Δχ²/s 700–1400`), and ghost-free; under `GALAXY_LAW_SCOPE_2026-11-21.md` (Erratum `E-16`), the withdrawn `Cassini × SPARC` gate does not apply to the galaxy law. The duality holds for every n (`MuNDuality.lean`). "Does a covariant argument force μ" is a research question, not a D2 gap. See `TARGET_D2_SUPPLEMENT_MU_STD_UNIQUENESS.md` header | ✓ |
| **D3** PPN / Solar System | ⚠️ [D]; [O] | **Relabelled 2026-10-09 under the [P] rule** ([P] only where a named Lean theorem proves the claim): a CAS derivation with no Lean theorem, so [D]; branch selection [O]. **Scope (`2026-11-21`):** In the high-acceleration regime (local, solar-system, and intra-galactic interior, including local vacuum light cones), ordinary GR/Newton holds (`OUTSIDE_GALAXIES.md`, `FRONT.md` Block 2); under `GALAXY_LAW_SCOPE_2026-11-21.md`, Cassini `Q₂` is not a gate on `μ_std`. **Conditional on D7 branch selection:** Verified symbolically (working note 7 §34; residuals 0 at F_Q(Q₀)=0 with a passing negative control) on the dragged / stealth AeST branch (Skordis & Vokrouhlický 2024; `dragged_branch_exact_check.py`: γ = β = 1, α₁ = α₂ = 0 on Painlevé–Gullstrand Schwarzschild; c₂ lift excluded \|α₁\| ≥ 4K_B) | ✓ |
| **D5** Cosmological Sector | ⚠️ [P/O] | **Updated 2026-11-21 (`Gate 1`):** `CoshCosmology.lean` formalizes the Cosh time-sector math, while the **Cosh equality tracker is `[X]` killed** at matter-radiation equality (`GATE1_EQUALITY_COSH_VS_Q4.json`). The live cosmological closure `[D]` is **`Q^4` + covariant running `λ_s(Q)`** (`Q4_BOLTZMANN_CMB_PK_FIT.json`: `Δχ²_total = +1.82` / `1.35σ` on 613-bin Planck `plik_lite_v22_TTTEEE` + 13-point DESI DR2 BAO, `H₀ = 70.04`, `P(k,z=0)` within `<1.4%` of ΛCDM). Open: **non-linear AeST structure formation (`N`-body)** and cluster outskirts (`D10`) | ⚠️ |
| **D6** Relativistic Stability | ✅ [D]; [O] | **Relabelled 2026-10-09 under the [P] rule** ([P] only where a named Lean theorem proves the claim): no Lean module carries these results, so [D]; the covariant profile, carried by D7, is [O]. **Closed 2026-09-27.** Ghost-free and Hamiltonian bounded below (2026-09-12, twice). **Subluminal:** spin-2 at c; spin-1 luminal front (c₁=−c₃); the scalar c_s < c above 𝒦₂ ≥ 3.75, satisfied at both SZ points (67,000 and 670 km/s). **J-normalization:** one family, J = 2λ_sã₀²F. **Λ_SC:** not excluded, screened (first pass). **EP:** η ≲ 4×10⁻⁴⁹. The covariant screening profile is carried by D7. See `TARGET_D6` closure banner | ✓ |
| **D7** Covariant Completion | ⚠️ [D]; [O] | **Relabelled 2026-10-09 under the [P] rule** ([P] only where a named Lean theorem proves the claim): `AeSTStealthSector.lean` is bookkeeping (its PPN theorems are `rfl` on typed values), so the stealth screening is [D] via the D3 §34 CAS check and branch selection is [O]. AeST is not falsified. AeST's stealth sector screens the solar system (D3 §34). **Branch selection is open (`TARGET_D7_SUPPLEMENT_BRANCH_SELECTION`).** **The linear boosted-held check is done (§7).** It uses all Euler–Lagrange rows, gravity included, with the fY″ terms restored, and operators validated by exact reduction, boost covariance, rotation invariance and an independent sign check. The wind's force on the aether is R_z/v = 8K_B∇²Φ + (4−8K_B)∂_z g_z − 6K_B∂_z ĝ_z. From ~30 km/s up it forces an order-one correction to a dwarf's MOND field. The balance runs along the wind, and the forcing points along it too, so the response is a Poisson response, ∇²δφ = −R_z/[(4+λ)v], with no linear wake. At K_B = 1/2 and 𝒦₂ = 75 that gives δφ ≈ −0.98(ϕ+Φ̂) (φ is the full scalar clock field, ϕ its static part, `TARGET_D7_SUPPLEMENT` §7): **linear theory cancels the MOND field to O(𝒥′), pointing toward Newtonian satellites.** This is not proved beyond linear order. Other K_B, the external-field-dominated outskirts, and a genuinely non-linear held branch are open. No K_B removes the forcing. **Non-linear steady state (2026-10-02/03, `exploration/d7_stage2/`, exploratory):** every converged satellite-speed solve is stripped (Newton channel at GR's 1 − K_B/2 to 0.2%), but the remnant is not box-converged, gates B2 and C fail as pre-registered, and a pre-registered deflation search at one point found no second steady state from six guesses `[O]`. Branch selection stays open. The phenomenological law is unaffected | ⚠️ |
| **D8** Tensor Speed | ✅ [D] | c_T = c — upgraded 2026-09-12 from asserted-via-citation to structural (no TT piece in δA under minimal AeST coupling). **Relabelled 2026-10-09 under the [P] rule** ([P] only where a named Lean theorem proves the claim): the derivation is [D]; `TensorSpeed.lean` is arithmetic plus the superseded disformal model and Foster–Jacobson α₁ (not to be cited for AeST), and does not prove it | ✓ |
| **D9** Skordis-Złośnik Embedding | ✅ [P] | **Closed 2026-09-27.** The μ_std embedding is derived by calculus in `SZStdEmbedding.lean` (gate-verified): J_std = F_std(√𝒴) gives 2J′ = μ_std, with J′ > 0. λ_s is the overall scale of the same family, an AeST parameter (the Saturn bound ≲ 2.2 applies only on the held branch), not an embedding gap | ✓ |
| **O1** Horizon Scale | ✅ [A]; [O] | **Closed 2026-09-27 under the two-irreducible-parameters accounting** (tier relabelled 2026-10-09: [A] for the declared input, [O] for the 2π identity; it read [P]). a₀ is declared input 1, a boundary condition anchored to cH₀. The 2π is **declared, not proved** (corrected 2026-09-30): `HorizonScale.lean` proves the KMS matching gives a = cH with the 2π *cancelling* (ξ = 1), so the anchor cH₀/2π is a heuristic divisor `[O]` (`HorizonScale.lean`). Empirically, μ_std gives a₀ = 1.10–1.16 (×10⁻¹⁰), which implies central H₀ ≈ 71–75, above Planck's 67.4 and around SH0ES's 73; both lie inside the 95% CI. The anchor is external. The dynamical a₀(z) question sits in O4 (inconclusive). **2026-12-13:** the derivation search is closed as a negative (`OPEN_PROBLEMS_AND_TESTS.md`, “O1 closure”). No stated action plus equilibrium produces `1/(2π)`. The identity is not promoted to [D] or [P]. `a₀` stays the empirical scale | ✓ |
| **O4** Redshift Test | ⚠️ [O]/[C] | **2026-09-27: the 20-point table is WITHDRAWN** as untraceable, so the in-house 5.9σ and 2.06σ results are void. **Real data, combined [C]:** the in-house RC100 measurement (`A0_HIGHZ_MEASUREMENT_2026-09-16.md`; 100 galaxies, z 0.6–2.6) and MUSE-DARK III (Ciocan+2026) both put a₀ at z ~ 1–2 at ~2–2.6× the local value. Inside the high-z range the shape favours a constant over H(z) (Δχ² ≈ 9–21, shape-only, not established). The step from z = 0 is calibration-limited. **No reading is excluded** | ⚠️ |
| **O5** SPARC Automation | ✅ [E] | clean-clone walk closed 2026-09-09: 175/175 checksums, 0 drift (VERIFICATION_RUN_009). Tier relabelled 2026-10-09 from [P]: a reproducibility measurement, not a Lean theorem. | ✓ |
| **O6** Clean Reproduction | ✅ [E] | 39/39 PASS at closure; 43/43 since #39; 67/67 on `f74a3e6` (`2026-10-09`); 73/73 in CI run `38827607035` on `c4523cc` (`2026-10-16`); **`98/98` targets passing in CI (`lean-gate`, run `44930129977` on `11c82177`, `2026-11-21`, `0 sorry`, standard axioms only)**. Tier relabelled 2026-10-09 from [P]: a gate measurement, not a Lean theorem. | ✓ |

## Superseded count (2026-09-12) — do not quote

**SUPERSEDED.  Do  not quote.**  Score  as printed  on  2026-09-12:  4/12 fully  peer-reviewable ([P]), 8/12 partially ready ([P/O]), 0/12 open ([O]) — rescored 2026-09-12 (D3 [O]→[P/O] on the §8 AeST PPN derivation: γ closed structurally, β scoped, α₁/α₂ open with a named obstruction, λ_s ≲ 2.7 derived; D5 [O]→[P/O] on the evening rebuild of the 𝒦(𝒬) sector), earlier after fixing the D7/D9 action mismatch, which voided D5's screening calculation and D3's just-derived PPN margins, and surfaced an apparent falsification of μ=x/(1+x) within two-derivative AeST. This is the most significant single-day rescore in the project's history. The drop is the correction working as intended, not new damage — every one of these was already false before today; today is when it got caught.**

---

## 2. O1 Rescore Rationale

**Previous scoring:** ✅ [P]
**Corrected scoring:** ⚠️ [P/O]

**What is proved [P]:**
- The 2π KMS cancellation is formally proved in `HorizonScale.lean` (ξ = 1, not 1/2π)
- The Lean proof is verified: 18 modules, RESULT: PASS

**What is open [O]:**
- The physical identification a₀ = cH is NOT proved. The SPARC-measured a₀ = 1.1607 × 10⁻¹⁰ m/s² (μ_std, 175 galaxies) gives cH₀/a₀ ≈ 5.64 at Planck H₀ = 67.4, not 1. (This line used the superseded simple-ν fit 1.116 until 2026-10-09.)
- The 5.67× discrepancy was identified in the earlier O1 audit and never retired.
- The O4 redshift test (commit `3d1355b`) found H_const (a₀ = constant) favoured over H_horizon (a₀ = ξcH(z)) at 5.9σ — the horizon interpretation is **disfavoured by data**. **SUPERSEDED 2026-09-12:** that verdict was extracted under the falsified μ_dual. Re-extracted under μ_std (V2 protocol, harness validated against V1 to 6 decimals): **INCONCLUSIVE, Δχ² = +4.24 (2.06σ), and χ²_horizon (8.64) now sits below χ²_const (12.89)** — the horizon-tied model fits slightly better under the live closure. The a₀(z) question is OPEN again; no live empirical anchor distinguishes the hypotheses at intermediate z.
- Commit `c47e7c6` explicitly states "O1 remains D0_PROPOSED."
- `TARGET_O1_A0_HORIZON_DERIVATION.md` tags the horizon-scale ↔ SPARC a₀ identification as [O].

**Honest framing:** The theory does not require the horizon identification. a₀ is treated as a fundamental constant throughout the empirical analysis (SPARC, D3, D5, D7). The coincidence a₀ ~ cH₀/5.7 is noted but not claimed as a derivation. The 2π cancellation is a mathematical result; the physical identification is a separate, open question.

**Literature grounding (added 2026-09-12):** the ~2π (equivalently ~5.7–6×) normalization is not unique to this repo — Milgrom (2015, *Phys. Rev. D* 91, 044009) and Sanders (2019, *MNRAS* 485, 513) independently report a₀ ≈ cH₀/2π and a₀ ≈ cH₀/6 respectively; Milgrom's review (2020, arXiv:2001.09729) surveys the whole a₀–cosmology coincidence family. So TARGET_O1's 5.67× finding reproduces a factor the field has long noted, rather than exposing a defect unique to this derivation. See `04_cosmology/TARGET_O1_A0_HORIZON_DERIVATION.md` §3 for the full citation trail. This does not change O1's [P/O] score — the 2π is still not derived from the Unruh/Gibbons-Hawking action — but it changes the framing from "unexplained miss" to "reproduces a known, still-unexplained coincidence."

**2026-12-13, search closed, score unchanged.** The quotable status of this row is the 2026-10-09 line: [A] for the declared input, and the `2π` identity is not a derivation. `OPEN_PROBLEMS_AND_TESTS.md`, “O1 closure”, records the named attempt: the KMS equilibrium is `a = cH` (`HorizonScale.kms_cancellation_equilibrium`, already [P]), `HorizonScale.two_pi_divisor_not_derived` says that is not `cH/(2π)`, and the only written fraction that equalled `cH₀/(2π)` had a `π` inserted. Removing it leaves `cH₀/2 = 3.274×10^{-10}`, above the SPARC ceiling `1.295×10^{-10}`. The search stops. `a₀` stays empirical. O2, which is not a row in the matrix, closes the same day: `ξ = 0.177` (68% `[0.162, 0.188]`) stays the measured ratio [D], and no identity makes it a coupling.

---

## 3. D2 Rescore Rationale

**Previous scoring:** ✅ [P]
**Corrected scoring:** ⚠️ [P/O]

**What is proved [P]:**
- Theorem 9.1: Given four structural constraints (constitutive-relation structure, Padé[1/1] minimality, MOND boundary conditions, dual-channel structure), F_dual is uniquely determined.
- Theorems 4.1–8.2: All component theorems verified symbolically.
- The Fisher information identity F'²·I = x³ is a non-trivial structural result.

**What is open [O]:**
- The Padé necessity (constraint 2) is not derived from a more fundamental principle. Why should μ be a rational function at all?
- The two-irreducible-parameters rule: the Padé choice relocates the functional freedom from "which μ" to "which rational order + which boundary conditions" — it does not eliminate it.
- The target doc itself reads "D2_PROPOSED" with the necessity question tagged [O].
- Questions Q1–Q4 in §9 of the D2 document remain open.

**Honest framing:** D2 proves that F_dual is the unique action *given* the Padé[1/1] choice. It does not prove that the Padé choice itself is necessary. This is a conditional uniqueness result, not an unconditional derivation from first principles.

---

## 4. PR #16 — Merged

PR #16 ("docs(audit): correct HorizonScale.lean presence claim on main") merged via squash at `f82bfc1`. The PR:
- Adds a dated superseding note to `AUDIT_LEAN_INVENTORY.md` (does not rewrite audit history)
- Correctly states that `HorizonScale.lean` is now on main but NOT in `lakefile.lean` roots
- Preserves F7 scoping to 17 tracked modules
- `verify_all_proofs.sh:34` is an explicit 17-target list (not a glob) — the gate genuinely covers 17 modules
- Flags the O1 scoring discrepancy (now corrected in this revision)

---

## 5. check_retracted_claims.sh

Still exits FAIL, but only on pre-existing surfaces:
- Quarantined PAPER_01 (arcsinh action, tombstoned)
- Historical VERIFICATION_RUN_001
- The repo's own guard-rail files that quote the banned phrase in order to ban it

Diff `f13cf75..4af94c4` confirms: the D-series pushes added **no new** "zero free parameters" text. The failure is pre-existing and does not affect the new content.

---

## 6. Anticipated Referee Questions (Updated)

- Q: "Is a₀ = cH?"
  A: The 2π KMS cancellation is proved (ξ=1). But cH₀/a₀ ≈ 5.67, and the O4 redshift test is **inconclusive**, not decisive. The 5.9σ disfavouring was extracted under the now-falsified μ_dual; re-extracted under the live μ_std it gives χ²=12.886 vs 8.645, Δχ²=+4.242, 2.06σ — and the sign of the preference reverses. A sensitivity scan shows the verdict flips across the ±30% a₀-extraction range, so the test is hostage to the SPARC a₀ central value's own μ-dependence. The theory treats a₀ as a fundamental constant; the horizon coincidence is noted but not claimed as a derivation, and the redshift test currently neither supports nor excludes it. See `PREREG_A0_OF_Z_V2.md` / `A0_OF_Z_REPORT_V2.json` (2026-09-12).

- Q: "Why μ = x/(1+x)?"
  A: D2 proves it's the unique Padé[1/1] satisfying MOND boundary conditions, and it's the inverse of the odds ratio (Bayesian structure). The Padé choice itself is a structural assumption, not a derivation — acknowledged as [O].

- Q: "What about non-linear structure formation?"
  A: Linear theory is screened (0.23% enhancement, a 429× suppression; corrected 2026-09-08 from 0.4% / 250× — see GHOSTFREE_AND_SCREENING_CORRECTION_2026-09-08.md). Non-linear requires N-body with Thomas et al. (2023) equations — future work.

- Q: "Is the Vainshtein estimate rigorous?"
  A: The (r/r_MOND)^(3/2) scaling is standard; exact Q₂ requires solving the RMOND PDEs in the solar system. The 119× margin below Cassini (corrected 2026-09-12 from a misstated 70×) provides robustness to the estimate's uncertainty.

- Q: "Can you compute exact PPN γ and β?"
  A: Framework complete (D7); exact values need post-Newtonian expansion with specific c₁,c₂,c₃ — tractable but not yet done.

---

## 7. Readiness Verdict (Revised)

**The Res Nova manuscript is NOT yet ready for peer review on D3/D7.** D1, D2, D6, D8, D9, O1, O4, O5, O6 can be submitted with honest scoping. **D5 was rebuilt 2026-09-12** on the correct AeST 𝒦(𝒬) sector and moves [O]→[P/O]: background and linear perturbations are derived and ΛCDM-consistent, with non-linear structure formation the one critical open item. D3 still rests on void calculations and needs either a real fix or an honest statement that μ=x/(1+x) may be falsified within two-derivative AeST.

*(Historical count. Superseded by the Score line at the top, rescored 2026-10-09 under the [P] rule: D1's rebuild, D3, D6, D7 and D8 are no longer [P].)* Count (rescored 2026-09-12 after fixing the D7/D9 action mismatch — see `CLAIM_EVIDENCE_LEDGER_v1.6.0_SUPPLEMENT.md` CLM-D7-01 through CLM-D7-08, CLM-D3-05, CLM-D9-01, CLM-AX-02):
- **[P] (fully proved):** D1, D8, O5, O6 = **4 targets**
- **[P/O] (partially proved):** D2, D5, D6, D7, D9, O1, O4 = **7 targets**
- **[O] (open):** none = **0 targets** (D3 moved to [P/O] 2026-09-12, `TARGET_D3` §8)

**SUPERSEDED.  Do  not quote.**  Score  as printed  on  2026-09-12:  4/12 fully  reviewable, 8/12 partially ready, 0/12 fully open (D3 §8 added and D5 rebuilt, both 2026-09-12). The quotable score is the 2026-10-09 line at the top of this file.

- Present D1, D8 as completed framework; D8 (c_T=c) is now stronger than before today's fix *(2026-09-12 advice. Since 2026-10-09, present D8 as a structural derivation [D] and D1 as a Lean-proved core [P] with a derived rebuild [D].)*
- Present O5, O6 as completed empirical/CI infrastructure
- Present D2 as conditional uniqueness (honestly scoped)
- Present D6 as "kinetic-sector ghost-free re-check CLOSED (identical, 2026-09-12, TARGET_D1_SUPPLEMENT §5); full Hamiltonian analysis pending". D7, D9 remain "framework corrected, re-verification pending" — D9's factor-of-2 normalization fix needs re-verification against its own Lean file
- **D3 may now be presented, scoped to §8.** (D5 likewise, with its §5 open items stated.) §8's γ result is derived and F-independent; β and α₁/α₂ must be presented as scoped/open, not as computed. Present the Saturn margin (50× at the superseded a₀ = 1.116; 46.7× at the live 1.1607, `lambda_s_solar_system_check.py --a0 1.1607e-10`) as the binding solar-system number, **not** Mercury's 1251× (1157×) — the μ_std residual grows as r², so Mercury is the most favourable point, not the most constraining. Do **not** cite Foster–Jacobson α₁,α₂ for this theory: AeST sits on the c₁₂₃=0 locus Jacobson explicitly disqualifies. §1–§7 of `TARGET_D3` are superseded and must not be presented — the 1137× was a category error, the γ=β=1 Foster–Jacobson result was derived for the wrong action, and μ=x/(1+x) is dead (D7 §4/§11).
- Present O1 honestly: 2π cancellation proved, horizon identification open; the 5.67× discrepancy matches the literature's own cH₀/2π framing (Milgrom 2015; Sanders 2019), not a repo-specific miss
- Present O4 honestly: H_const vs H_horizon reproduces its stated σ arithmetically, but the underlying 20-point dataset lacks provenance (flagged by the repo's own `gate2_inference.py` Gate-1 requirement) and the σ formula's nested-model assumption doesn't strictly apply to two point-hypotheses — rescored [P/O] pending a provenance-compliant dataset

**The critical path changed today.** It is no longer "compute exact PPN γ,β" — it is: does this theory survive contact with its own solar-system solution? (Update, later 2026-09-12: with μ_std installed the answer at γ is **yes, structurally** — see item 3. The residue is β, α₁/α₂, and the λ_s bound.) Open items, most severe first:
1. **D7/D3 anomalous acceleration — RESOLVED NEGATIVELY 2026-09-12 (`TARGET_D7` §11).** SZ's higher-derivative screening does **not** save μ=x/(1+x). Three findings: (a) Babichev–Deffayet–Esposito-Farèse arXiv:1106.2538 already built this escape route (on TeVeS), and in doing so proved that the ghost conditions f′>0, 2sf″+f′>0 — this repo's own §5 conditions — force φ″(r)<0 and hence the constant ≈a₀ residual for *any* free function, so CLM-D7-08 is a theorem about the two-derivative sector, not an artefact of F_dual; (b) suppressing that residual to the solar-system bound while leaving galaxies unscreened requires a Vainshtein exponent p ≥ 2.34 (3.00 for 10³ M_⊙ systems), whereas the post-GW170817 Horndeski sector (G₂, G₃□φ, G₄ const) supplies at most p → 2⁻ — cubic Galileon at maximal r_V gains only a factor 4 and is still 1.4×10⁵ over bound; (c) the only operator that reaches p=3 is BDEF's explicit Riemann×(∇φ)²∇∇φ coupling, i.e. Horndeski G₄(X)/G₅, excluded by GW170817. **Branch B costs c_T=c, which is D7's strongest result. Branch A (μ=x/√(1+x²)) is the live route** — `AXIOMS_V2.lean:64`'s disjunction should collapse to the right disjunct. Residual `[O]`: a non-Horndeski aether-projected operator (q^{μν}∇_μ∇_νφ, A^μ) reaching p ≥ 2.34 with c_T=c is not formally excluded; that is the only remaining branch-B derivation. **Branch A rebuild underway 2026-09-12 (`TARGET_D1_SUPPLEMENT_MU_STD_REBUILD.md`):** exact 50-digit solve confirms μ_std clears the Mercury/Cassini bound by ~1300× (residual matches a₀²/(2ĝ) to 10 sig figs, vs. μ_dual's constant ≥a₀ residual — a 9-order-of-magnitude difference, not asserted but computed). Ghost-free conditions hold identically. **But D2's Padé[1/1] uniqueness proof does not apply to μ_std** (it's not a rational function) — nor does the Fisher-identity/Hamilgrangian-split machinery (CLM-12/13/14). Does the dual-channel construction *derive* x/√(1+x²), or is it adopted only because it survives the solar system? That gap, not RAR-fit survival, is now the sharpest open question. **Partially closed 2026-09-12 — `TARGET_D2_SUPPLEMENT_MU_STD_UNIQUENESS.md`:** μ_std *is* forced by a D2-shaped structural argument once D2's `{0,1}` Bernoulli channel is replaced by a `±1` **chiral** channel — rapidity conjugacy `dF/dψ=x²`, equivalently `F′²·ℐ_±(μ)=x⁴` with `ℐ_±=1/(1−μ²)`, yields `μ=x/√(1+x²)` uniquely with no rational ansatz, and `μ′(0)=1` selects the exponent exactly as in D2 Thm 9.3. It also recovers `F_std=½[x√(1+x²)−arsinh x]`, D2 §3's own object. This is a postulate swap (alphabet choice), not a derivation from the action — the covariant question (D2 Q3) is still `[O]`. That document also flags a **normalization error** (`F′=μ` instead of `F′=xμ`) in `TARGET_D1_SUPPLEMENT` §1/§3/§5; its §4 solar-system solve is unaffected.
2. **D5 cosmology — linear sector CLOSED 2026-09-12 (`TARGET_D5_COSMOLOGICAL_SECTOR.md`).** The 𝒦(𝒬) ghost-condensate sector is now specified (SZ Cosh function), the background solves in closed form via the shift-symmetry first integral 𝒦_𝒬=I₀/a³, and the Higgs-phase-duration problem closes because 𝒦_𝒬𝒬(𝒬₀)=2𝒦₂ is independent of the Cosh width 𝒵₀ — the quasistatic mass μ and the early-time equation of state are carried by different parameters, so μ⁻¹≳1 Mpc and w(10⁻⁴)≲0.02 are no longer in conflict. Derived in-house rather than quoted: w₀=3H₀²Ω₀/[2μ²(2−K_B)] ⇒ w₀≳1.1×10⁻⁸ vs w₀≲2×10⁻¹⁴, a 6.1×10⁵ gap; the quadratic 𝒦 gives c²_ad=2.5×10⁴ at a=10⁻⁴, hence Π~10⁴·δ in SZ's own pressure-contrast equation, destroying the CDM limit (no causality claim is made: c²_ad=dP̄/dρ̄ is a thermodynamic derivative, not a propagation speed). Cosh closes it over 2.5×10⁻⁸≪r≲2×10⁻² with \|ΔH/H\|≤3.6×10⁻³ vs ΛCDM. **Corroborated, not merely proposed:** SZ's own published Cosh parameters (Fig. 1 legend: K_B=0.5, 𝒬₀=0.1, 𝒦₂=7.5×10⁵, 𝒵₀=10⁻³) give r=10⁻², inside the window, with w(10⁻⁴)=9.5×10⁻³. A drift effect derived here and *not* reported by SZ — ρ̄a³ drifting logarithmically by ≈r·ln(2A/a³), = +5.34% for their run — appears to be the origin of the unexplained 3.98% Ω_ch² offset in their own caption. **The old 76×/2264× overgrowth is void, not screened**: 𝒴=q^{μν}∇_μφ∇_νφ is quadratic in perturbations, so a₀, μ(x) and λ_s do not enter linear cosmology at all and ξ≡G_eff/G=1 exactly (SZ say the same). Growth is CDM-like with a free-streaming cutoff at k≈1.8 Mpc⁻¹. **Not open in the literature:** SZ pose *and resolve* the Higgs-duration problem in one paragraph and validate Cosh/Exp in their own Boltzmann code — this corpus lacked the resolution, not the field. Remaining `[O]`, most severe first: (a) **non-linear AeST structure formation — no simulation exists**; (b) the (k,z) crossover where ℱ(𝒴,𝒬) switches on; (c) the μ²Φ² oscillatory regime vs the linear MPS at k~0.1–1 Mpc⁻¹; (d) a full Planck likelihood for r; (e) **the one item genuinely open in the literature, and not the one expected: SZ's published Cosh fit runs at μ⁻¹=10 kpc, a factor 100 below the μ⁻¹≳1 Mpc their own text requires for galactic MOND** — their cosmological and quasistatic sectors are not evaluated at the same parameter point. Honest cost: five cosmological parameters (λ_s, K_B, 𝒦₂, 𝒬₀, 𝒵₀) against ΛCDM's two, and Ω_c demoted to an integration constant. Also: AeST predicts w_DE=−1 exactly, so DESI DR1's evolving-w preference is neither predicted nor accommodated, and Geometrodynamica's (w₀,w_a)=(−0.831,−0.720) does **not** transfer.
3. **D3 PPN — γ CLOSED, β/α₁/α₂ the new residue (`TARGET_D3` §8, 2026-09-12).** γ_PPN=1 is now *derived*, not cited: every `g^{ij}`-dependent term in the AeST action is quadratic in the perturbations (7-entry enumeration of Σ_ij + sympy order-count), so the traceless `ij` Einstein equation is homogeneous at linear order, Φ=Ψ exactly, and lensing gives GR's `4G_N M_dyn/bc²` with no slip — **for every free function**. The mechanism is spatial isotropy of the AeST background (A^i=0, ∂_iφ̄=0); φ reaches g_00 linearly only through 𝒬₀≠0 (the Higgs phase) and carries g^{00}, never g^{ij}. So the swap F_dual→F_std is irrelevant to γ. Corroborated by Verwayen–Skordis–Złośnik arXiv:2304.05134 §3 verbatim. Residue, most severe first: (a) **α₁,α₂ still [O], but the obstruction is now named** — AeST's vector couplings (c₁=−c₃=K_B/2, c₂=c₄=0) sit on the c₁₂₃=0 "Maxwell" locus where Jacobson arXiv:0801.1547 §8 states the Foster–Jacobson PPN series is "evidently not applicable" (spin-0 aether speed = 0); naive substitution returns α₁=−2K_B and α₂=∞, which is a diagnostic, not a prediction. AeST fills that mode with the scalar, so a PPN series should exist, but no published AeST solution has a g_{0i} sector at all, so this needs new ab initio 1.5PN work. (b) **β [O]** — the free-function entry is suppressed by ε_J=2𝒴J″/J′=1/(1+x²)≲10⁻¹⁷ at Mercury (vs 1/(1+x)~10⁻⁹ for μ_dual), so μ_std cannot break β; the (λ_s,K_B) part is a real 2PN AeST calculation nobody has done. (c) **The evaluable constraint moved**: δg=(1+λ_s)³a₀²/2g_N (exact 50-digit solve at five λ_s) **grows as r²**, so Saturn binds at **50×**, not Mercury at 1251× (at the superseded a₀ = 1.116; at the live 1.1607 they are 46.7× and 1157×) — `TARGET_D1_SUPPLEMENT` §4.1's "~1300×" is the most favourable field point in the solar system and should not be quoted alone. That gives the corpus's **first upper bound on the tracking slope, λ_s = O(1)** — ≲2.7 by the Q₂ᵉᑫ route (2.6 at the live a₀), ≲2.2 by an independent perihelion-precession route (an earlier ≲ 1.0 reading is withdrawn: it required a 0.10 mas/cy ceiling, tighter than INPOP10a's own 1σ) (Saturn binds under both; the precession formula is self-checked by reproducing D7 §4.3's 1.52 arcsec/cy at n=0). Existence [D], number [C]. D7 §2.2 had λ_s wholly unfixed.
4. ~~D6 ghost-free re-verification — J''(𝒴)>0 under the corrected action, not yet checked.~~ **Closed at the symbolic level (TARGET_D1_SUPPLEMENT_MU_STD_REBUILD.md §5; TARGET_D6_D8_D9_SUPPLEMENT_MU_STD_REVALIDATION.md rows 9–10).** PR #349 adds Lean theorems for the full parameterized formulas J''(Y)>0 and J'(Y)+2YJ''(Y)>0 for Y>0, λ_s>0, ã₀>0; CI verification is pending. This is a scalar-sector positivity result, not a full spacetime stability theorem.
5. ~~D9 re-verification against `SkordisZlosnikEmbedding.lean` after the factor-of-2 fix.~~ **Closed by the live calculus modules** `SZStdEmbedding.lean` (`hasDerivAt_Jscaled`) and `AeSTParameterizedNormalization.lean` (`hasDerivAt_Jparam`): for Y>0 and ã₀>0, dJ/dY=λ_s μ_std(√Y/ã₀). The stale dual-branch `SkordisZlosnikEmbedding.lean` is not the live reference. This does not settle the separate covariant vector-equation discrepancy.
6. **D2 Padé necessity — superseded by a sharper problem.** D2's uniqueness proof (Theorem 9.1) was built specifically for the now-falsified μ_dual=x/(1+x). It does not apply to the surviving μ_std=x/√(1+x²) at all (not a Padé function). D2 is not just "necessity of Padé[1/1] unproven" anymore — it's "no structural derivation exists for the function this repo now needs." See `TARGET_D1_SUPPLEMENT_MU_STD_REBUILD.md` §2.
7. O1 horizon identification — the coincidence is real but its physical origin remains open; theory works without it.
8. **O4 — the 5.9σ claim is [X]-retracted (2026-09-12), so this item is no longer "get it to [P]".** Two independent defects: (a) it was extracted under the falsified μ_dual, and the μ_std re-run is INCONCLUSIVE at 2.06σ with the preference *reversed*; (b) the 20 points in `a0_of_z.py` are still hardcoded with no provenance or fetch script, flagged non-Gate-1-compliant by the repo's own `gate2_inference.py`. The provenance work remains necessary but is no longer sufficient: re-extracting a₀(z) under μ_std is the prerequisite for any re-claim, and the figure to withdraw wherever it still appears is 5.9σ, not to restore it.
9. ~~O6 CI automation~~ — **closed 2026-09-08.** `lean-gate` runs `verify_all_proofs.sh` on push/schedule/dispatch; 39/39 targets, gate list verified identical to lakefile roots. Residual is not the gate but the Mathlib cache endpoint's stall rate, which the daily cron now samples automatically (3/3 green so far) instead of via one-off manual walks.
