---
title: "Candidate nu_6 Total-Law Covariant Pass-3 Closure Record (Issue #187)"
date: 2026-11-28
author: "R.W. Yett"
status: "completed-not-adopted"
---

# Candidate `ν_6` Total-Law Covariant Pass-3 Closure Record (`Issue #187`)

**Overall Route 1B Verdict:** `FAIL` (Criterion 5 SPARC sharp-law penalty decisive across all admissible `0 < λ_s < 2.5559`; candidate `ν_6` / `𝒥_{6,\mathrm{tot}}` is **NOT adopted**).
**Governing Scope (`2026-11-21`):** Under [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](../../02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md) (Erratum `E-16`) and [`OUTSIDE_GALAXIES.md`](../../OUTSIDE_GALAXIES.md), `μ_std(x) = x/√(1+x²)` with measured `a₀` remains the canonical galaxy law scored on galaxies, and ordinary Newtonian gravity and GR govern the high-acceleration regime (local, solar-system, and intra-galactic interior). Candidate `ν_6(y) = (1 + y⁻³)^{1/6}` is evaluated here strictly to close all 7 Pass-3 criteria of Issue `#187` with reproducible repository code and zero post-hoc tuning.

---

## 1. Seven-Criterion Pass-3 Gate Summary

| Criterion | Scope | Status | Evidence / Artifact |
|---|---|:---:|---|
| **1. `𝒥_{6,\mathrm{tot}}` Mirror & Reproducibility** | Parametric action construction, SymPy/SciPy verifier, JSON receipt, SHA-256 | **PASS** `[D]` | [`verify_nu6_pass3_closure.py`](verify_nu6_pass3_closure.py), [`NU6_PASS3_CLOSURE_187.json`](NU6_PASS3_CLOSURE_187.json) |
| **2. Single-Action Covariant Field Equations** | Metric, vector, scalar, unit-constraint Euler–Lagrange equations + GHY boundary term | **PASS** `[D]` | `G̃ = (1 - K_B/2)Ĝ`, `Ĝ = η G_N`, `η = λ_s/(1+λ_s)` |
| **3. Spherical `ν_6` Anchor & `λ_s → 0` AQUAL Limit** | Exact `x(1) = φ^{1/6} = 1.08350588217385` (`φ = (1+√5)/2`) + non-spherical AQUAL limit | **PASS** `[P]`/`[D]` | `Nu6AndR3ScreeningBounds.lean` :: `nu6_golden_anchor_sixth` `[P]`; FV vs LGL rel. diff `1.03e-02` `[D]` |
| **4. `c_T = c`, `γ_PPN = 1`, Ghost/Gradient Stability** | `𝒥'_6 > 0`, `𝒥'_6 + 2𝒴𝒥''_6 = η y'(x)/s'(x) > 0`, `𝒥''_6 > 0` across `0 < λ_s < 2.5559101` | **PASS** `[P]`/`[D]` | `Nu6AndR3ScreeningBounds.lean` :: `nu6_yprime_sixth_le`, `nu6_single_valued_threshold_iff` `[P]` |
| **5. Preregistered SPARC Canonical Benchmark** | `171` galaxies (`3,375` points), matched Tier-0 / Tier-1 parameter ledger (`1,000` bootstrap resamples) | **FAIL** `[D]` | Tier-0 median `12.863` (`Δ = +2.265`), Tier-0 agg `111.368` (`Δ = +29.281`), Tier-1 agg `8.156` (`Δ = +2.117`) |
| **6. Completed Two-Channel AeST EFE / Cassini `Q₂`** | Independent 2D FV-Newton + LGL-Spectral BVP solvers across `λ_s ∈ {0.1, 0.5, 1.0, 2.0}` | **PASS_AT_LAMBDA_0P1_ONLY** (`λ_s=0.1, 0.5` PASS; `1.0` INCONCLUSIVE; `2.0` FAIL) `[D]` | Park et al. (2026) `2σ` band `[-2.0, +5.2] × 10⁻²⁷ s⁻²` |
| **7. Overall Gate Record & Non-Adoption** | Conjunction of Criteria 1–6 under zero post-hoc parameter tuning | **FAIL (NOT ADOPTED)** | `μ_std` retained on galaxies; `ν_6` remains retired from adoption |

---

## 2. Exact Constitutive & Stability Bounds (`[P]` + `[D]`)

For the sharp `p = 6` family `μ_6(x) = x/(1 + x⁶)^{1/6}`, `y(x) = x²/(1 + x⁶)^{1/6}`, `s(x) = x - η y(x)` (`η = λ_s/(1 + λ_s)`):
- **Maximum slope (`[P]`):** `y'(x)` attains its unique global maximum on `(0, ∞)` at `x_* = (2/5)^{1/6} = 0.858374218932557`, where
  $$M_6 = y'(x_*) = \frac{12 \cdot 2^{1/6}}{7^{7/6}} = 1.3912500682303912, \qquad M_6^6 = \frac{5{,}971{,}968}{823{,}543}.$$
  Machine-checked via exact polynomial factorization `5971968(1+t)⁷ - 823543 t(2+t)⁶ = (5t - 2)² P_5(t) ≥ 0` in [`05_lean_formalization/Nu6AndR3ScreeningBounds.lean`](../../05_lean_formalization/Nu6AndR3ScreeningBounds.lean) (`nu6SlopeGap_factorization`, `nu6_yprime_sixth_le`, `nu6_yprime_sixth_eq_iff` `[P]`).
- **Single-valuedness & elliptic stability ceiling (`[P]`):** `s'(x) = 1 - η y'(x) > 0` for all `x > 0` if and only if
  $$0 < \lambda_s < \lambda_{s,\max}^{(6)} = \frac{1}{M_6 - 1} = 2.555910097403845$$
  (`nu6_single_valued_threshold_iff` `[P]`). At `λ_s = 2.6 > λ_{s,max}^{(6)}`, `s'(x_*) = -4.7917 × 10⁻³ < 0` (constitutive fold confirmed `[D]`).
- **Spherical golden-ratio anchor (`[P]`/`[D]`):** At `y = 1`, `x(1) = ((1 + √5)/2)^{1/6} = 1.083505882173848` (`nu6_golden_anchor_sixth` `[P]`; numerical inversion error `≤ 4.44 × 10⁻¹⁶` across `λ_s ∈ {0.1, 0.5, 1.0, 2.0}`, global inversion error `< 6.56 × 10⁻¹⁵` on `y ∈ [10⁻³, 10³]`, Gauss hypergeometric `_2F_1` vs `quad` agreement `2.89 × 10⁻¹⁶` `[D]`).
- **Route 1A scalar-channel defect (`[D]`):** Setting `𝒥'_6 = λ_s μ_6(√𝒴/ã₀)` instead of `𝒥'_{6,\mathrm{tot}}` misses the spherical `ν_6` law at finite `λ_s = 1, y = 1` by `38.56%` (`0.385597`).

---

## 3. Completed Two-Channel Axisymmetric EFE / Cassini `Q₂` (`[D]`)

Evaluated at fixed `a₀ = 1.1607 × 10⁻¹⁰ m s⁻²` against the Park et al. (2026) `2σ` window `[-2.0, +5.2] × 10⁻²⁷ s⁻²` (`1.6 ± 1.8 × 10⁻²⁷ s⁻²` `1σ`) using two independent solvers (`fv_newton` 2D finite-volume Newton–Raphson and `lgl_spectral_bvp` Legendre–Gauss–Lobatto spectral-radial BVP, both Richardson-extrapolated):

| `λ_s` | `g_e` (`10⁻¹⁰ m s⁻²`) | `Q₂` FV-Newton (`10⁻²⁷ s⁻²`) | `Q₂` LGL-Spectral (`10⁻²⁷ s⁻²`) | Solver `|ΔQ₂|` (`s⁻²`) | Park 2026 `σ` | Cell Verdict |
|---:|---:|---:|---:|---:|---:|:---:|
| `0.1` | `1.90` | `4.8009` | `4.8118` | `1.09e-29` | `+1.78σ` | **PASS** |
| `0.1` | `2.40` | `2.5034` | `2.5128` | `9.39e-30` | `+0.50σ` | **PASS** |
| `0.5` | `1.90` | `5.0063` | `5.0138` | `7.48e-30` | `+1.89σ` | **PASS** |
| `0.5` | `2.40` | `2.6027` | `2.6087` | `6.02e-30` | `+0.56σ` | **PASS** |
| `1.0` | `1.90` | `5.3026` | `5.3039` | `1.32e-30` | `+2.06σ` | **INCONCLUSIVE** |
| `1.0` | `2.40` | `2.7454` | `2.7462` | `7.54e-31` | `+0.64σ` | **PASS** |
| `2.0` | `1.90` | `6.0571` | `6.0632` | `6.11e-30` | `+2.48σ` | **FAIL** |
| `2.0` | `2.40` | `3.1041` | `3.0976` | `6.54e-30` | `+0.83σ` | **PASS** |

*Note on `λ_s = 0.5`:* On unextrapolated coarse FV grids (`5.248 × 10⁻²⁷ s⁻²`), `λ_s = 0.5` straddled `5.20 × 10⁻²⁷ s⁻²` (`BLK-685`), whereas Richardson-extrapolated FV (`5.006 × 10⁻²⁷`) and LGL (`5.014 × 10⁻²⁷`) converge `~3.6%` inside the `2σ` cap (`+1.89σ`), clearing the `3 × σ_num` margin. At `λ_s = 1.0, g_e = 1.90 × 10⁻¹⁰`, `Q₂ = 5.303 × 10⁻²⁷ s⁻²` sits `+1.03 × 10⁻²⁸ s⁻²` above `5.20 × 10⁻²⁷` (within `2 × σ_num` of the boundary, hence `INCONCLUSIVE`).

---

## 4. Preregistered SPARC Benchmark (`171` Galaxies, `3,375` Points, `1,000` Bootstrap Resamples) (`[D]`)

| Model / Branch | Free Params (`k`) | Tier-0 Median `χ²_ν` | Tier-0 Agg `χ²/dof` | Tier-1 Median `χ²_ν` | Tier-1 Agg `χ²/dof` | Batch-1A Gate |
|---|---:|---:|---:|---:|---:|:---:|
| **`ν_6` / `𝒥_{6,\mathrm{tot}}` (`a₀ = 1.1607e-10` fitted)** | `0` (T0) / `374` (T1) | **`12.863`** | **`111.368`** | **`3.671`** | **`8.156`** | **FAIL** |
| **`ν_6` / `𝒥_{6,\mathrm{tot}}` (`a₀ = 1.0422e-10` derived)** | `0` (T0) / `374` (T1) | **`12.656`** | **`126.722`** | **`3.764`** | **`8.252`** | **FAIL** |
| Canonical `G.O.D. μ_std` (`a₀ = 1.1607e-10`) | `0` (T0) / `374` (T1) | `11.077` | `93.647` | `3.360` | `6.088` | Baseline |
| Matched `MOND μ_std` (`a₀ = 1.20e-10`) | `0` (T0) / `374` (T1) | `9.935` | `78.946` | `3.412` | `6.035` | Baseline |
| Matched `NFW` (unconstrained `c`) | `716` (T1) | — | — | `1.921` | `4.582` | Baseline |
| Matched `NFW` (cosmological `c–M` prior) | `716` (T1) | — | — | `5.623` | — | Baseline |

At `a₀ = 1.1607 × 10⁻¹⁰ m s⁻²`, `ν_6` degrades Tier-0 aggregate `χ²/dof` by `+29.281` (`95%` bootstrap CI `[+13.00, +50.08]`) and Tier-1 aggregate `χ²/dof` by `+2.117` (`95%` bootstrap CI `[+0.92, +3.56]`) relative to `ν_2` (`μ_std`), decisively failing Batch-1A (`|Δχ²_red| < 1`).

---

## 5. Reproduce

```bash
# Fast offline gate (< 2s, no SPARC directory required):
python3 06_foundations/nu6_total_embedding/verify_nu6_pass3_closure.py --self-test

# Full Pass-3 suite (writes NU6_PASS3_CLOSURE_187.json):
SPARC_DATA_DIR=/path/to/sparc_data python3 06_foundations/nu6_total_embedding/verify_nu6_pass3_closure.py
```
