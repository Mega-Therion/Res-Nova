# MCMC Chain Stationarity and AeST Interpretation Audit

**Date:** 7 December 2026  
**Status:** `[D]` diagnostic review of the conditional summary-statistic chain

## Scope

This addendum audits the stored chain directly rather than relying only on `mcmc_diagnostics.json` or visual inspection of the trace plot. The chain has shape `(30,000 steps, 64 walkers, 2 parameters)`. The declared burn-in is 5,000 steps, leaving 25,000 post-burn-in steps per walker. The trace figure displays 12 walkers; the corner plot uses the post-burn-in chain thinned by 10, yielding 160,000 retained samples.

The target remains the conditional model

\[
\eta_{\rm LLR}^{\rm model}=\eta_{\rm active},
\qquad
\eta_{\rm MIC}^{\rm model}=\xi_{\rm Ti}-\xi_{\rm Pt}
\]

with unit wall-response normalization `F=1`. This is not a full LLR ephemeris or MICROSCOPE time-series analysis.

## Stationarity checks

The post-burn-in chain shows no material evidence of drift.

| Parameter | First 10% mean | Last 50% mean | Difference | Autocorrelation-adjusted difference |
|---|---:|---:|---:|---:|
| `eta_active` | `−7.589×10⁻¹⁶` | `−2.477×10⁻¹⁶` | `5.113×10⁻¹⁶` | `z ≈ 1.01` |
| `xi_Ti_minus_xi_Pt` | `−1.507×10⁻¹⁵` | `−1.487×10⁻¹⁵` | `1.960×10⁻¹⁷` | `z ≈ 0.40` |

Across ten equal post-burn-in blocks, the mean range is `1.68×10⁻¹⁵` for `eta_active`, only `4.3%` of its posterior standard deviation, and `1.38×10⁻¹⁶` for `xi_Ti_minus_xi_Pt`, about `5.0%` of its posterior standard deviation. A 20-block linear fit explains only `3.5%` and `0.9%` of the block-mean variance, respectively.

Per-walker means are also consistent. The walker-mean spread is approximately `4.24×10⁻¹⁵` for `eta_active` and `4.13×10⁻¹⁶` for `xi_Ti_minus_xi_Pt`. Per-walker standard deviations remain in the ranges `3.73–4.04×10⁻¹⁴` and `2.63–2.86×10⁻¹⁵`.

The stored split-\hat R values are

\[
\hat R_{\eta}=1.000737,
\qquad
\hat R_{\Delta\xi}=1.001354.
\]

Together, the block, walker, and split-chain checks support stationarity for this two-parameter target.

## Autocorrelation audit

The diagnostic implementation computes a per-walker FFT autocorrelation, averages the autocorrelation functions, and applies an initial-positive-sequence sum. Direct recomputation gives

\[
\tau_{\eta}\simeq22.54,
\qquad
\tau_{\Delta\xi}\simeq41.24.
\]

The passive parameter decorrelates more slowly. Mean autocorrelations at lags 1, 2, 5, 10, and 20 are:

| Lag | `eta_active` | `xi_Ti_minus_xi_Pt` |
|---:|---:|---:|
| 1 | 0.914 | 0.953 |
| 2 | 0.835 | 0.909 |
| 5 | 0.640 | 0.787 |
| 10 | 0.378 | 0.591 |
| 20 | 0.175 | 0.386 |

The average autocorrelation first becomes non-positive near lag 60 for `eta_active` and lag 116 for `xi_Ti_minus_xi_Pt`. The resulting approximate bulk ESS values are 70,976 and 38,800. The 5,000-step burn-in is roughly 222 and 121 integrated autocorrelation times, respectively.

The acceptance fraction is `0.7843`. This is not a correctness problem for the present chain, but it is high enough to suggest conservative random-walk proposals. A future production sampler could tune the proposal scale to reduce autocorrelation.

The diagnostics remain approximate: they are not rank-normalized modern Rhat, independent-chain replication, or a replacement for convergence checks on the full physical likelihood.

## Interpretation for live minimal AeST

The posterior for the active source parameter is

\[
\eta_{\rm active}=(-7.664,7.659)\times10^{-14}
\quad(95\%).
\]

It is centered essentially at zero. This is compatible with live Res Nova minimal AeST, in which matter couples universally to one metric. It is not evidence for a nonzero active coupling.

The restored WEP audit reports a minimum active Al/Fe scan value near `9.02×10⁻³`. Relative to the adopted LLR scale, this is approximately `2.31×10¹¹` standard deviations away, with a compressed-Gaussian log-likelihood penalty near `−2.67×10²²`. This quantifies the active obstruction in the summary model; it is not a full-ephemeris result, and the associated dark-bubble/B/C route is already marked `[X]` in the current-state map.

The passive posterior is

\[
\xi_{\rm Ti}-\xi_{\rm Pt}
=(-6.879,3.910)\times10^{-15}
\quad(95\%, F=1).
\]

Zero lies comfortably inside the interval. The median follows the MICROSCOPE central value because the toy model identifies the parameter directly with the reported Ti/Pt Eötvös statistic. The result provides no evidence for a non-universal passive metric.

The two posteriors must not be merged by assumption. Active LLR source weights and passive MICROSCOPE test-body weights are different objects unless an action-level sector map proves equality. For a general wall response, MICROSCOPE constrains only the weighted combination

\[
\sum_\ell(\xi_{{\rm Ti},\ell}-\xi_{{\rm Pt},\ell})F_\ell,
\]

not an individual microscopic coupling.

The live AeST action has minimal matter coupling. A species-dependent metric such as

\[
g^T_{\mu\nu}=C_T(\phi,X)g_{\mu\nu}
+D_T(\phi,X)\partial_\mu\phi\partial_\nu\phi
\]

would be a new theory branch. It would require a fresh action derivation, stress-tensor and Bianchi/conservation check, characteristic-speed and stability analysis, GW-speed check, and WEP gate. Higher multipoles and an off-center wall observer can modify a universal force filter, but cannot create Ti/Pt non-universality when the matter metric is universal.

## Verdict

**PASS for numerical stationarity of the declared conditional chain.**  
**PASS for finite, resolved autocorrelation diagnostics.**  
**INCONCLUSIVE for any full empirical joint posterior.**  
**Consistent with live minimal AeST universal matter coupling.**  
**No evidence for a non-universal Ti/Pt passive metric.**

## Artifacts

- `mcmc_diagnostics.json`
- `joint_toy_mcmc_chain.npz`
- `mcmc_traces.png` and `mcmc_traces.pdf`
- `mcmc_corner.png` and `mcmc_corner.pdf`
- `generate_mcmc_diagnostics.py`
- `MCMC_JOINT_CONSTRAINTS_PUBLICATION_REPORT.md`
