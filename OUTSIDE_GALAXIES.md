# Newtonian gravity and GR in the high-acceleration regime

Date: 2026-10-31. Corrected 2026-11-30: the filename is historical. This note is block 2 of [`FRONT.md`](FRONT.md). Block 2 is the high-acceleration regime, not an exterior of the galaxy.

Standard Newtonian gravity and Einstein GR govern the local, solar-system, and intra-galactic interior scales, including local vacuum light cones. The galaxy law \(\mu(x)=x/\sqrt{1+x^2}\) governs the low-acceleration regime, the outer disk and the galactic rotation-curve scale. The galaxy law is not promoted into the high-acceleration regime. A screen that would let one formula cover both is not the task of this note, and \(\lambda\) and \(M\) are not fitted here.

The boundary is the unscreened run \(S=1\) in [`02_galaxy_dynamics/screen_mass_cassini.json`](02_galaxy_dynamics/screen_mass_cassini.json). That file's keys `unscreened_S_eq_1_sigma_2014` and `unscreened_S_eq_1_sigma_2026` are `5.3666…` and `5.7` against the 2014 window, and `9.7222…` and `10.2777…` against the 2026 window, at the two external-field values stored beside those keys. Those sigmas are the out-of-domain extrapolation. They mark where Block 3 stops. They are not a failure of the galaxy law. It does not replace earlier Cassini rows in [`CURRENT_STATE_READ_THIS_FIRST.md`](CURRENT_STATE_READ_THIS_FIRST.md), which use other anchors and other screens.

**Scope clarification (2026-11-21):** Under [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md), that unscreened \(S=1\) Saturn extrapolation marks the domain boundary where Block 3 stops (Block 2 keeps ordinary Newtonian gravity and GR in the high-acceleration interior regime); the Cassini external-field quadrupole is **not** a gate on or failure of the galaxy law \(\mu_{\mathrm{std}}\), and the agent-written joint `Cassini × SPARC` requirement is withdrawn. Computed Saturn extrapolation values remain archived strictly as out-of-domain extrapolation measurements.

What this note constrains:

- Block 3. \(\mu(x)=x/\sqrt{1+x^2}\) stays an axiom on galaxies. This note does not derive it and does not extend it.
- Block 1, [`IMPORTED_STANDARD_MODEL.md`](IMPORTED_STANDARD_MODEL.md). The imported fields couple to the general-relativistic metric in this regime. That coupling is part of the import.
- Block 4, [`SEAM.md`](SEAM.md). The seam is a general-relativistic calculation. It does not move this boundary, and this boundary does not set the mass in the yield.
