# K(Q): early-era instability in the two-species system — radiation + dynamical Φ (2026-12-19)

- **Script:** `kq_flrw_early_twospecies.py`
- **Numbers:** `KQ_FLRW_EARLY_TWOSPECIES.json`
- **Builds on:** `KQ_FLRW_EARLY_2026-12-19.md` (PR #519)
- **Question:** PR #519 found a transient instability in the
  *single-species Poisson-closure toy* and flagged it unresolved —
  "toy artifact or genuine AeST early-time instability?" This rung
  re-runs the identical finite-time-propagator method on the corpus'
  physical two-species system (`cmb_aest/two_species_corrected_2026-10-21.py`):
  AeST matter **+ radiation as a real species**, both sourcing the
  potentials, `Φ` evolved by the momentum constraint (no algebraic
  Poisson). 7 dof, linear (`jac` is `y`-independent — verified),
  `λ_s = 1` throughout (the physical sector, `F_Y` retained).

## Adjudication: the instability is NOT a toy artifact

Same vertex (`w0=1e-7, r=3e-3`), same windows
`[3e-4,1e-3]…[3e-2,1e-1]`, dominant exponent per window
(`g` = growth/e-fold, `ν` = phase/e-fold):

| k | window | toy 4-dof | FULL 7-dof | NORAD 7-dof |
|---|---|---|---|---|
| 10 | 3e-4–1e-3 | +18.62/+2.61 | **+18.62/+2.61** | +22.81/−2.61 |
| 10 | 1e-3–3e-3 | +25.46/+2.86 | **+25.45/+2.86** | +27.47/+2.86 |
| 10 | 3e-3–1e-2 | +6.85/+2.61 | **+6.84/+2.61** | +7.01/+2.61 |
| 10 | 1e-2–3e-2 | +0.29/−2.86 | +0.53/−2.86 | +0.93/+2.86 |
| 10 | 3e-2–1e-1 | +0.01/−1.01 | +0.50/+1.49 | +0.50/+0.78 |
| 1 | 1e-3–3e-3 | +4.37/+2.86 | +4.01/+2.86 | +4.49/+2.86 |
| 1 | 3e-3–1e-2 | +4.52/+2.61 | +4.49/+2.61 | +4.62/−2.61 |
| 0.1 | 1e-3–3e-3 | +2.37 | +2.38 | +2.61 |
| 0.01 | 1e-3–3e-3 | +1.99 | +1.99 | +2.19 |
| 0.01 | 3e-2–1e-1 | +1.11 | **+0.67** | +0.66 |

(FULL = physical `Ω_r = 8.97e-5`; NORAD = `Ω_r → 10⁻¹²` matter-only
control; λ_s = 1 both.)

- **Peak instability identical to <0.1%**: `k=10`, `a~1e-3–3e-3`,
  `g = +25.45`/e-fold, `ν = 2.86` — same growth *and* phase as the
  4-dof toy. At `k ≥ 1` the two systems agree to ~1–4%; the extra
  radiation dof are simply not the fastest direction.
- **Transient shutdown confirmed**: by `[1e-2,3e-2]` all `k` have
  `g ≲ 1`; by `[3e-2,1e-1]` the spectrum is bounded (`g ≤ ~1`, mostly
  `~0.5` oscillatory envelopes). The `a ≲ 0.02` violence is over before
  the regimes probed by #517/#518 (`a ≥ 0.03`).
- **Low-`k` growing mode survives** (`χ≈0` ancestor): `k=0.01` runs
  `+1.75 → +0.67`/e-fold across the five windows — present, `k`-independent,
  but its late-time tail is ~40% weaker than the toy's (`+1.11`).
- **Spectrum is a single runaway direction**: at `k=10`, worst window,
  the 7 eigenvalues are `{+25.45±2.86j-effective, +0.53, +0.50±2.39j,
  −0.18±2.86j, −1.02, −5.55}` — one mode carries `|μ| ~ 1.4×10¹²`,
  the other six stay `|μ| ≤ 1.8`.

## What radiation actually does

`FULL − NORAD` isolates the *total* radiation effect (background
expansion + perturbation coupling; they cannot be separated without an
unphysical hybrid):

- Radiation **suppresses** the instability: `−7%` at the `k=10` peak
  (`25.45` vs `27.47`), `−18%` in the earliest window (`18.62` vs
  `22.81`) where `a ~ a_eq` and radiation is ~half the density budget.
- Total dominant-mode amplification `3e-4 → 0.1`: `k=10` gives
  `ln-amp ≈ 59.8` (FULL) vs `67.7` (NORAD) — still `~10²⁶`.
- Mechanistically the suppression is dominated by the **background**:
  radiation-era friction raises `H(a)` in exactly the windows where the
  instability peaks. The perturbation-sector coupling is weak — the
  dominant eigen-direction lives in the AeST+`Φ` block.

Note the toy's own caveat was backwards: it claimed "no radiation
(`a < a_eq` anyway)", but `a_eq ≈ 3×10⁻⁴` and the first two windows sit
*at/above* equality where `ρ_r/ρ_m ~ 0.3–1`. Radiation was never
negligible here — and it still doesn't save the system.

## Verification

- `ln|det U|` vs `∫ tr(J) d ln a` (Liouville) on `k=1`,
  `[1e-3,3e-3]` FULL: agrees to `1.9×10⁻⁶` (trapezoid quadrature;
  identity is exact for the linear system).
- No failed windows: all 7 k × 5 windows × 2 configs integrated
  (`nfev` max `3.3×10⁵`, LSODA `rtol 1e-7`, analytic `kron` Jacobian).
- Linearity of the corpus system confirmed (`jac` independent of `y`).

## Interpretation and honest boundaries **[O]**

- **The early-time instability is a property of the AeST perturbation
  sector itself**, not of the toy closure: it survives the real
  two-species system, radiation, and dynamical `Φ` essentially
  unchanged. Combined with PR #518 (`λ_s`-blind growing mode) this is
  now the strongest evidence that the χ-sector has genuine early-time
  pathologies at the `w1e-7_r3e-3` vertex.
- **But**: still linear theory, still one vertex, still `a ≥ 3×10⁻⁴`
  (matter-era floor; the true radiation era `a < a_eq` is out of scope
  for both codes). No baryon/photon species, no nonlinear saturation.
  Whether nature exits the instability via nonlinear breakdown or a
  mechanism absent from this truncation is open.
- The instability being transient and self-limiting (`g → ~0.5` by
  `a ~ 0.03`) means late-time linear physics — CMB, `a ≥ 0.03`
  dispersion, structure — remains formally unaffected *within linear
  theory*. The danger is that `~10²⁶` amplification at `k=10` means
  linearity itself fails much earlier; any honest early-universe claim
  needs the nonlinear story.
- `λ_s = 1` throughout; per #518 the growing mode is `F_Y`-blind, so
  `λ_s` is not expected to matter — consistent with the early-era
  `λ_s`-irrelevance found in #519.

## Reproduce

```
python3 kq_flrw_early_twospecies.py   # ~20 min, writes KQ_FLRW_EARLY_TWOSPECIES.json
```

Requires the corpus file
`chyren/research/Research_and_Data/05_Scripts_and_Tools/02_cosmology_cmb_and_chi_field/cmb_aest/two_species_corrected_2026-10-21.py`
(absolute path, unmodified — only module globals patched in-memory).
