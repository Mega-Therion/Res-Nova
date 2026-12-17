# Corrected $a_0(z)$ Protocol Amendment (v2 — Pre-Unblinding Lock)

**Status:** Re-locked protocol amendment per `BLK-3386` (striking Manus's erroneous $\mu(x) = x/(1+x^2)$ and direct inversion $g = g_N/\mu(g_N/a_0)$).
**Date:** 2026-12-17

## 1. Struck Errors
- **Struck:** $\mu(x) = x/(1+x^2)$ (does not approach $1$ in the Newtonian/high-acceleration limit $x \to \infty$).
- **Struck:** $g = g_N / \mu(g_N / a_0)$ (not the AQUAL inversion).

## 2. Adopted Standard AQUAL Response & Exact Inversion
For $\mu_{\mathrm{std}}(x) = x / \sqrt{1 + x^2}$, with $x = g / a_0$ and $y = g_N / a_0$, solving $x \mu_{\mathrm{std}}(x) = y$ yields the unique positive solution:
$$x(y) = \sqrt{\frac{y^2 + y\sqrt{y^2 + 4}}{2}}, \qquad g = a_0\,x(y).$$

## 3. Distinct Hypotheses (Never Conflated)
1. **H0 (Constant):** $a_0(z) = a_{00}$.
2. **H1 (Shape/Evolution):** $a_0(z) = a_{00}\,[H(z)/H_0]^\eta$, comparing $\eta = 0$ vs. $\eta = 1$.
3. **H2 (Exact Normalization):** $a_0(z) = \xi\,c\,H(z)$ with $\xi = 1/(2\pi)$ (tested separately from fitted $\eta$).

## 4. Likelihood, Nuisance Parameters & Kill Criteria
- **Discrimination target (BLK-3385, preregistered):** the experiment must deliver $\sigma_\eta < 1/3$ on the fitted $\eta$ in H1, so that $\eta = 0$ vs. $\eta = 1$ are separated at $\ge 3\sigma$. If the achievable $\sigma_\eta \ge 1/3$ under the full covariance/nuisance model, the design does not meet the dispatch target and evolution must be reported as inconclusive.
- **Galaxy-level likelihood/covariance:** Full rotation-curve covariance including distance $D$, inclination $i$, baryonic mass-to-light ratio $\Upsilon_\star$, pressure support/asymmetric drift, and beam smearing.
- **Software validation:** Synthetic recovery tests of injected $\eta = 0$ and $\eta = 1$ signals under realistic covariance/nuisance structure are software validation only, not empirical evidence.
- **Kill criteria:**
  - If synthetic recovery fails under realistic covariance/nuisance structure, stop before interpreting real fits.
  - If real-data likelihood does not distinguish $\eta = 0$ from $\eta = 1$ at the preregistered threshold, report evolution as inconclusive.
  - If fitted $\xi$ is inconsistent with $1/(2\pi)$ under the preregistered uncertainty model, reject exact $1/(2\pi)$ normalization while keeping any separately supported evolution result distinct.
  - No post-hoc binning, priors, or sample changes without a versioned amendment before unblinding.

## 5. Amendment v3 — dataset lock, confounders, prior-kill relationship (S5 review, Devin 2026-12-17)

Three gaps closed before unblinding is meaningful:

- **Dataset lock (required):** the real-data stage must name its dataset and inclusion criteria *in this document* before unblinding. A preregistered protocol without a named sample leaves the sample choice itself as a post-hoc degree of freedom. Until a dataset row is committed here, the protocol is locked-but-unarmed. The O4-next gate architecture applies: Arm 1 must be an **independent** high-$z$ sample ($N \ge 50$, $z \ge 0.6$) through the same pipeline; Arm 2 a low-$z$ control through the identical pipeline.
- **Prior-kill relationship (required):** Paper 5's kills ledger already kills $a_0 \propto H(z)$ at ~4σ on RC100 (shape-only test, $\chi^2_{\mathrm{const}} = 0.63$ vs $\chi^2_{\mathrm{horizon}} = 17.19$). Re-running $\eta = 1$ on the *same* RC100 data is not independent evidence and cannot un-kill the prior result. The H1 test is only meaningful on an independent sample; if the locked dataset overlaps RC100, that overlap must be stated and the result scoped accordingly.
- **Confounder coverage (required):** the H1 $\eta$ fit cannot by itself distinguish true $H(z)$-tracking from the two surviving readings — formation-freeze ($a_0 \propto H(z_{\mathrm{form}})$) and EFE-weakening (less developed structure at high $z$ → less suppression → larger apparent $a_0$). The nuisance model must therefore carry (a) an **environment/EFE covariate** (local large-scale-structure proxy or external-field estimate per galaxy) and (b) a **stellar-age / formation-epoch proxy** per galaxy. Without these, a measured $\eta$ reports only "H($z$)-shape vs constant," with the freeze/EFE degeneracy explicitly unresolved — conclusions must be scoped to that statement.

## 6. Amendment v4 — response-function discriminator (p, κ) — Devin 2026-12-17

The μ_std selector dialectic (hood dossier `2026-12-17__devin__mu-std-selector-modus/`, BLK-3409) exposes that every rival response function in the counterexample family obeys a two-parameter ODE:

$$\mu' = (1-\mu^{p})^{\kappa}, \qquad \mu(0)=0.$$

Members: μ_n (p = n, κ = (n+1)/n); tanh (p = 2, κ = 1); 1−e^{−x} (κ → 1 limit of the p-family); **μ_std (p = 2, κ = 3/2)**. Because the entire family collapses to the pair (p, κ), fitting that pair on the observational sector tests all rivals at once instead of enumerating functions.

- **Required addition to §4 likelihood:** alongside the η fit, carry a nuisance fit of (p, κ) on the SPARC sample under the same covariance model. Report the preregistered hypothesis row: κ = 3/2, p = 2 (μ_std) vs. κ = 1, p = 2 (tanh) vs. κ = (n+1)/n, p = n (μ_n).
- **Pass/fail:** μ_std is supported iff the fitted (p, κ) posterior contains (2, 3/2) within its preregistered credible region AND excludes (n, (n+1)/n) for n ∈ {1, 3} at ≥ 3σ. If the (p, κ) posterior cannot separate the row at 3σ, report the response-function question as inconclusive — same fails-closed discipline as σ_η.
- **Scope honesty:** this tests the *shape* of the response on rotation-curve data; it does not derive the dispersion relation (that is O1's residual). A measured (p, κ) ≠ (2, 3/2) would falsify μ_std empirically regardless of the substrate argument's status.
