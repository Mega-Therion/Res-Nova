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

## What this phase does not do

It does not choose the vacuum suppression. It does not pass Cassini. It does not derive \(a_0\). It does not alter \(\mu_{\mathrm{std}}\). The algebraic dust above is not the flux that satisfies both jobs.
