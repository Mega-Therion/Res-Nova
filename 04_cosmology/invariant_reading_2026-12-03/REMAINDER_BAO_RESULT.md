# Remainder on DESI DR2 BAO: the shape loses

Scored 2026-12-03 from `PREREG_REMAINDER.md`. That protocol is unchanged.
Machine record: `REMAINDER_BAO_RESULT.json`, written by `run_remainder_bao.py`.
Tier of this test: [D]. No tier promotion. ρ_Λ is not derived. Ω_Λ = ln 2 was not an input.

## What was compared

Thirteen DESI DR2 BAO distances, the same files and the same Aubourg et al. (2015) eq. 16 sound horizon as the November O3 run. No supernova sample. No CMB likelihood.

Three flat models, with (Ω_m, h, ω_b) refit under each one:

- w = −1, which is ν = 0.
- The named remainder, ρ_Λ(z) = ρ_Λ0 [1 + ν (E_baseline(z)² − 1)]. E_baseline is the flat w = −1 expansion, including the small radiation term the parent distance code already carries. ν is one amplitude. It is not a free w(z).
- A free (w₀, wₐ) slope. That slope is the bar. It is not itself a win.

The scorer treats an improvement of 0.001 or less as no improvement, because ν = 0 sits inside the remainder search, so the minimum can undercut w = −1 by optimizer noise.

## Result

| Model | χ² | What moved |
|---|---:|---|
| w = −1 | 10.282 | Ω_m = 0.2972, h = 0.742, ω_b = 0.0300 |
| remainder | 10.281 | ν = −0.0508, improvement 0.00075 |
| free (w₀, wₐ) | 5.618 | w₀ = −0.180, wₐ = −2.710, improvement 4.663 |

Verdict under the written rule: **LOSES**. The density per volume stays a constant after this nullification.

The remainder's χ² is lower than w = −1 by 0.00075. That is under the 0.001 floor, and it is far under the free slope's improvement of 4.66. Either reading leaves the constant in place. A 0.0008 drop does not make ν the disturbance.

## The fit is flat in the baryon density

ω_b for w = −1 and for the remainder sits on the upper edge of the box inherited from the CMB+supernova fitter (0.015, 0.030). The free slope sits on the lower edge. Along that edge the BAO χ² barely moves:

| ω_b held fixed | best h | χ²(w = −1) |
|---:|---:|---:|
| 0.018 | 0.649 | 10.285 |
| 0.02237 | 0.687 | 10.283 |
| 0.030 | 0.742 | 10.282 |
| 0.050 | 0.848 | 10.279 |

Holding ω_b at 0.02237, the parent code's Planck validation value, and refitting the rest gives the same decision: remainder improvement 0.00089 at ν = −0.051, free-slope improvement 4.665 at (w₀, wₐ) = (−0.180, −2.711). h in this table is the trade against r_d. It is not a new H₀.

Holding the w = −1 background fixed, |ν| = 0.05 raises χ² from 10.28 to about 20. Letting Ω_m and h move brings that χ² back. The distances do not ask for this remainder. They also do not, on these thirteen points, pin ν to a tight zero once the background is free. The decision rule only asked whether the shape improves the fit. It does not.

## What this leaves standing

The constant reading of ρ_Λ survives this shape. The shape was the disturbance candidate named in `ASSEMBLY.md`. On these distances it adds nothing the constant does not already provide. The reason the reading is constant stays [O]. Canon is unchanged.
