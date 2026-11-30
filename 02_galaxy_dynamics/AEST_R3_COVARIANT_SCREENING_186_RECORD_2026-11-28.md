---
title: "Covariant Screening Gate After C3 Mass-Term No-Go (Issue #186)"
date: 2026-11-28
author: "R.W. Yett"
status: "completed"
---

# Covariant Screening Gate After the C3 Mass-Term No-Go (`Issue #186`)

**Governing Scope (`2026-11-21`):** Under [`GALAXY_LAW_SCOPE_2026-11-21.md`](GALAXY_LAW_SCOPE_2026-11-21.md) (Erratum `E-16`) and [`OUTSIDE_GALAXIES.md`](../OUTSIDE_GALAXIES.md), `μ_std(x) = x/√(1+x²)` with measured `a₀` is the galaxy law scored on galaxies, while ordinary Newtonian gravity and GR govern the high-acceleration regime (local, solar-system, and intra-galactic interior). The calculations below evaluate specific covariant AeST screening mechanisms without post-hoc tuning and without treating solar-system extrapolations as failures of `μ_std`.

## 1. C3 Ghost-Condensate Mass-Term Arithmetic No-Go (`[X]` / `[P]`)

- Solar-system MOND radius: `r_M = √(GM_☉/a₀) = 0.03465 pc` (`~7,086 AU`), quadrupole formation zone `r_t ≈ 0.03 pc`.
- Galactic MOND lower bound on scalar Compton wavelength: `m⁻¹ ≥ 1 Mpc = 10⁶ pc`.
- Relative Helmholtz mass-term weight at `r_t = 0.03 pc`: `(m r_t)² = 9.00e-16 < 2 × 10⁻¹⁵` (machine-checked in `05_lean_formalization/Nu6AndR3ScreeningBounds.lean` :: `c3_mass_screening_suppression` `[P]`).
- Shortening `m⁻¹` enough to attenuate `Q₂` into the Cassini band requires `m⁻¹ ≈ 0.0174 pc` (`~3,300 AU`), which destroys galactic MOND across `1–50 kpc` disks (`[X]`).

## 2. Recomputed R1 Vainshtein Exponent (`[D]`)

- Verified against [`VAINSHTEIN_PREQ.json`](VAINSHTEIN_PREQ.json): Mercury precession requires `p_req = 1.8897` `[D]` (recomputed without the retired `5.7×10⁵` factor). Cubic Galileon `p = 1.5 < 1.8897` fails `[X]`.

## 3. Route R3 — Aether-Projected Spatial Operators (`c_T = c` `[D]` / `[P]`, First-Order `𝒴` K-mouflage `[X]`, Higher-Derivative `[O]`)

For the spatial projector `q^{μν} = g^{μν} + A^μ A^ν` on aligned-aether FRW/Minkowski (`A^μ = (1,0,0,0)`):
- ** Exact `c_T = c` & Stability:** `q^{00} = 0`, `q^{0i} = 0`, and `𝒴 = q^{μν}∇_μφ∇_νφ ≡ 0` identically on homogeneous `φ₀(t)` plus any transverse-traceless tensor wave `h_{ij}^{TT}` (`c_T² = 1` verified symbolically in SymPy `[D]` and trace orthogonality proved in `Nu6AndR3ScreeningBounds.lean` :: `r3_spatial_projector_tt_orthogonality` `[P]`).
- **Fixed-Input First-Order `ℱ_R3(𝒴)` Scan (`g_e = 1.90×10⁻¹⁰ m s⁻²`, `a₀ = 1.1607×10⁻¹⁰ m s⁻²`):**

| `s_scr / a₀` | `Q₂` (fine, `s⁻²`) | Grid Rel. Diff | `2026` Cassini `σ` | Cassini Band | Galactic Boost Suppression at `g_N = a₀` | Joint Unscreened Verdict |
|---:|---:|---:|---:|:---:|---:|:---:|
| `100.00` | `2.1556e-26` | `3.94e-03` | `+11.09σ` | `FAIL` | `0.0%` | `FAIL` |
| `10.00` | `2.1354e-26` | `3.96e-03` | `+10.97σ` | `FAIL` | `1.5%` | `FAIL` |
| `2.00` | `1.5604e-26` | `3.92e-03` | `+7.78σ` | `FAIL` | `25.0%` | `FAIL` |
| `1.00` | `8.8207e-27` | `3.61e-03` | `+4.01σ` | `FAIL` | `53.9%` | `FAIL` |
| `0.50` | `3.4447e-27` | `3.39e-03` | `+1.02σ` | `PASS` | `80.4%` | `FAIL` |

- **Structural Reason (`[X]` for `ℱ(𝒴)` K-mouflage):** Because the solar-system EFE saddle/quadrupole zone at `r ~ r_M ≈ 7,086 AU` has `|∇φ| ~ g_e ≈ 1.64 a₀`, it sits at the **exact same gradient invariant `𝒴 ~ a₀²`** as galactic rotation curves! Any single-invariant `ℱ(𝒴)` modification strong enough to screen `Q₂` at `r_M` suppresses galactic MOND by `>70%` `[X]`. Only curvature/tidal/Vainshtein second-derivative aether-projected operators (`q^{αβ}∇_α∇_βφ`, distinguishing `r_M⁻¹ ~ (7000 AU)⁻¹` from `(10 kpc)⁻¹` via `∇²φ` rather than `|∇φ|`) remain `[O]`.

## 4. Reproduce

```bash
python3 02_galaxy_dynamics/aest_r3_covariant_screening_gate.py --self-test
python3 02_galaxy_dynamics/aest_r3_covariant_screening_gate.py
```
