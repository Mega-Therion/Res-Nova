---
title: "AeST Spherical Condensate BVP Sweep & Covariant Variation Audit (Issue #214)"
date: 2026-11-28
author: "R.W. Yett"
status: "completed"
---

# AeST Spherical BVP Robustness Sweep & Covariant Action-to-Equation Audit (`Issue #214`)

**Epistemic Status:** `[D]` (SymPy 4D covariant tensor variation + coupled spherical two-field BVP integration); Lean 4 companions `[P]` (`AeSTWeakFieldCondensate.lean`, `AeSTParameterizedNormalization.lean`, `AeSTDiffeomorphismNoether.lean`). Branch selection and galactic-background nonlinear stability through the oscillatory regime remain `[O]`.

## 1. Covariant Static-Spherical & Metric-Basis Audit (`verify_aest_covariant_spherical_214.py`)

Verified symbolically from the Skordis–Złośnik action (`arXiv:2007.00082`, Eq. 5, signature `(-,+,+,+)`, `C = 2 - K_B`, `+S_m[g]`):
- **Non-vanishing `F_{rt}` and `J^r` (`[D]` / `AeSTWeakFieldCondensate.lean` `[P]`):** On `ds² = -e^{2Φ(r)}dt² + e^{2Λ(r)}dr² + r²dΩ²`, `A^μ = (e^{-Φ},0,0,0)`, exact calculation yields `F_{rt} = -e^Φ Φ'`, `J^r = e^{-2Λ} Φ'`, and conserved scalar flux `S^r = 2C r² e^{Φ-Λ}[Φ' - (1 + 𝒥'(𝒴))φ']` (`AEST_COVARIANT_VARIATION_214.json`).
- **Temporal Maxwell divergence (`[D]`):** `∇_α F^{αt} = e^{-Φ-Λ} r⁻² d/dr[r² e^{-Λ} Φ'] ≠ 0` whenever `Φ' ≠ 0`.
- **Off-shell metric-basis chain rule & connection tensor (`[D]` / `[P]`):** Direct 1+1D variational Euler–Lagrange derivatives confirm `T_{μν}|_{A^α} = T_{μν}|_{A_α} + 2 A_{(μ} E_{ν)}`, reconciling the fixed-`A^μ` Maxwell shift `ΔT^{(F)}_{μν}` and the integrated-by-parts `2C J^μ ∇_μ φ` connection tensor `C_{μν} = -2C ∇_α(A^α A_{(μ} ∇_{ν)} φ) + C ∇_α(A_μ A_ν ∇^α φ)`, as well as `+S_m[g]` (`G_{μν} = +8π G̃ T^m_{μν}`).
- **Parameterized `𝒥_std` calculus (`[P]`):** `AeSTParameterizedNormalization.lean` machine-checks `𝒥_std(𝒴) = 2λ_s ã₀² F_std(√𝒴/ã₀) ⇒ 𝒥_std'(𝒴) = λ_s μ_std(√𝒴/ã₀)` for arbitrary `λ_s > 0, ã₀ > 0`.

## 2. Boundary Sensitivity `p* ± 0.02` (`J_D9` Scalar-Channel vs `J_total` Kept Strictly Separate)

| Branch | `p*` | `ρ_cond = 0` Crossing (`p* ± 0.02`) | Nominal `5%` Lower Crossing | Sign Change Precedes `5%` Radius? |
|---|---:|---:|---:|:---:|
| `deep_mond_aa` | `4.819617086` | `225.25 – 232.60 kpc` | `333.24 kpc` | `True` |
| `J_D9` | `3.030506019` | `224.85 – 232.39 kpc` | `334.96 kpc` | `True` |
| `J_total` | `2.358114511` | `225.82 – 233.68 kpc` | `334.96 kpc` | `True` |

In every tested run across all three strictly separated constitutive branches, `ρ_cond(r)` crosses zero into negative condensate density (`~225–234 kpc` for `M_b = 1.156×10¹¹ M_☉`, `μ = 1 Mpc⁻¹`; analytic inflection scale `r_C(0) = 156.90 kpc`) **before** the nominal `5%` lower-crossing radius.

## 3. Verwayen, Skordis & Bœhm (2024, `arXiv:2304.05134`) `|Δ|` Transition Sweep

| `|Δ|` | Estimated `r_C` |
|---:|---:|
| `0.0` | `156.90 kpc` |
| `0.25` | `130.20 kpc` |
| `0.5` | `115.61 kpc` |
| `1.0` | `98.84 kpc` |
| `2.0` | `82.02 kpc` |
| `5.0` | `62.27 kpc` |
| `10.0` | `49.95 kpc` |
| `20.0` | `39.86 kpc` |

Leading total-mass scaling exponent verified: `d ln r_C / d ln M_b = 0.166667` (`1/6 = 0.166667`).

## 4. Extended Baryonic Profile Sweep (`M_b = 1.156×10¹¹ M_☉`, `a_h = 2 kpc`)

| Branch | Baryonic Profile | First `ρ_cond = 0` Radius | Enters Negative Condensate? |
|---|---|---:|:---:|
| `J_D9` | `point` | `228.61 kpc` | `True` |
| `J_D9` | `top_hat` | `228.61 kpc` | `True` |
| `J_D9` | `hernquist` | `228.41 kpc` | `True` |
| `J_D9` | `plummer` | `228.64 kpc` | `True` |
| `J_total` | `point` | `229.74 kpc` | `True` |
| `J_total` | `top_hat` | `229.71 kpc` | `True` |
| `J_total` | `hernquist` | `229.55 kpc` | `True` |
| `J_total` | `plummer` | `229.76 kpc` | `True` |

Exterior condensate zero-crossing radii agree across `point`, `top_hat`, `hernquist`, and `plummer` profiles at matched total mass (`< 0.3 kpc` spread at `r ~ 229–230 kpc`), while interior `r ≲ a_h` behavior differs by profile.

## 5. Reproduce

```bash
python3 02_galaxy_dynamics/verify_aest_covariant_spherical_214.py --self-test
python3 02_galaxy_dynamics/aest_spherical_bvp_sweep.py --self-test
python3 02_galaxy_dynamics/aest_spherical_bvp_sweep.py
```
