# Vainshtein family exponent recalculation

**Tier:** [D] for the exponent comparison under the stated power-law screening and galaxy-saturation assumptions. This is not a nested field solution or a Cassini pass.

The exact Gauss secular average for a constant radial acceleration includes Mercury's eccentricity:
\[
\Delta\varpi_{\rm orbit}=\frac{2\pi A a_{\rm orb}^{2}}{G M_\odot}\sqrt{1-e^2}.
\]
With $e=0.205630$, the constant-tail precession is **1.5444929 arcsec/century**. The relevant EPM2011 supplementary perihelion residual is **−0.002 ± 0.003 arcsec/century** for Mercury; the corresponding value **+0.0026 ± 0.0016** is Venus, not Mercury. Since the D7 branch predicts a positive extra advance, the EPM2011 residual's positive 2σ endpoint is **+0.004 arcsec/century**. The predicted signal is about **386.123 times** that allowance. This is a dataset-specific residual comparison, not a universal Solar-System bound or a full ephemeris refit. Sources: Casana et al., arXiv:1711.02273, Table I (citing Pitjeva & Pitjev 2013); Iorio, MNRAS 451 (2015), Table 1.

The stale 1.6 mas/cy attribution to Mercury is withdrawn; that is the Venus uncertainty. The old 5.7×10⁵ dimensional/Q₂ ratio remains retracted. For a 10¹¹ M☉ spiral setting the unscreened saturation radius, the cubic mass scaling ($r_V\propto M^{1/3}$) gives $p_{\rm req}=1.82295$.

## Operator-specific comparison

For pure k-mouflage, the static flux law ($r^2J'(g^2)g\propto M$) with ($J'\propto Y^{m/2}$) gives ($p=2m/(m+1)\to2^{-}$) and ($r_V\propto M^{1/2}$). With that mass scaling, the required exponent is **2.60630**, above the available supremum 2.

For ($G_3=X^n\Box\phi$), the existing first-integral analysis gives ($p_{\rm available}=2-1/(2n)$) and ($r_V\propto M^{(2n-1)/(4n-1)}$). Those two dependences must be varied together:

| n | mass exponent α | p required | p available | gap |
|---:|---:|---:|---:|---:|
| 1 | 0.3333 | 1.823 | 1.500 | 0.323 |
| 2 | 0.4286 | 2.201 | 1.750 | 0.451 |
| 3 | 0.4545 | 2.333 | 1.833 | 0.500 |
| 5 | 0.4737 | 2.441 | 1.900 | 0.541 |
| 10 | 0.4872 | 2.523 | 1.950 | 0.573 |
| 100 | 0.4987 | 2.598 | 1.995 | 0.603 |
| ∞ | 0.5000 | 2.606 | 2.000 | 0.606 |

In the sampled integer family n=1…100 the required exponent exceeds the available one; the gap grows toward **0.606** in the n→∞ limit. If the unscreened-galaxy condition is extended to 10⁶ or 10³ M☉ systems, the cubic-scaling requirement rises further to **2.111** or **2.333**, respectively.

## What this closes—and what it does not

This corrects the stale exponent arithmetic in TARGET_D7 §11.3 and rechecks the analyzed G2 k-mouflage and G3 monomial power-law families with consistent mass scalings and an eccentric-orbit Mercury average, using a correctly attributed EPM2011 Mercury residual. Within those families, the exponent-level obstruction remains. The BDEF p=3 construction still relies on the Riemann-coupled structure excluded by the $c_T=c$ requirement.

It does **not** prove a full Horndeski/AeST no-go for arbitrary non-power-law functions, solve the nonlinear nested Sun–Milky-Way field equations, demonstrate a complete ephemeris fit, establish a universal perihelion bound, or choose a physical AeST branch. The EPM2011 residual is a specific legacy ephemeris estimate; its extraction held PPN parameters at GR values and omitted some dynamical terms, so the +4 mas/cy 2σ endpoint is a conditional comparison input. An aether-projected non-Horndeski operator and its degeneracy/tensor-speed conditions remain open.

Reproduce with `python3 02_galaxy_dynamics/vainshtein_family_bounds.py`; checks are in `test_vainshtein_family_bounds.py`. Machine-readable output: `VAINSHTEIN_FAMILY_BOUNDS.json`.
