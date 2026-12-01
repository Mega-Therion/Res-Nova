# Attack on the three selection postulates: results (2026-12-01)

Pre-registration: `PREREG_POSTULATES.md`, committed at a8026eda before any test ran.
Tiers: [P] Lean-checked, [D] reproducible computation, [O] open, [X] tested and failed.

## Bottom line
- **Postulate C (why μ_std) is gone as a separate postulate.** It is exactly Postulate R ([P]). It also has a physical reading: μ_std is the ratio of the Minkowski Unruh temperature to the de Sitter one. The algebra is [P]; the physics is [O].
- **Postulate B (the Koide phase) is lepton-only.** "Phase = weight ÷ 3" fails for both quark sectors, by 5.4σ and 40.8σ ([X]). What remains of B is one CP-odd flavon phase.
- **Postulate A (which bundle) is still open.** Neither pre-registered ITT criterion selects a model ([X]). The new lead is that the μ-term needs at least a Z3^R or Z4 symmetry, and a plain Z2 can never do it ([P]).

## Results
| Test | Result | Tier | Files |
|---|---|---|---|
| **P4** C ⇔ R | With the chirality m = tanh ψ, "Fisher angle = slope angle" (arcsin m = arctan x) holds iff x = sinh ψ (the celerity), via the Gudermannian identity arcsin(tanh ψ) = arctan(sinh ψ). The celerity plus the AQUAL law F′ = x·μ_std gives d/dψ F = x², which is Postulate R. With Theorem A of `MuStdUniqueness.lean` (R plus normalization forces the celerity), C and R are one postulate. | [P] | `05_lean_formalization/PostulateReduction.lean` |
| **P5** temperature ratio | a/√(a²+a_H²) = μ_std(a/a_H) exactly, together with the reciprocity μ(x)² + μ(1/x)² = 1. So μ_std is T_Minkowski/T_deSitter, using the de Sitter–Unruh quadrature √(a²+a_H²) (Narnhofer–Peter–Thirring 1996; Deser–Levin 1997). Milgrom 1999 used the temperature *difference* and got a different μ; the *ratio* gives μ_std. Literature priority has not been checked. **Scale:** with the standard normalization, a₀ = cH predicts 6.5×10⁻¹⁰ (5.6× too large), or 5.4×10⁻¹⁰ with H_Λ. Only the thermal-period reading a_H = c/β = cH/2π lands on the measured 1.04–1.13×10⁻¹⁰ (H₀ 67.4–73). The canonical a₀ = 1.1607 corresponds to H₀ = 75.1. The 2π remains Gap 1. | algebra [P]; physics [O] | `PostulateReduction.lean`, `p5_unruh_scale.py` |
| **P1** δ = Q/3, out of sample | Leptons (in-sample): 0.4σ. **Down quarks: pull −5.4σ. Up quarks: −40.8σ.** FAIL as pre-registered. | [X] | `p1_phase_weight.py`, `P1_PHASE_WEIGHT.json` |
| **P1b** what can set δ | Full S3 allows only cos 3kδ, so 2/9 is never protected. Dropping the reflection (CP-odd couplings) gives V ∝ cos(3δ − φ), with its minimum at 3δ = φ + π. So δ = 2/9 ⇔ φ = 2/3 − π: Postulate B is one CP-odd flavon phase, lepton sector only. | [D] | `p1b_cp_phase.py` |
| **P2** Kähler-ray invariant | All 88 survivors have one isolated positive zero-slope Kähler point (26 distinct slope systems; local dimension 0). c ranges over 0.789–1.000, and the band 1/√2 ± 1% gets no hits. FAIL. Post-hoc observation, not a test: the 4 survivors on CICY 7487 sit at the exactly democratic point (c = 1). | [X] | `p2_kahler_ray_numeric.py`, `P2_KAHLER_RAY_NUMERIC.json` |
| **P3** essence 2×3×4 | Every survivor has h11 = 5, so the target h11 = 4 has no hits. FAIL. | [X] | `p3_essence_count.py`, `P3_ESSENCE.json` |
| **P6** μ-term symmetry | Exhaustive over family-universal charges. Working assignments as (ordinary, R): N=2 (0,0); N=3 (0,1); N=4 (2,4); N=5 (0,5); N=6 (4,8). A Z2 can never forbid μ while keeping the Yukawas and the Weinberg operator and killing dimension-4/5 proton decay and bilinear RPV. The smallest working symmetry is Z3^R (10, 5̄ ↦ 1; H ↦ 0, unique). Z4 works in both forms; Z4^R is the Lee et al. symmetry, with matter parity as its Z2. All 88 admit these charges by field type, so P6 does not select a model by itself. | [P] | `05_lean_formalization/MuTermDiscreteSymmetry.lean` |

## What is left, precisely
1. **Postulate R.** One shape postulate, now with a candidate physical origin: inertia ∝ T_M/T_dS. That identification and the 2π (Gap 1) are the open items.
2. **Postulate B.** One CP-odd flavon phase, 2/3 − π, in the lepton sector. The relation is not universal: the quarks do not follow it.
3. **Postulate A.** No ITT invariant tried tonight selects a bundle. The most promising next step is geometric: find which of the 88 Calabi–Yau models realize a Z3^R or Z4^R symmetry as an actual automorphism, with discrete anomaly cancellation. That is a real selection criterion, and it uses ITT's "three-fold"/"four-fold" language honestly. It needs the CICY automorphism data (`Symmetries` in sms202.m) and an anomaly computation.
