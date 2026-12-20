# Pre-Registered Protocol: O13 — P1 Dipole Magnification-Bias Test (Euclid DR1)

**ID:** `RN-EUCLID-DR1-O13`
**Date:** 2026-12-19
**Status:** `PROTOCOL_FILED` (data stage awaiting Euclid DR1 public catalogs; the forecast paper DOI `10.5281/zenodo.24109539` is mirrored at `predictions/mirrors/zenodo-24109539/`; `predictions/LOCKED_PREDICTIONS.json` remains `NOT_LOCKED` and `NOT_STAMPED` because that PDF is not the catalog and ots is not installed)
**Tier:** `[O]` protocol / `[D]` numeric sensitivity receipt (`O13_MAGNIFICATION_BIAS_RECEIPT.json`)

---

## 1. Why Magnification Bias (and Not Shear)

A pure dipole (`ℓ = 1`) in gravitational convergence `κ(n̂)` is invisible to cosmic shear: spin-2 spherical harmonics `±2Y_{ℓm}` exist only for `ℓ ≥ 2`, so the spin-2 transfer coefficient vanishes identically (`T₁² = 0`).

Magnification bias is a **spin-0** observable. For a magnitude-limited background sample with faint-end slope
$$s(m_{\lim}) = \frac{d \log_{10} N(< m_{\lim})}{d m_{\lim}},$$
weak lensing modifies the observed number-density contrast to first order as
$$\delta n_g(\hat n) = b\,\delta_m(\hat n) + (5s - 2)\,\kappa(\hat n) + \delta n_{\rm sys}(\hat n).$$

For a dipole component `κ₁` along axis `n̂_d`, the observable number-count dipole induced by magnification is
$$\Delta_{\rm mag} \equiv (5s - 2)\,\kappa_1.$$

## 2. Mandatory Disclosure (Carried from Paper 5 / O8)

The provisional `12.34%` dipole / `123.9σ` figures are **not** a locked forecast: they were set by three hand-chosen constants in the mapping code, computed on a `19,438 deg²` mask rather than Euclid's `~14,000 deg²`, with unweighted averages (area-weighting alone moves `12.34% → 16.45%`), and 96% of the forecast signal sits in modes a shear survey cannot see.

## 3. Estimator and Pre-Registered Controls

1. **Area-weighted dipole estimator:** Fit `(a₀, a₁_x, a₁_y, a₁_z)` over unmasked HEALPix pixels weighted by exact pixel selection completeness `w_i = Ω_i c_i` (no unweighted pixel averaging).
2. **Null / slope-scaling control (required):** Partition the sample into at least two magnitude-slope bins (`s_low ≈ 0.4`, where `5s - 2 ≈ 0`, and `s_high`, where `|5s - 2| ≥ 0.8`). Because intrinsic clustering (`b δ_m`), kinematic aberration, and Galactic extinction do not scale linearly with `(5s - 2)`, only the difference slope
   $$\hat\kappa_1 = \frac{\partial \hat{\Delta}}{\partial(5s - 2)}$$
   is accepted as a magnification-bias dipole measurement.
3. **Mask leakage:** Compute the full `M_{ℓℓ'}` pseudo-`C_ℓ` coupling matrix on the exact `~14,000 deg²` (`f_sky ≈ 0.34`) Euclid DR1 mask. Report `σ(κ₁)` including both shot noise and mask-induced `ℓ = 0, 2` leakage.

## 4. Falsification & Fail-Closed Verdict Rules

- **Falsifies P1 (`FAIL`):** Measured `|κ̂₁|` is excluded from the locked forecast `κ₁,pred` at `≥ 3σ` in the slope-difference estimator **after** passing the `s ≈ 0.4` null control.
- **Supports follow-up (`PASS_CANDIDATE`):** `κ̂₁` agrees with `κ₁,pred` within `2σ` with `SNR ≥ 3` and `s ≈ 0.4` null control consistent with zero.
- **Inconclusive (`INCONCLUSIVE`):** `σ(κ̂₁) > |κ₁,pred| / 3`, or the `s ≈ 0.4` null control fails at `≥ 3σ` (systematic contamination), or the Euclid DR1 public catalogs are absent. A mirrored forecast paper is not those catalogs. **Fails closed.**
