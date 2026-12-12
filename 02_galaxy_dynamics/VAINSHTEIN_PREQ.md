# Vainshtein exponent, recomputed

**Tier:** the precession factor and `p_req` are `[D]` (`vainshtein_preq.py`, `VAINSHTEIN_PREQ.json`). The scaled quadrupole is not a field solution and is not a Cassini pass.

The  retracted  factor 5.7e5  is  not used.  Mercury's  constant-tail  precession at  the live a0 is 1.544 arcsec per century (including Mercury's eccentricity $e=0.205630$) against the repository-adopted 1.6 mas per century ($2\\sigma$) threshold, a factor 965.308. The Vainshtein exponent that brings that tail under the bound, with the Sun's radius capped by an unscreened 10^11 solar-mass galaxy, is p = 1.88819. A cubic Galileon supplies p = 1.5 and does not clear it.

The  live  failure of  mu_std  is the  external-field  quadrupole,  Q2 =  1.902e-26. Scaling that quadrupole by (r_MOND / r_V)^1.5 gives 3.38e-29, under the 2026 one-sigma ceiling 3.4e-27, and the exponent that scaling needs is only 0.408. That multiplication is not a solution of the nested field equation. Cassini is not passed. The catalogue stays closed.

The constant-radial-acceleration precession uses the Gauss secular average, including $\\sqrt{1-e^2}$. The operator-family extension is recorded in VAINSHTEIN_FAMILY_BOUNDS.md and VAINSHTEIN_FAMILY_BOUNDS.json. The 1.888 value is the eccentric-orbit cubic mass-scaling baseline; the required exponent must be recomputed together with each operator's mass-radius scaling. These remain exponent estimates, not nested solutions, a Cassini pass, or a D7 branch selection.
