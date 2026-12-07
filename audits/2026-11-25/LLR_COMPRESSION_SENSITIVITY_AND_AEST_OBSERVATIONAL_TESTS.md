# LLR Scale-Compression Sensitivity and Future Minimal-AeST Tests

**Date:** 7 December 2026  
**Status:** `[D]` analytic sensitivity of the conditional summary likelihood; formal observational-implications section

## 1. Sensitivity question

The conditional MCMC represented the current LLR summary constraint as a zero-centered Gaussian with

\[
\sigma_{\rm LLR}=3.9\times10^{-14}.
\]

The retired dark-bubble active scan has a minimum

\[
\eta_{\rm active}^{\rm min}=9.02\times10^{-3}.
\]

The purpose of this analysis is to test whether the exclusion is an artifact of choosing the compressed LLR scale as a Gaussian standard deviation. It is not a replacement for the full LLR residual-vector likelihood.

For a zero-centered compressed likelihood,

\[
\ln\frac{\mathcal L(\eta)}{\mathcal L(0)}
=-\frac12\left(\frac{\eta}{\sigma_{\rm LLR}}\right)^2.
\]

The relevant stress parameter is therefore the ratio

\[
z_{\rm active}
=\frac{\eta_{\rm active}^{\rm min}}{\sigma_{\rm LLR}}.
\]

At the adopted scale,

\[
z_{\rm active}=2.313\times10^{11},
\]

and

\[
\log_{10}\!\left[\frac{\mathcal L(\eta_{\rm active}^{\rm min})}
{\mathcal L(0)}\right]
=-1.162\times10^{22}.
\]

## 2. Scale-inflation stress test

The following table multiplies the adopted LLR scale by the stated factor while leaving the active scan minimum unchanged.

| Scale multiplier | Effective \(\sigma_{\rm LLR}\) | Active-scan \(z\) | \(\log_{10}[\mathcal L(\eta_{\rm min})/\mathcal L(0)]\) |
|---:|---:|---:|---:|
| \(10^{-3}\) | \(3.9\times10^{-17}\) | \(2.31\times10^{14}\) | \(-1.16\times10^{28}\) |
| \(10^{-1}\) | \(3.9\times10^{-15}\) | \(2.31\times10^{12}\) | \(-1.16\times10^{24}\) |
| \(1\) | \(3.9\times10^{-14}\) | \(2.31\times10^{11}\) | \(-1.16\times10^{22}\) |
| \(10^{3}\) | \(3.9\times10^{-11}\) | \(2.31\times10^{8}\) | \(-1.16\times10^{16}\) |
| \(10^{6}\) | \(3.9\times10^{-8}\) | \(2.31\times10^{5}\) | \(-1.16\times10^{10}\) |
| \(10^{9}\) | \(3.9\times10^{-5}\) | \(231\) | \(-1.16\times10^{4}\) |
| \(10^{10}\) | \(3.9\times10^{-4}\) | \(23.1\) | \(-116.2\) |
| \(10^{11}\) | \(3.9\times10^{-3}\) | \(2.31\) | \(-1.16\) |
| \(1.18\times10^{11}\) | \(4.60\times10^{-3}\) | \(1.96\) | \(-0.834\) |
| \(2.31\times10^{11}\) | \(9.01\times10^{-3}\) | \(1.00\) | \(-0.218\) |
| \(10^{12}\) | \(3.9\times10^{-2}\) | \(0.231\) | \(-0.0116\) |

The exclusion is therefore not sensitive to ordinary compression uncertainty. Even inflating the adopted scale by a factor of \(10^9\) leaves the scan minimum at approximately 231 standard deviations. A factor of roughly \(1.18\times10^{11}\) is required before the minimum reaches the two-sided 95% threshold \(z=1.96\). Equivalently, the effective LLR uncertainty would have to be approximately

\[
\sigma_{\rm LLR}\gtrsim4.60\times10^{-3},
\]

which is about eleven orders of magnitude larger than the adopted scale.

For reference, the scale required to reduce the active scan minimum to 5\(\sigma\) is \(1.804\times10^{-3}\), a multiplier of \(4.63\times10^{10}\). The scale required to make it a 1\(\sigma\) displacement is \(9.02\times10^{-3}\), a multiplier of \(2.31\times10^{11}\).

## 3. Alternative interpretations of the reported LLR scale

The baseline treatment is conservative in the following sense:

- If \(3.9\times10^{-14}\) is a 95% half-width rather than a 1\(\sigma\) error, the equivalent Gaussian standard deviation is smaller, approximately \(1.99\times10^{-14}\), and the exclusion strengthens by a factor of about two in \(z\).
- If the reported value is interpreted as a hard top-hat bound \(|\eta|<3.9\times10^{-14}\), then \(9.02\times10^{-3}\) lies outside the allowed support and receives zero likelihood under that compressed model.
- If one adds an uncorrelated model-discrepancy term in quadrature, the discrepancy must be approximately \(4.60\times10^{-3}\) before the scan minimum is no longer excluded at 95% in the compressed model.
- Broad prior changes do not rescue the model. For symmetric prior half-widths \(10^{-2}\), \(10^{-1}\), 1, and 10, the scan minimum remains inside prior support but is still suppressed by the likelihood ratio. A prior half-width \(10^{-3}\) excludes it by prior support alone, which is not a data-based rescue.

The conclusion is robust to the direction of reasonable compression error. It fails only under a deliberately enormous error inflation or a model in which the summary statistic is no longer a meaningful representation of the LLR channel.

## 4. Sensitivity across the entire active scan

At the adopted \(3.9\times10^{-14}\) scale, every active Al/Fe scan point in the restored WEP audit is excluded by an even larger likelihood penalty than the minimum. The smallest value, \(9.02\times10^{-3}\), is already the least-disfavoured point. The other listed scan values range from \(9.3\times10^{-3}\) to \(7.99\times10^{-2}\), corresponding to \(|z|\) from \(2.38\times10^{11}\) to \(2.05\times10^{12}\).

This matters because the conclusion does not depend on selecting an extreme point of the scan. The full displayed scan is separated from the LLR scale by the same order-of-magnitude obstruction, with the minimum providing the conservative test.

## 5. Formal report section: implications for future minimal-AeST observational tests

### Observational interpretation of the converged intervals

The converged conditional interval

\[
\eta_{\rm active}\in[-7.664,7.659]\times10^{-14}
\quad(95\%)
\]

is consistent with the universal active-matter limit of minimal single-metric AeST. It should be used as a null benchmark, not as a measurement of a new coupling. Any future active-source signal must be derived from the live AeST action and tested against the full LLR residual data. A result at the \(10^{-2}\) level is not a viable small correction to the live model; it belongs to a different matter-coupling construction and is already excluded by the compressed LLR stress test by approximately eleven orders of magnitude in amplitude.

The converged conditional interval

\[
\xi_{\rm Ti}-\xi_{\rm Pt}
\in[-6.879,3.910]\times10^{-15}
\quad(95\%,F=1)
\]

contains the universal value zero. It therefore provides no evidence that minimal AeST requires a species-dependent passive metric. A future MICROSCOPE-like result should be mapped to the live metric and its derived scalar/vector potentials, not fitted as an independent \(\xi_T\) unless the action generates such a coefficient.

### Priority 1: full active-source ephemeris test

The first closure test is a full LLR likelihood using the released lunar-range residual vector, covariance, ephemeris nuisance parameters, and the same fit convention used to obtain the published summary constraint. The model must propagate the live AeST source stress tensor and any composition dependence of Sun, Earth, and Moon into the N-body equations.

The decisive output is not merely a compressed \(\eta\). It is the posterior or likelihood profile for the live action’s active source parameters after correlations with lunar orbit, station coordinates, solar radiation, tidal terms, and other ephemeris parameters are retained. This test can determine whether minimal AeST remains exactly universal in the relevant regime or whether a derived higher-order active correction survives.

### Priority 2: passive differential-acceleration test with a derived metric

A future MICROSCOPE-class analysis should retain the Ti/Pt differential time series and instrument systematics, but the theory prediction should be generated from the live single metric. The null prediction is universal free fall. Any nonzero residual must be traced to an action-derived composition dependence rather than introduced as an unconstrained \(\xi_{\rm Ti}-\xi_{\rm Pt}\).

If a new matter metric is proposed, the fit must use a shared microscopic parameter vector for active and passive channels. Independent parameters can diagnose the two data scales, but they cannot establish a common theory.

### Priority 3: short-range fifth-force tests

The restored current-state record places the live scalar-sector interaction in a submillimetre range, approximately 110–118 micrometres for the listed live parameter choices, while noting that the covariant profile sits on the open D7 branch and that “not excluded” is not a proof. This motivates torsion-balance and Casimir-regime tests as direct probes of the live scalar sector, provided the screened and unscreened predictions are separated and the branch choice is fixed before comparison.

The relevant observable is a distance-dependent, composition-independent modification in the minimal branch, with composition dependence appearing only if the matter action is extended. The MICROSCOPE interval therefore constrains extensions more directly than it constrains the minimal branch itself.

### Priority 4: branch-selection and satellite tests

The current D7 branch selection remains open. The existing exploratory satellite calculations do not support a final no-go: box convergence, the external-field-dominated outskirts, and nonlinear branch uniqueness remain unresolved. Future tests should therefore compare branch-specific predictions for satellite velocities, dwarf-galaxy external-field response, and Solar-System screening, without converting exploratory failure into a falsification of AeST.

The correct order is to complete the covariant branch and numerical convergence gates first, then compare the resulting prediction to data. This prevents an unconverged auxiliary solve from being mistaken for an observational exclusion.

### Priority 5: propagation-speed and cosmological tests

The current-state map treats \(c_T=c\) as a structural result under minimal AeST coupling and treats the D7 branch and parts of cosmological perturbation phenomenology as still conditional. Future gravitational-wave and multimessenger tests should therefore be used as consistency checks on the live action, not on the retired disformal branch. Cosmological claims should retain their reported-versus-verified status until the relevant perturbation and Boltzmann calculations are independently reproduced.

## 6. Sensitivity verdict

**PASS:** The retired dark-bubble active scan exclusion is robust against ordinary uncertainty in the compressed LLR scale.  
**PASS:** The entire displayed active scan is excluded more strongly than its minimum.  
**CONDITIONAL:** The numerical exclusion is a property of the compressed Gaussian summary model, not a full empirical ephemeris posterior.  
**CONSISTENT:** The converged intervals support the live minimal-AeST universal-coupling benchmark and provide no evidence for a Ti/Pt non-universal passive metric.  
**OPEN:** Closure still requires a full LLR ephemeris likelihood, an action-derived active/passive sector map, full MICROSCOPE sufficient statistics, and resolution of the D7 branch-selection gates.

## Reproducibility

- [Sensitivity script](llr_scale_compression_sensitivity.py)
- [Sensitivity JSON](llr_scale_compression_sensitivity.json)
- [Stationarity audit](MCMC_CHAIN_STATIONARITY_AUDIT.md)
- [Joint publication report](MCMC_JOINT_CONSTRAINTS_PUBLICATION_REPORT.md)
- [Restored current-state authority map](../../CURRENT_STATE_READ_THIS_FIRST.md)
- [Restored active/passive WEP audit](../../exploration/bulk5d/WEP_2507_03748_AUDIT.json)
