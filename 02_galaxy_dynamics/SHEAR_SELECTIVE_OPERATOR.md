# Shear-selective operator

**Date:** 2026-12-13
**Tier:** `[O]`. Definition and one obstruction. No solution is claimed.
**Parent:** the AQUAL action in `01_foundational_action/PRD_Relativistic_Extension.tex`, commit `6e6c3351`. The 2026-12-04 joint-feasibility verdict says every tested scalar route to SPARC + Cassini + \(c_T = c\) is empty, and names this operator as the remaining direction.

## What is being built

The galaxy sector is

\[
\nabla\cdot\left(\mu_{\mathrm{std}}\!\left(\frac{|\nabla\Psi|}{a_0}\right)\nabla\Psi\right)=4\pi G\rho_b.
\]

A relativistic parent has to keep that divergence, keep gravitational waves at \(c\), and keep \(|\gamma_{\mathrm{PPN}}-1|\) inside the Cassini band. A single scalar cannot do the last two at once with a SPARC-passing \(\mu\): its stress is \(\partial_i\varphi\,\partial_j\varphi\), so the traceless piece vanishes only when the gradient vanishes. The operator has to be a tensor flux. The divergence of the flux is the AQUAL equation. The traceless spatial stress of the flux is a separate choice.

## The split

Let \(J_i\) be the flux. The two jobs are

\[
\partial_i J_i = \rho_b,
\qquad
\Pi_{ij} = J_{(i} n_{j)} - \tfrac13\delta_{ij} J_k n_k,
\]

with the galactic requirement \(J_i = \mu_{\mathrm{std}}(|\nabla\Psi|/a_0)\,\partial_i\Psi/(4\pi G)\) wherever the rotation curve is scored, and the solar-system requirement \(\Pi_{ij}\to 0\) in the Sun's vacuum, where \(\nabla^2\Psi=0\) and \(|\nabla\Psi|\gg a_0\).

## Spherical reduction

For \(\Psi=\Psi(r)\),

\[
\nabla^2\Psi=\Psi''+\frac{2}{r}\Psi',
\qquad
E_{ij}E^{ij}=\frac23\left(\Psi''-\frac{1}{r}\Psi'\right)^2,
\]

where \(E_{ij}=\partial_i\partial_j\Psi-\frac13\delta_{ij}\nabla^2\Psi\). The divergence and the shear are two combinations of the same pair \((\Psi'',\Psi'/r)\). They are independent: a spherical mass distribution can change one without copying the other. So the split is meaningful inside a galaxy, not only for a non-spherical tide.

## Bullet toy, 2026-12-13

The algebraic dust built from the QUMOND residual of \(\mu_{\mathrm{std}}\),

\[
4\pi G\rho_{\mathrm{ph}}=\nabla\cdot\left((\nu-1)\nabla\Phi_N\right),
\]

was evaluated on a periodic \(96^3\) grid, box \(3000\,\mathrm{kpc}\), cell \(31\,\mathrm{kpc}\). Two Gaussians: galaxies at \(x=0\), gas downstream. \(a_0=1.1607\times 10^{-10}\,\mathrm{m\,s^{-2}}\). Lensing density is baryons plus phantom. The projected peak is the grid cell of the maximum.

| \(M_\star\) | \(M_{\mathrm{gas}}\) | separation | lensing, source = all baryons | lensing, gas left out of the source |
|---|---|---|---|---|
| \(5\times 10^{12}\) | \(5\times 10^{13}\) | 200 kpc | on the gas | 31 kpc off the gas, toward the galaxies |
| \(1\times 10^{13}\) | \(1\times 10^{14}\) | 200 kpc | on the gas | 31 kpc off the gas |
| \(2\times 10^{13}\) | \(2\times 10^{14}\) | 250 kpc | on the gas | on the gas |

When the gas is the heavier baryon, the lensing peak does not sit on the galaxies. Leaving the gas out of the phantom source moves the peak by one cell at the lighter masses and does not move it at the heavier mass, because the gas still lenses as itself. This algebraic dust does not put the Bullet lensing peak on the collisionless galaxies.

## The flux

The flux that is AQUAL where rotation curves are scored, and Newtonian where \(|\nabla\Psi|\gg a_0\), is

\[
J_i=\frac{1}{4\pi G}\,\mu_{\mathrm{std}}\!\left(\frac{|\nabla\Psi|}{a_0}\right)\partial_i\Psi,
\qquad
\partial_i J_i=\rho_b,
\qquad
\Phi=\Psi.
\]

\(\Phi=\Psi\) is the vanishing of the anisotropic stress: light and slow bodies read one potential, so \(\gamma_{\mathrm{PPN}}=\Phi/\Psi=1\). No scalar is added, and no second tensor is required. In the solar vacuum \(\mu_{\mathrm{std}}\to 1\), so \(J_i\to\partial_i\Psi/(4\pi G)\) and the equation is Poisson. At the solar limb, \(g_N\approx 274\,\mathrm{m\,s^{-2}}\) and \(a_0=1.1607\times 10^{-10}\,\mathrm{m\,s^{-2}}\), so \(x\approx 2.36\times 10^{12}\) and

\[
1-\mu_{\mathrm{std}}(x)\approx\frac{1}{2x^2}\approx 9\times 10^{-26}.
\]

For a spherical galaxy the divergence integrates at once,

\[
\mu_{\mathrm{std}}\!\left(\frac{|\Psi'|}{a_0}\right)\Psi'=\frac{GM(<r)}{r^2}.
\]

The Bullet toy still stands. If lensing is read from this same \(\Psi\), the lensing density is baryons plus the phantom already computed, and that peak sits on the gas. This flux is the galaxy-plus-solar object. It is not a Bullet lens.

## Lensing potential

Light deflection is

\[
\boldsymbol{\alpha}=\frac{2}{c^2}\int\nabla_\perp\Phi_L\,dl.
\]

The live optical map sets \(\Phi_L=\Psi\), the same potential as the flux above. The Bullet toy then puts the projected peak on the gas.

The potential that sits on the galaxies instead is the AQUAL potential of the collisionless density alone,

\[
\partial_i\left(\mu_{\mathrm{std}}\!\left(\frac{|\nabla\Psi_\star|}{a_0}\right)\partial_i\Psi_\star\right)=4\pi G\rho_\star,
\qquad
\Phi_L=\Psi_\star.
\]

The gas is not a source. On the same toy, \(\rho_\star+\rho_{\mathrm{ph}}[\rho_\star]\) peaks on the galaxies, within one cell of \(x=0\).

This \(\Phi_L\) is not adopted. A source that omits gas also omits the Sun, and the solar limb would not deflect light. The optical map already requires one metric shared by light and gravitational waves, and it requires lensing mass to equal dynamical mass galaxy by galaxy. \(\Phi_L=\Psi_\star\) breaks both. It is the expression that moves the toy peak, and it is the expression the solar system rules out.

## Scope

The claim stops at the flux. Galaxies and the solar system are scored with

\[
J_i=\frac{1}{4\pi G}\,\mu_{\mathrm{std}}\!\left(\frac{|\nabla\Psi|}{a_0}\right)\partial_i\Psi,
\qquad
\Phi=\Psi,
\]

and \(a_0\) the measured input. Cluster lensing offsets, including 1E 0657-56, are outside the claim. No collisionless density \(\rho_c\) is added. The potential \(\Phi_L=\Psi_\star\) is not adopted.
