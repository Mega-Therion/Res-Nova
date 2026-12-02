# Pre-registration: attacks on the three selection postulates (2026-12-01)

Written and committed before any of the computations below were run (Claude Code CLI, at RY's request).
Each test states its single target, its tolerance, and what counts as a pass. All of them are [O] until run.

## P1: Koide phase = Koide weight ÷ 3 (postulate B), out-of-sample in the quark sectors
- **Hypothesis H1.** For every charged-fermion triplet, the Brannen phase satisfies δ_f = Q_f / 3.
- **Phase definition.** δ_f = arg F1, with F1 = Σ_n √m_n ω^(−n), ω = e^(2πi/3), and the generation assignment heavy → n=0, light → n=1, middle → n=2 (the lepton convention, which gives δ_ℓ ≈ 2/9). Q_f = Σ m / (Σ √m)².
- **Data.** Running masses at μ = M_Z from Xing–Zhang–Zhou 2008 (arXiv:0712.1419), central values with quoted 1σ errors: u 1.27(+0.50/−0.42) MeV, d 2.90(+1.24/−1.19) MeV, s 55(+16/−15) MeV, c 0.619(84) GeV, b 2.89(9) GeV, t 171.7(3.0) GeV. Errors are propagated by Monte Carlo (10⁵ draws, Gaussian, truncated at m > 0).
- **Pass.** |δ_f − Q_f/3| ≤ 2σ in BOTH the up and the down sectors. Anything else is a fail.
- **In-sample record (not a test).** Leptons with pole masses.

## P2: Kähler-ray invariant (postulate A)
- **Search.** For each of the 88 database survivors, solve all slopes κ_a(t) = 0 on the positive orthant t_i > 0, projectivized.
- **Invariant.** c(t) = Σ t_i / (√h11 · ‖t‖), the cosine of the angle to the democratic class.
- **Single target.** c = 1/√2 (the 45° of Koide and the chiral floor), tolerance ±1%.
- **Selective pass.** Exactly one model, or one CICY, has its whole zero-slope locus inside the band. A positive-dimensional locus that merely crosses the band does not count.

## P3: Essence 2×3×4 (postulate A)
- **Count.** Survivors with freely acting group order |Γ| = 2, 3 net families, and h11(cover) = 4.
- **Selective pass.** The count is ≥ 1 and picks a single CICY.

## Deductive (no pre-registration needed)
- **P4.** Postulate C reduced to Postulate R (Gudermannian equivalence), in Lean.
- **P5.** μ_std as the ratio of the Minkowski Unruh temperature to the de Sitter one, in Lean, plus a scale table.
- **P6.** Exhaustive family-universal Z2 no-go for forbidding μ, and existence of Z4^R, in Lean.
