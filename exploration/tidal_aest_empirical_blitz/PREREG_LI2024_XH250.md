# Pre-registration: frozen tidal-AeST on Li et al. (2024) eROSITA clusters

Written before `run_li2024_frozen_xh250.py`. One screen. No scan.

## Sample
- Source: Li et al. (2024), arXiv:2411.09735. Tables from https://github.com/PengfeiLi0606/pengfeili0606.github.io/raw/master/files/eROClusters.zip
- Local copy: `02_galaxy_dynamics/clusters/li2024_erosita/tables/`
- 21 clusters whose hydrostatic \(M(r)\) crosses both \(500\rho_c\) and \(200\rho_c\) inside the published 2 Mpc grid. J084257.5+362208 is out (\(R_{200}\) beyond 2 Mpc).
- Apertures and observed masses are read from `R500_R200_from_Mhydro.tsv`, solved with \(H_0 = 67.4\), \(\Omega_m = 0.315\).
- None of these 22 names is an X-COP cluster. The X-COP 12 are not refit.

## Model (one)
`R3` from the 2026-11-24 blitz: tidal-AeST with AeST dust \(\mu_0 = 1/(0.9895\,\mathrm{Mpc})\), cosmic supply cap \(M_{\mathrm{dust}}(r_v) \le 5.36\,M_b(r_v)\), screen
\[
S(x_H) = \bigl[1 + (x_{H,\mathrm{low}}/x_H)^2\bigr]^{-1}, \qquad x_{H,\mathrm{low}} = 250
\]
frozen. Baryons are the published gas mass times 1.09 (same 9% stellar fraction as the X-COP run). Gas density is the radial derivative of that baryon mass. No parameter is adjusted after this file is written.

## Pass
\(R_\Delta = M_{\mathrm{hydro}}(\Delta) / M_{\mathrm{model}}(\Delta)\).

CLOSES if and only if both are true at \(R_{500}\) and at \(R_{200}\):
- \(0.80 \le \mathrm{median}(R) \le 1.25\)
- at least 16 of 21 clusters have \(R \in [0.7, 1.4]\) (the same 9/12 fraction as the X-COP bar).

Otherwise FAILS. J073220.0+313748 is kept in the 21 even though its published \(M_{200}\) sits slightly under \(M_{500}\). It is not dropped after looking at \(R\).
