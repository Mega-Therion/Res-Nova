# Vainshtein family exponent recalculation

**Tier:** [D] for the exponent comparison under the stated power-law screening and galaxy-saturation assumptions. This is not a nested field solution or a Cassini pass.

The exact Gauss secular average for a constant radial acceleration includes Mercury's eccentricity:
\[
\Delta\varpi_{\rm orbit}=\frac{2\pi A a_{\rm orb}^{2}}{G M_\odot}\sqrt{1-e^2}.
\]
With $e=0.205630$, the constant-tail precession is **1.5444929 arcsec/century** against the repository-adopted **0.0016 arcsec/century** (1.6 mas/cy, $2\sigma$) threshold, a factor **965.308**. The old circular-orbit estimate (1.57822 arcsec/century; factor 986.387) is superseded. The old 5.7×10⁵ comparison remains retracted. For a 10¹¹ M☉ spiral setting the unscreened saturation radius, the cubic mass scaling ($r_V\propto M^{1/3}$) gives $p_{\rm req}=1.88819$, replacing the earlier 1.88973 value.

## Operator-specific comparison

For pure k-mouflage, the static flux law ($r^2J'(g^2)g\propto M$) with ($J'\propto Y^{m/2}$) gives ($p=2m/(m+1)\to2^{-}$) and ($r_V\propto M^{1/2}$). With that mass scaling, the required exponent is **2.69958**, above the available supremum 2.

For ($G_3=X^n\Box\phi$), the existing first-integral analysis gives ($p_{\rm available}=2-1/(2n)$) and ($r_V\propto M^{(2n-1)/(4n-1)}$). Those two dependences must be varied together:

| n | mass exponent α | p required | p available | gap |
|---:|---:|---:|---:|---:|
| 1 | 0.3333 | 1.888 | 1.500 | 0.388 |
| 2 | 0.4286 | 2.280 | 1.750 | 0.530 |
| 3 | 0.4545 | 2.416 | 1.833 | 0.583 |
| 5 | 0.4737 | 2.528 | 1.900 | 0.628 |
| 10 | 0.4872 | 2.613 | 1.950 | 0.663 |
| 100 | 0.4987 | 2.691 | 1.995 | 0.696 |
| ∞ | 0.5000 | 2.700 | 2.000 | 0.700 |

In the sampled integer family n=1…100 the required exponent exceeds the available one; the gap grows toward **0.700** in the n→∞ limit. If the unscreened-galaxy condition is extended to 10⁶ or 10³ M☉ systems, the cubic-scaling requirement rises further to **2.187** or **2.416**, respectively.

## What this closes—and what it does not

This corrects the stale exponent arithmetic in TARGET_D7 §11.3 and rechecks the analyzed G2 k-mouflage and G3 monomial power-law families with consistent mass scalings and an eccentric-orbit Mercury average. Within those families, the exponent-level obstruction remains. The BDEF p=3 construction still relies on the Riemann-coupled structure excluded by the $c_T=c$ requirement.

It does **not** prove a full Horndeski/AeST no-go for arbitrary non-power-law functions, solve the nonlinear nested Sun–Milky-Way field equations, show a Cassini pass, establish that the repository-adopted 1.6 mas/cy threshold is a universal bound, or choose a physical AeST branch. An aether-projected non-Horndeski operator and its degeneracy/tensor-speed conditions remain open.

Reproduce with `python3 02_galaxy_dynamics/vainshtein_family_bounds.py`; checks are in `test_vainshtein_family_bounds.py`. Machine-readable output: `VAINSHTEIN_FAMILY_BOUNDS.json`.
