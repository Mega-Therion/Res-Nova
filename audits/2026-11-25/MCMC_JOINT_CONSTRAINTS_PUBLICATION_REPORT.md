# Conditional Joint Res Nova LLR–MICROSCOPE MCMC Analysis

**Publication report — 7 December 2026**  
**Author:** Manus AI  
**Analysis status:** `[D]` conditional computational result; not a full empirical reproduction

## Main conclusion

Under the declared summary-statistic model, the LLR channel constrains the active composition parameter to a posterior centered at zero with a 95% interval of approximately

\[
\eta_{\rm active}=(-7.664\times10^{-14},\;7.659\times10^{-14}),
\]

while the MICROSCOPE channel gives, under unit wall-response normalization \(F=1\),

\[
\xi_{\rm Ti}-\xi_{\rm Pt}=(-6.879\times10^{-15},\;3.910\times10^{-15}).
\]

These intervals are properties of the compressed likelihood and its priors. They are not validated empirical posteriors for Res Nova because the restored workspace does not contain the full LLR ephemeris residual vector and covariance, the MICROSCOPE time series, or the sector-fraction table required to derive the active-to-passive map.

The theoretical investigation reaches a separate structural conclusion. A direct MICROSCOPE signal requires a genuinely non-universal passive response, such as \(\xi_{\rm Ti}\ne\xi_{\rm Pt}\), or an equivalent composition-dependent sector, finite-size, boundary, or backreaction effect. Geometry and higher wall multipoles alone do not defeat Ti/Pt cancellation. In the live Res Nova model, matter couples minimally to one metric in AeST, so this non-universal metric is not present. A species-dependent conformal/disformal matter metric would be a new theory version, not an interpretation of the live action.

## 1. Model identity and evidentiary status

The current Res Nova authority map identifies the live covariant completion as genuine AeST with scalar kinetic invariant \(\mathcal Y\), a unit-timelike vector, and **minimal matter coupling** \(S_m[g]\). The earlier generalized Einstein-aether/disformal matter branch is a different, retired theory and is marked `[X]` in the current-state record. The current record also treats the D7 branch selection as open and the \(c_T=c\) statement as a scoped structural derivation under minimal AeST coupling, not as a result of the retired disformal branch [1].

This distinction controls the interpretation of every number below:

- \(\eta_{\rm active}\) denotes an active source-composition coupling in the LLR channel. The restored WEP audit finds a minimum active Al/Fe scale of approximately \(9.02\times10^{-3}\) over its stated scan, compared with the adopted LLR scale \(3.9\times10^{-14}\) [2].
- \(\eta_{\rm MIC}\) is a passive differential free-fall observable. MICROSCOPE reports \([-1.5\pm2.3_{\rm stat}\pm1.5_{\rm syst}]\times10^{-15}\) for Ti/Pt [3].
- The active and passive coefficients must not be identified unless an action-level derivation proves the identification. In general, the active source weights \(w_a\) and passive test-body weights \(v_a^P\) are different objects [4].

The MCMC intentionally samples the two summary parameters independently. It therefore diagnoses the compressed constraints and their scales; it does not prove that a single microscopic parameter set simultaneously generates both channels.

## 2. Conditional summary likelihood

The sampled parameter vector is

\[
\theta=(\eta_{\rm active},\Delta\xi_P),
\qquad
\Delta\xi_P\equiv\xi_{\rm Ti}-\xi_{\rm Pt}.
\]

The conditional model is

\[
\eta_{\rm LLR}^{\rm model}=\eta_{\rm active},
\qquad
\eta_{\rm MIC}^{\rm model}=\Delta\xi_P F,
\]

with \(F=1\) for the reported run. The LLR summary is represented as a zero-centered Gaussian scale with

\[
\sigma_{\rm LLR}=3.9\times10^{-14}.
\]

For MICROSCOPE, the quoted statistical and systematic errors are combined in quadrature only for this conditional scalar likelihood:

\[
\sigma_{\rm MIC}
 =\sqrt{(2.3\times10^{-15})^2+(1.5\times10^{-15})^2}
 =2.745906\times10^{-15}.
\]

The corresponding compressed log likelihood is, up to an additive constant,

\[
\ln\mathcal L(\theta)
=-\frac12\left(\frac{\eta_{\rm active}}{\sigma_{\rm LLR}}\right)^2
-\frac12\left(
\frac{-1.5\times10^{-15}-\Delta\xi_P}{\sigma_{\rm MIC}}
\right)^2.
\]

This is not equivalent to a full LLR ephemeris fit. A full analysis must propagate source and test-body sector weights through an N-body range model and use the released residual covariance. Likewise, a full MICROSCOPE analysis should retain instrument and systematic nuisance parameters rather than treating the systematic error only through quadrature.

## 3. MCMC configuration and convergence diagnostics

The fresh diagnostic run used seed `20261207`, 64 walkers, 30,000 steps, 5,000 burn-in steps, and thinning factor 10. The mean acceptance fraction was 0.784253125. The retained chain and machine-readable diagnostics are provided with this report.

The diagnostics use split-\(\hat R\), an FFT-based approximate integrated autocorrelation time, an approximate bulk effective sample size, and an approximate Monte Carlo standard error. These are diagnostics of this finite chain, not guarantees that the compressed model is scientifically adequate.

| Parameter | split-\(\hat R\) | \(\tau_{\rm int}\) approx. | bulk ESS approx. | posterior mean | posterior SD | MCSE(mean) approx. |
|---|---:|---:|---:|---:|---:|---:|
| \(\eta_{\rm active}\) | 1.000737 | 22.543 | 70,976 | \(-3.097\times10^{-16}\) | \(3.906\times10^{-14}\) | \(1.466\times10^{-16}\) |
| \(\xi_{\rm Ti}-\xi_{\rm Pt}\) | 1.001354 | 41.237 | 38,800 | \(-1.498\times10^{-15}\) | \(2.750\times10^{-15}\) | \(1.396\times10^{-17}\) |

The traces mix around stationary-looking bands after burn-in, with no visible walker-specific drift in the displayed subset. The values of split-\(\hat R\) are close to unity and the approximate ESS is large relative to the two-parameter problem. The appropriate conclusion is that the chain appears numerically converged for the declared summary model. It is not appropriate to promote that statement to convergence of a future full physical likelihood.

## 4. Posterior constraints

The posterior quantiles are:

| Parameter | 2.5% | 16% | Median | 84% | 97.5% |
|---|---:|---:|---:|---:|---:|
| \(\eta_{\rm active}\) | \(-7.6643\times10^{-14}\) | \(-3.9175\times10^{-14}\) | \(-3.7777\times10^{-16}\) | \(3.8544\times10^{-14}\) | \(7.6592\times10^{-14}\) |
| \(\xi_{\rm Ti}-\xi_{\rm Pt}\), \(F=1\) | \(-6.8793\times10^{-15}\) | \(-4.2401\times10^{-15}\) | \(-1.4953\times10^{-15}\) | \(1.2384\times10^{-15}\) | \(3.9095\times10^{-15}\) |

![Conditional posterior corner plot for the active LLR coupling and passive Ti/Pt metric difference.](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_corner.png)

*Figure 1. Conditional posterior corner plot. The axis scalings are \(10^{14}\eta_{\rm active}\) and \(10^{15}(\xi_{\rm Ti}-\xi_{\rm Pt})\). The shaded joint contours are approximate 68% and 95% density regions. The red lines mark the posterior medians; dashed lines mark zero.*

![Conditional MCMC traces for twelve representative walkers.](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_traces.png)

*Figure 2. Post-burn-in traces for 12 of 64 walkers. The traces are shown in the same scaled coordinates as Figure 1.*

The LLR posterior is centered on zero because the adopted summary likelihood is a null constraint. The active scan minimum \(9.02\times10^{-3}\) is about \(2.31\times10^{11}\) times the adopted LLR scale. In the compressed Gaussian model, its log-likelihood penalty is approximately

\[
-\frac12\left(\frac{9.02\times10^{-3}}{3.9\times10^{-14}}\right)^2
\simeq-2.67\times10^{22}.
\]

Thus the conditional chain assigns effectively zero posterior support to that active scan minimum. This quantifies the tension in the summary model; it does not replace the full LLR residual analysis.

For the passive metric difference, the reported interval is conditional on \(F=1\). For a general wall response,

\[
\Delta\xi_{P,\ell}=\frac{\Delta\xi_P}{F_\ell},
\]

or, with several multipoles, only the weighted combination \(\sum_\ell\Delta\xi_{P,\ell}F_\ell\) is constrained. The data do not determine an individual fundamental coupling without the wall amplitude, transfer normalization, observer offset, and sector map.

## 5. Where a non-universal matter metric would come from

A useful phenomenological parameterization of a species-dependent passive metric is

\[
g^T_{\mu\nu}
 = C_T(\phi,X)g_{\mu\nu}
 +D_T(\phi,X)\,\partial_\mu\phi\,\partial_\nu\phi,
\]

or, for a vector analogue,

\[
g^T_{\mu\nu}=C_T g_{\mu\nu}+D_T A_\mu A_\nu.
\]

The field \(\phi\), scalar invariant \(X\), vector \(A_\mu\), and the functions \(C_T,D_T\) are not themselves supplied by the live Res Nova action. They describe a hypothetical extension.

To see the origin of the differential coupling, expand around a background metric and weak wall perturbation. Write schematically

\[
C_T=1+c_T^{(1)}h+O(h^2),
\qquad
D_T=d_T^{(0)}+d_T^{(1)}h+O(h^2),
\]

where \(h\) denotes the relevant scalar wall perturbation and background-field contractions are absorbed into the coefficients. Then

\[
g^T_{\mu\nu}=g_{\mu\nu}+\xi_T h_{\mu\nu}+O(h^2),
\]

with \(\xi_T\) a species-dependent combination of the conformal and disformal coefficients and the background scalar/vector profile.

The point-particle action is

\[
S_T=-m_Tc\int ds_T,
\qquad
 ds_T^2=-g^T_{\mu\nu}dx^\mu dx^\nu.
\]

At first order in the perturbation, the action contains a term proportional to \(\xi_T h_{\mu\nu}u^\mu u^\nu\). Varying the worldline therefore gives a force response of the form

\[
\kappa_T^P=\kappa_{T,0}^P+\sum_\ell\xi_{T,\ell}F_\ell(\epsilon)+O(h^2).
\]

For Ti and Pt,

\[
\Delta\kappa_{\rm Ti,Pt}^P
=\kappa_{\rm Ti,0}^P-\kappa_{\rm Pt,0}^P
+\sum_\ell
(\xi_{{\rm Ti},\ell}-\xi_{{\rm Pt},\ell})F_\ell(\epsilon).
\]

Therefore, a direct MICROSCOPE signal requires

\[
\Delta\xi_{P,\ell}
\equiv \xi_{{\rm Ti},\ell}-\xi_{{\rm Pt},\ell}\ne0,
\]

unless another explicitly composition-dependent term is present. A universal \(C\) and universal \(D\) give the same metric to Ti and Pt and cancel in the differential acceleration. The mere existence of a disformal tensor structure is not enough; its coefficients must differ by composition, or the matter action must generate an equivalent difference.

In a sector description, this difference would have to be derived rather than fitted independently. If \(f_a^T\) is the inertial energy fraction of sector \(a\) in body \(T\), then

\[
\Delta q_\ell^P
=\sum_a v_{a,\ell}^P
\left(f_a^{\rm Ti}-f_a^{\rm Pt}\right),
\]

where \(v_{a,\ell}^P\) is the passive coupling of sector \(a\) to wall multipole \(\ell\). The LLR active coefficient has a separate form,

\[
\kappa_A^A=\sum_a w_a^A f_a^A.
\]

Setting \(v_a^P=w_a^A\) is a physical hypothesis. It is not a statistically harmless identification.

## 6. Why the live minimal AeST model does not contain this signal

In the live AeST construction, all matter sectors couple to the same metric \(g_{\mu\nu}\). The scalar and vector modify the gravitational field equations and the weak-field potentials, but they do not introduce a species-labelled physical metric in the matter action. Consequently, the minimal model has a universal passive geodesic response. In the notation above, the live model sets the composition-dependent part of \(\Delta\xi_{P,\ell}\) to zero.

This does not erase the separate active-source issue in the restored WEP audit. The audit’s dark-bubble/B/C-field route changes the active source stress-energy assignment and is marked `[X]` as formulated. Its active Al/Fe obstruction is therefore not a MICROSCOPE passive signal. Conversely, a hypothetical passive non-universal metric could be constrained by MICROSCOPE without automatically reproducing the active LLR coupling. The two channels can be linked only by a new action-level sector map.

The earlier disformal matter branch cannot be reintroduced by relabelling it as a perturbation of live AeST. Doing so would require a new covariant action, its matter stress tensor, conservation/Bianchi consistency, characteristic and tensor-speed analysis, and a joint WEP gate. The current-state record specifically warns that the prior vector/disformal branch is a different retired theory [1].

## 7. Multipoles and the off-center observer

For a multipole \(\ell\), the wall transfer can be represented schematically as

\[
F_\ell(\epsilon)
=J_{{\rm out},\ell}(\epsilon)\eta_{+,\ell}
+J_{{\rm in},\ell}(\epsilon)\eta_{-,\ell},
\]

with the transfer-law dependence encoded in the rim factors. An off-center observer changes the relative geometric weights and can amplify or suppress a pre-existing mode. In the symmetric midpoint case \(\epsilon=1/2\), the inner and outer contributions are balanced in the stated transfer construction. That balance changes the field amplitude, but it does not create a species-dependent coefficient.

Thus higher multipoles can amplify an existing \(\Delta\xi_{P,\ell}\), alter the response through finite-size form factors, or expose a composition-dependent boundary condition. They cannot generate Ti/Pt non-universality from a universal matter metric. A finite accelerometer separation can create a spatial gradient across the instrument, but that is an instrument response and still requires a full MICROSCOPE transfer model; it is not by itself a violation of universal free fall [4].

## 8. Required next empirical closure

A publication-level joint test would need the following inputs before its posterior could be called empirical:

1. The released LLR lunar-range residual vector, covariance, ephemeris parameterization, and exact nuisance-fit convention.
2. The MICROSCOPE differential-acceleration data or released sufficient statistics with a reproducible systematic-nuisance model.
3. A fixed Ti/Pt sector-energy table including nuclear binding, electromagnetic energy, electron contributions, and the model’s QCD assignment.
4. A derived action-level map from microscopic sector weights to both active source coefficients and passive test-body coefficients.
5. A preregistered comparison of universal and non-universal passive matter coupling, with priors fixed before fitting.
6. For any disformal extension, a fresh conservation/Bianchi, stability, characteristic-speed, GW-speed, and WEP audit.

Until those inputs exist, the defensible result is the conditional one reported here: the compressed LLR channel excludes an active coupling at the \(10^{-2}\) level by an enormous margin, while the compressed MICROSCOPE channel limits a unit-normalized Ti/Pt passive difference to a few parts in \(10^{-15}\). Those are different channels and should not be merged into one coupling by assumption.

## Reproducibility artifacts

- [Diagnostic pipeline](/home/ubuntu/res-nova-audit/audits/2026-11-25/generate_mcmc_diagnostics.py)
- [Machine-readable diagnostics](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_diagnostics.json)
- [Thinned and full chain archive](/home/ubuntu/res-nova-audit/audits/2026-11-25/joint_toy_mcmc_chain.npz)
- [Corner plot, PNG](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_corner.png) and [vector PDF](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_corner.pdf)
- [Trace plot, PNG](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_traces.png) and [vector PDF](/home/ubuntu/res-nova-audit/audits/2026-11-25/mcmc_traces.pdf)
- [Joint likelihood and multipole formulation](/home/ubuntu/res-nova-audit/audits/2026-11-25/JOINT_LLR_MICROSCOPE_MULTIPOLE_LIKELIHOOD.md)
- [Prior conditional non-universal metric analysis](/home/ubuntu/res-nova-audit/audits/2026-11-25/MCMC_NONUNIVERSAL_METRIC_ANALYSIS.md)
- [Current-state authority map](/home/ubuntu/res-nova-audit/CURRENT_STATE_READ_THIS_FIRST.md)
- [WEP active/passive audit](/home/ubuntu/res-nova-audit/exploration/bulk5d/WEP_2507_03748_AUDIT.json)

## References

[1]: https://github.com/Mega-Therion/Res-Nova/blob/main/CURRENT_STATE_READ_THIS_FIRST.md "Res Nova current-state authority map"

[2]: https://github.com/Mega-Therion/Res-Nova/blob/main/exploration/bulk5d/WEP_2507_03748_AUDIT.json "Res Nova active and passive WEP audit"

[3]: https://arxiv.org/abs/2209.15487 "MICROSCOPE mission final results"

[4]: https://github.com/Mega-Therion/Res-Nova/blob/main/audits/2026-11-25/JOINT_LLR_MICROSCOPE_MULTIPOLE_LIKELIHOOD.md "Conditional joint likelihood and multipole analysis"

[5]: https://arxiv.org/abs/2007.00082 "A new relativistic theory for modified Newtonian dynamics"

[6]: https://share.gemini.google/WSbeUhQq0q9S "Shared Gemini memo"
