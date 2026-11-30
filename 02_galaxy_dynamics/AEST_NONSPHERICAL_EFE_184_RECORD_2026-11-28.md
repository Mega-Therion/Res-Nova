---
title: "Axisymmetric Two-Derivative AeST and AQUAL External-Field Closure Record (Issue #184)"
date: 2026-11-28
author: "R.W. Yett"
status: "completed"
---

# Axisymmetric Two-Derivative AeST & AQUAL External-Field Closure Record (`Issue #184`)

**Epistemic Status:** `[D]` (independent two-solver axisymmetric BVP convergence + scaling diagnostics).
**Governing Scope (`2026-11-21`):** Under [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](GALAXY_LAW_SCOPE_2026-11-21.md) (Erratum `E-16`) and [`OUTSIDE_GALAXIES.md`](../OUTSIDE_GALAXIES.md), `μ_std(x) = x/√(1+x²)` with measured `a₀` is the galaxy law (Block 3) scored on galaxies, and ordinary Newtonian gravity and GR govern the high-acceleration regime (local, solar-system, and intra-galactic interior) (Block 2). Solar-system Cassini `Q₂` values computed below are out-of-domain extrapolations / specific two-derivative, mass-term-negligible AeST constitutive ansatz measurements (`J_D9`, `J_total`) and pure non-relativistic AQUAL `ν_6` checks; they are **NOT** a gate on or failure of `μ_std`, and all inputs are fixed in advance without post-hoc retuning.

---

## 1. Exact Action, Conventions, & Boundary Conditions

In quasistatic aligned-aether Skordis–Złośnik AeST (`arXiv:2007.00082`, Eq. 5–6; `TARGET_D7_COVARIANT_COMPLETION.md` §2) around a solar point mass `GM_☉ = 1.32712 × 10²⁰ m³ s⁻²` embedded in a uniform galactic external field `g_e ê_z` with negligible condensate mass term (`(m r_M)² ~ 1.2 × 10⁻¹⁵`), matter feels `Φ = Φ̂ + φ`:
1. **Linear Newtonian channel:** `∇²Φ̂ = 4π Ĝ M_☉ δ³(x)`, `Ĝ = η G_N`, `η = λ_s/(1 + λ_s)`, carrying pure `ℓ = 0` + `ℓ = 1` and identically zero tidal quadrupole (`Q₂(Φ̂) ≡ 0`).
2. **Nonlinear scalar channel:** `∇·[𝒥'(|∇φ|²)∇φ] = 4π Ĝ M_☉ δ³(x)` with exact asymptotic external-field split `[1 + 𝒥'(a₀² s_e²)] s_e = g_e/a₀`, `-∇φ → a₀ s_e ê_z` as `r → ∞`, and `-∇φ ~ (1 - η)GM_☉ x/r³` as `r → 0`.
3. **Constitutive branches (never merged):**
   - `J_D9` (scalar-channel `μ_std`): `𝒥'(a₀² s²) = λ_s μ_std(s/(1 + λ_s))` with `ã₀ = (1 + λ_s)a₀`.
   - `J_total` (parametric spherical total-law `μ_std`, `AeSTTotalScalarCorrespondence.lean` `[P]`): `𝒥'(a₀² s(x)²) = η μ_std(x)/(1 - η μ_std(x))`, `s(x) = x(1 - η μ_std(x))`.
   - `nu_6_aqual` (non-relativistic single-potential AQUAL reference): `∇·[μ_6(|∇Φ|/a₀)∇Φ] = 4π G_N M_☉ δ³(x)` with `μ_6(s) = s/(1 + s⁶)^{1/6}`.
4. **Observable (`r_ex = 0.01 r_M`, Hees et al. 2014 Eq. 6; Park et al. 2026 `2σ` band `[-2.0, +5.2] × 10⁻²⁷ s⁻²`):** `Q₂ = -3 c₂ a₀ / r_M`, `q_Milgrom = 2 c₂`.

---

## 2. Two Genuinely Independent Discretizations & Three-Grid Convergence (`g_e = 1.90 × 10⁻¹⁰ m s⁻²`, `a₀ = 1.1607 × 10⁻¹⁰ m s⁻²`)

- **Solver A (`solve_fv_newton`):** 2D conservative Finite-Volume damped Newton–Raphson on `(ln r, cos θ)` with an explicit origin potential unknown `u_origin` and exact graph-colored sparse Jacobian solved via `scipy.sparse.linalg.spsolve` (`‖R‖_∞ < 10⁻¹⁰`).
- **Solver B (`solve_multipole_galerkin`):** Legendre-multipole Galerkin spectral-radial solver (`P_ℓ(cos θ)` Gauss–Legendre quadrature + radial tridiagonal `solve_banded` accelerated by `newton_krylov` `lgmres`).

| Branch | `λ_s` | FV `60×24` (`s⁻²`) | FV `120×48` (`s⁻²`) | FV `240×96` (`s⁻²`) | FV Diff Ratio | FV Rich. `Q₂` (`s⁻²`) | Galerkin Rich. `Q₂` (`s⁻²`) | Two-Solver Rel. Diff |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `J_D9` | `1.0` | `5.0385e-26` | `4.7534e-26` | `4.6828e-26` | `4.042` | `4.6593e-26` | `4.6595e-26` | **`3.46e-05`** |
| `J_total` | `1.0` | `2.5151e-26` | `2.3730e-26` | `2.3370e-26` | `3.943` | `2.3250e-26` | `2.3255e-26` | **`2.23e-04`** |
| `J_total` | `0.1` | `2.3067e-26` | `2.1861e-26` | `2.1533e-26` | `3.670` | `2.1424e-26` | `2.1430e-26` | **`3.12e-04`** |
| `nu_6_aqual` | — | `4.8628e-27` | `4.6921e-27` | `4.6692e-27` | `7.449` | `4.6615e-27` | `4.6649e-27` | **`7.30e-04`** |

**`J_D9` Normalization Reconciliation (`λ_s = 1.0, g_e = 1.90 × 10⁻¹⁰ m s⁻²`):** With the `TARGET_D7` §2.2 tracking scale `ã₀ = (1 + λ_s)a₀`, exact PDE scaling yields `Q₂(J_D9) = (1 + λ_s)² Q₂_AQUAL(s_e/(1 + λ_s)) = 4.6595 × 10⁻²⁶ s⁻²`. Substituting unscaled `a₀` directly inside `μ_std` yields `2.4962 × 10⁻²⁶ s⁻²` (and `(1 + λ_s)^{3/2} Q₂_AQUAL(s_e) = 3.458 × 10⁻²⁶ s⁻²`), accounting for historical unmirrored Block figures.

---

## 3. Full 20-Cell Parameter Sweep (`AEST_NONSPHERICAL_EFE_184.json`)

### 3A. Unscreened Two-Derivative AeST (`J_D9` & `J_total`, `a₀ = 1.1607 × 10⁻¹⁰ m s⁻²`) — `16 / 16 FAIL`

| Branch | `λ_s` | `g_e` (`10⁻¹⁰ m s⁻²`) | `s_e` | `Q₂` FV Rich. (`s⁻²`) | `Q₂` Gal. Rich. (`s⁻²`) | Solver Rel. Diff | `2026` Cassini `σ` | Verdict |
|---|---:|---:|---:|---:|---:|---:|---:|:---:|
| `J_D9` | `0.1` | `1.90` | `1.5144` | `2.4749e-26` | `2.4725e-26` | `1.00e-03` | `+12.85σ` | **FAIL** |
| `J_D9` | `0.1` | `2.40` | `1.9030` | `2.5835e-26` | `2.5872e-26` | `1.43e-03` | `+13.48σ` | **FAIL** |
| `J_D9` | `0.5` | `1.90` | `1.2413` | `3.6175e-26` | `3.6172e-26` | `7.42e-05` | `+19.21σ` | **FAIL** |
| `J_D9` | `0.5` | `2.40` | `1.5244` | `4.0735e-26` | `4.0788e-26` | `1.31e-03` | `+21.77σ` | **FAIL** |
| `J_D9` | `1.0` | `1.90` | `1.1037` | `4.6583e-26` | `4.6595e-26` | `2.50e-04` | `+25.00σ` | **FAIL** |
| `J_D9` | `1.0` | `2.40` | `1.3306` | `5.4726e-26` | `5.4784e-26` | `1.07e-03` | `+29.55σ` | **FAIL** |
| `J_D9` | `2.0` | `1.90` | `1.0020` | `6.1863e-26` | `6.1884e-26` | `3.46e-04` | `+33.49σ` | **FAIL** |
| `J_D9` | `2.0` | `2.40` | `1.1901` | `7.5065e-26` | `7.5124e-26` | `7.87e-04` | `+40.85σ` | **FAIL** |
| `J_total` | `0.1` | `1.90` | `1.5100` | `2.1460e-26` | `2.1430e-26` | `1.37e-03` | `+11.02σ` | **FAIL** |
| `J_total` | `0.1` | `2.40` | `1.8985` | `2.1740e-26` | `2.1770e-26` | `1.35e-03` | `+11.21σ` | **FAIL** |
| `J_total` | `0.5` | `1.90` | `1.1713` | `2.2280e-26` | `2.2257e-26` | `1.01e-03` | `+11.48σ` | **FAIL** |
| `J_total` | `0.5` | `2.40` | `1.4472` | `2.2366e-26` | `2.2391e-26` | `1.12e-03` | `+11.55σ` | **FAIL** |
| `J_total` | `1.0` | `1.90` | `0.9385` | `2.3257e-26` | `2.3255e-26` | `6.00e-05` | `+12.03σ` | **FAIL** |
| `J_total` | `1.0` | `2.40` | `1.1370` | `2.3131e-26` | `2.3152e-26` | `9.09e-04` | `+11.97σ` | **FAIL** |
| `J_total` | `2.0` | `1.90` | `0.7057` | `2.5103e-26` | `2.5137e-26` | `1.34e-03` | `+13.08σ` | **FAIL** |
| `J_total` | `2.0` | `2.40` | `0.8267` | `2.4607e-26` | `2.4627e-26` | `8.23e-04` | `+12.79σ` | **FAIL** |

### 3B. Pure Non-Relativistic AQUAL `ν_6` Reference (`model_level = nonrelativistic_AQUAL_only`) — `4 / 4 PASS` (Cassini only; SPARC fails in `#187`)

| `a₀` Label | `a₀` (`10⁻¹⁰ m s⁻²`) | `g_e` (`10⁻¹⁰ m s⁻²`) | `s_e` | `Q₂` FV Rich. (`s⁻²`) | `Q₂` Gal. Rich. (`s⁻²`) | `2026` Cassini `σ` | Verdict |
|---|---:|---:|---:|---:|---:|---:|:---:|
| `fitted` | `1.1607` | `1.90` | `1.6502` | `4.6352e-27` | `4.6650e-27` | `+1.70σ` | **PASS** |
| `fitted` | `1.1607` | `2.40` | `2.0720` | `2.5024e-27` | `2.4765e-27` | `+0.49σ` | **PASS** |
| `derived` | `1.0422` | `1.90` | `1.8310` | `2.9394e-27` | `3.0001e-27` | `+0.78σ` | **PASS** |
| `derived` | `1.0422` | `2.40` | `2.3053` | `1.6257e-27` | `1.5328e-27` | `-0.04σ` | **PASS** |

---

## 4. Reproduce

```bash
# Fast verification gate (< 8s):
python3 02_galaxy_dynamics/aest_nonspherical_efe.py --self-test

# Full 3-grid convergence + 20-cell axisymmetric sweep (writes AEST_NONSPHERICAL_EFE_184.json):
python3 02_galaxy_dynamics/aest_nonspherical_efe.py
```
