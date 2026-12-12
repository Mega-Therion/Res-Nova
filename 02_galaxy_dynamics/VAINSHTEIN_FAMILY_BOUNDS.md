# Vainshtein family exponent recalculation — sign-corrected

**Tier:** [D] for the Gauss precession arithmetic and exponent comparison under the stated radial-force, EPM2011-residual, and galaxy-saturation assumptions. This is not a nested field solution, modern ephemeris refit, or Cassini pass.

## Signed Mercury comparison

The exact Gauss secular average for a constant radial acceleration is
\[
\left\langle\dot\varpi\right\rangle
=A_r\frac{\sqrt{1-e^2}}{na},
\]
where \(A_r>0\) is radially outward. For the D7 spherical positive-source branch, the static relation is
\[
\nabla\tilde\Phi=j(|\nabla\chi|/a_0)\nabla\chi
\]
with \(j>0\); the exterior Newtonian \(\nabla\tilde\Phi\) points outward. Since \(\Phi=\tilde\Phi+\chi\), the scalar contribution also increases the outward potential gradient. Matter acceleration is \(-\nabla\Phi\), so the added scalar acceleration is Sunward, i.e. \(A_r<0\), and the predicted perihelion contribution is **negative**.

At the live \(a_0=1.1607\times10^{-10}\,\mathrm{m\,s^{-2}}\), Mercury's constant-tail precession magnitude at \(\lambda_s\to0\) is **1.5444929 arcsec/century**, including \(e=0.205630\). The signed D7 prediction is therefore **−1.5444929 arcsec/century** at this limiting amplitude, and larger in magnitude for larger positive tail amplitude.

The EPM2011 supplementary Mercury residual is **−0.002 ± 0.003 arcsec/century**. Its 2σ interval is **[−0.008,+0.004]**. Because the D7 prediction is negative, the sign-matched edge is **−0.008 arcsec/century**, not +0.004. The sign-corrected magnitude violation factor is
\[
1.5444929/0.008=\mathbf{193.0616}.
\]
This is a dataset-specific comparison, not a universal bound or a full ephemeris refit. The often-copied 0.0016 arcsec/cy uncertainty belongs to Venus, not Mercury. The old 5.7×10⁵ dimensional/Q₂ ratio remains retracted.

## Exponent consequences

For a \(10^{11}M_\odot\) galaxy setting the unscreened saturation radius, the cubic \(r_V\propto M^{1/3}\) baseline now requires
\[
p_{\rm req}=\mathbf{1.773597}.
\]
The cubic Galileon supplies \(p=1.5\), so it still misses by 0.2736.

For pure \(G_2\) k-mouflage, \(r^2\mathcal J'(g^2)g\propto M\) and \(\mathcal J'\propto Y^{m/2}\) give \(p=2m/(m+1)\to2^-\) and \(r_V\propto M^{1/2}\). With that mass scaling, the required exponent is **2.535746**, above the available supremum 2.

For \(G_3=X^n\Box\phi\), the first-integral calculation gives \(p_{\rm available}=2-1/(2n)\) and \(r_V\propto M^{\alpha_n}\), \(\alpha_n=(2n-1)/(4n-1)\). Both change with n and are recomputed together:

| n | mass exponent α | p required | p available | gap |
|---:|---:|---:|---:|---:|
| 1 | 0.3333 | 1.7736 | 1.5000 | 0.2736 |
| 2 | 0.4286 | 2.1414 | 1.7500 | 0.3914 |
| 3 | 0.4545 | 2.2697 | 1.8333 | 0.4364 |
| 4 | 0.4667 | 2.3351 | 1.8750 | 0.4601 |
| 5 | 0.4737 | 2.3746 | 1.9000 | 0.4746 |
| 6 | 0.4783 | 2.4012 | 1.9167 | 0.4845 |
| 8 | 0.4839 | 2.4345 | 1.9375 | 0.4970 |
| 10 | 0.4872 | 2.4546 | 1.9500 | 0.5046 |
| 20 | 0.4937 | 2.4950 | 1.9750 | 0.5200 |
| 50 | 0.4975 | 2.5194 | 1.9900 | 0.5294 |
| 100 | 0.4987 | 2.5276 | 1.9950 | 0.5326 |
| ∞ | 0.5000 | 2.5357 | 2.0000 | 0.5357 |

This can be closed for the **continuous** \(n\ge1\) monomial family, not just sampled integers. Let \(D=\ln(r_{\rm MOND}(M_{\rm gal})/a_{\rm Merc})\), \(L=\ln(M_{\rm gal}/M_\odot)\), and \(B=-\ln(a_{\rm req}/g_{N,\rm Merc})\). Then
\[
p_{\rm req}(n)=\frac{B(4n-1)}{An+C},\quad A=4D-2L,\quad C=L-D.
\]
Thus
\[
\Delta'(n)=\frac{2BL}{(An+C)^2}-\frac1{2n^2}.
\]
For the stated inputs, \(A=39.2946\), \(C=2.84057\), \(\sqrt{4BL}=50.2370>A+C=42.1352\). Since \(An+C\le(A+C)n\) for all \(n\ge1\), \(\Delta'(n)>0\). The gap is already positive at n=1 (0.2736), so it remains positive for every real \(n\ge1\) and tends to 0.5357.

At dwarf masses with the cubic mass-scaling choice \(\alpha=1/3\), the requirement rises to **2.05425** at \(10^6M_\odot\) and **2.26974** at \(10^3M_\odot\), both above the available cubic \(p=1.5\).

## What this closes—and what it does not

This corrects the sign of the D7 scalar acceleration and the signed Mercury comparison. The exponent-level obstruction remains for the analyzed pure \(G_2\) k-mouflage and \(G_3\) monomial families under the stated galaxy-saturation and power-law assumptions. The BDEF \(p=3\) construction still relies on the Riemann-coupled structure excluded by \(c_T=c\).

It does **not** prove a full Horndeski/AeST no-go for arbitrary non-power-law functions, solve the nonlinear nested Sun–Milky-Way field equations, demonstrate a complete ephemeris fit, establish a universal perihelion bound, or choose the physical AeST branch. An aether-projected non-Horndeski extension and its degeneracy/tensor-speed conditions remain open.

Reproduce with python3 02_galaxy_dynamics/vainshtein_family_bounds.py; checks are in 02_galaxy_dynamics/test_vainshtein_family_bounds.py. Machine-readable output: 02_galaxy_dynamics/VAINSHTEIN_FAMILY_BOUNDS.json.
