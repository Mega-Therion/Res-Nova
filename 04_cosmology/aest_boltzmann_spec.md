# AeST Boltzmann baseline — specification
**Date:** 2026-12-20 · status: spec complete; dependency absent on this box (BLOCKED_DEPENDENCY path armed)

## Purpose

Connect the explicit ℱ(𝒴,𝒬) ∈ 𝔽* (`exploration/F_STAR_EXPLICIT_CONSTRUCTION_2026-12-18.md`) to linear cosmological observables: C_ℓ^{TT,TE,EE} and P(k) vs Planck 2018 ΛCDM. This is the theory's decisive CMB-shaped test — the background fits (C1/C2 of PAPER_CORE) say nothing about perturbations; the acoustic peak structure does.

## Parameter mapping: 𝔽* → AeST-CLASS / hi_class

AeST-CLASS (Skordis & Złośnik 2021, arXiv:2106.12378; public fork of hi_class) takes:

| AeST-CLASS input | Meaning | 𝔽* source |
|---|---|---|
| `Omega_AeST` / initial scalar density | CDM-slot occupation of the oscillating condensate | joint window w₀ ~ 3×10⁻⁸–10⁻⁷, r ~ 10⁻³–3×10⁻³ (KQ_AEST_BACKGROUND_FIT) |
| `m_AeST` (mass μ) | oscillation frequency of the condensate | μ⁻¹ ~ 1–1.8 Mpc window |
| `K_B` | aether coupling | \|K_B\| ≲ 5×10⁻⁵ (c_T=c + PPN); baseline: saturate at 5×10⁻⁵ and 0 for sensitivity |
| `lambda_s` | tracking slope | galactic normalization — the one parameter tying galaxies to cosmology |
| ℱ functional form | the free function | the explicit 𝔽* member, entered as the code's `F(y,q)` hook |

## The 𝒴 → 0 cutoff requirement (blocking, documented before any run)

lim_{𝒴→0} ℱ_𝒴𝒴 = ∞ for any member reproducing deep-MOND scaling — the O1/O3 wall in computational form. In the Boltzmann code this divergence is hit exactly on the FLRW background, where 𝒴 ≡ 0 identically (homogeneous field ⇒ no spatial gradient). Consequences:

1. The unregularized ℱ cannot be fed to the perturbation equations as-is: coefficients of the linear system diverge on the background.
2. AeST-CLASS handles this via an internal smoothing/cutoff prescription near 𝒴=0; **the prescription is part of the model and must be recorded as such** — it is precisely the physics the O1/O3 wall says we do not yet understand.
3. Therefore every output of this pipeline carries the caveat: results are conditional on the cutoff prescription, which is a regulator, not derived physics.

This is not a defect of the pipeline — it is the pipeline making the wall visible. Sensitivity runs over cutoff strength are a required part of the baseline, not an optional extra.

## Required outputs

- C_ℓ^{TT,TE,EE} over ℓ ∈ [2, 2500], residual vs Planck 2018 ΛCDM best-fit, plotted and tabulated as JSON receipt
- P(k) over k ∈ [1e-4, 1] h/Mpc, same treatment
- cutoff-sensitivity table (3 cutoff strengths × 2 K_B values)
- frozen receipt `04_cosmology/AEST_BOLTZMANN_BASELINE.json` with exact code version (git sha of the CLASS fork), input file, and checksums

## Honest scope note

This baseline is the *linear* perturbation test. It does not use, and does not wait on, the nonlinear integrator (PR #528) — nonlinear stability analysis is orthogonal input. No dependency, per the plan's open question 3 resolution.
