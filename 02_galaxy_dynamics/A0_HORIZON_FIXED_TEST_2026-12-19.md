# A0 horizon fixed test — can the pipeline absorb the 2π gap?

**Date:** 2026-12-19 · **Script:** `a0_horizon_fixed_test.py` · **Artifact:** `A0_HORIZON_FIXED_TEST_2026-12-19.json`
**Question (RY):** the measured μ_std a₀ = 1.1607e-10 sits ~11% above the theoretical cH₀/2π = 1.0421e-10 (H₀=67.4). Does the gap live in the measurement pipeline — distance scale, inclination deprojection, M/L priors — rather than in the physics? Reverse the gap: fix a₀ at the horizon value and work backwards.

## Method

Reuses `a0_measure.py`'s own machinery unchanged (`load`, `chi2`, `profile`, `BASE` config): 171 galaxies, 3375 rotation-curve points, τ(g) = ½+√(¼+a₀/g) dual-channel model, per-galaxy nuisance fit over [Y_d, (Y_b), f_d, Δi] with published-prior fallbacks (10% distance, 5° inclination — no external metadata CSV in this checkout, same as the documented fallback).

Two measurements:

1. **χ²(a₀) curve** (40-point log grid, 4e-11–3e-10): best-fit, χ² at the horizon value, χ² at the measured value.
2. **Nuisance pulls at fixed a₀**: with a₀ held at cH₀/2π vs at best-fit, the per-galaxy fit returns distance factor f_d and inclination offset Δi. A pipeline-absorption signature requires f_d pulled *coherently* away from 1.0.

## Results

### χ²(a₀)

| a₀ | χ² | Δχ² vs min |
|---|---|---|
| best-fit 1.124e-10 (grid) | 15198.1 | 0 |
| measured-region grid pt 1.184e-10 | 15202.8 | 4.8 |
| horizon-region grid pt 1.0675e-10 | 15206.3 | 8.3 |

Grid quantization caveat: the nearest grid point to the true A0_HORIZON = 1.042115e-10 is 1.0675e-10 (+2.4%); the true Δχ² at the exact horizon value is somewhat larger than 8.3. χ²_min ≈ 15200 on 3375 points means intrinsic scatter dominates; the a₀ constraint comes from the RAR *shape*, and the data prefer the higher a₀ only mildly — not decisively.

### Nuisance pulls

| | f_d median | f_d mean | f_d std | frac \|f_d−1\|>1σ | Δi median | frac \|Δi\|>1σ |
|---|---|---|---|---|---|---|
| a₀ = cH₀/2π | 0.984 | 1.011 | **0.166** | 41.5% | −0.81° | 44.4% |
| a₀ = best-fit | 0.972 | 0.997 | 0.161 | 45.0% | −1.47° | 48.0% |

## Verdict

**The per-galaxy pipeline cannot absorb the gap.** At fixed horizon a₀ the fitted distance factors scatter with 16.6% std and median 0.984 — there is no coherent ~7% pull. Published distance/inclination errors are independent across galaxies, so no combination of per-galaxy systematics can mimic a uniform shift; ~half the galaxies already pull >1σ at *best* fit, which is the nuisance parameters doing their ordinary job, not a hidden signal.

**But there is exactly one coherent lever, and it is the channel RY intuited.** 97 of 171 galaxies (the Hubble-flow sample) take distances from a single H₀=73 km/s/Mpc zero point. Rescaling that zero point shifts every flow-galaxy distance *together* — a genuinely coherent pipeline move. It has already been quantified and exploited: treatment T2 (flow distances rescaled to Planck 67.4) gives a₀ = 1.075e-10, closing roughly two-thirds of the gap to the horizon value. The residual ~3% is the live question: either the remaining distance zero-point (Hubble-tension territory, genuinely contested) or real residual physics.

**Status: PARTIAL CONFIRMATION.** "The gap lives in how the light is interpreted" is correct in the precise sense that the *only* channel large enough is the distance-scale zero point — which is an interpretation choice about the distance ladder, not a property of any single galaxy's optics. What the test kills is the stronger version (per-galaxy pipeline systematics, inclinometers, M/L priors): they scatter, they do not conspire.

## Next rungs this opens

- **Zero-point scan**: treat the flow-sample H₀ as a free coherent parameter alongside a₀ — does a (H₀_flow, a₀) degeneracy direction pass through (67.4, cH₀/2π)? If yes, the gap is *exactly* the Hubble tension viewed from the galaxy side — a publishable cross-check.
- The 3% residual after T2 is inside the quoted systematics; a dedicated treatment of the 78 non-flow galaxies (TRGB/Cepheid/SN distances, all *independent* anchors) isolates whether the residual is flow-only.
