# Free-fall projector (2026-12-13)

Calculation only. It does not add a ruling and it does not replace R12.

## What was already in the corpus

R12 says a host acceleration that is constant across a system is free fall and is not an argument of μ_std. Separations feel the tide. R12 also says one free function of g is not claimed to do both the galaxy law and that removal. R1 keeps the galaxy law on catalogs and leaves the solar system to Newtonian gravity and GR. The older screening chase stays retired.

`AeSTStealthSector.lean` proves that in the free-fall frame, g^{00} = -1 and A^0 = 1, the projector P^{00} = g^{00} + A^0 A^0 is 0, so a purely timelike gradient has Y = 0. `TensorSpeed.lean` proves the Einstein-frame tensor speed is 1 for any Maxwellian coupling, because c_1 + c_3 = 0. The current-state ledger already records the constant-host solar quadrupole at +8.37σ and the galactic tide near 7.51×10^{-31} s^{-2}, inside the Park band.

## What this check adds

`free_fall_projector.py` exit 0.

- The Hessian of a linear potential is 0. Adding that potential to a tidal potential does not change the Hessian. The tide is the Hessian.
- With the ledger host 1.9×10^{-10} m s^{-2} at 8.2 kpc, g_e/R = 7.509×10^{-31} s^{-2}, which is -0.888σ from the Park centre 1.6±1.8×10^{-27} s^{-2}. The constant-host quadrupole 16.661×10^{-27} s^{-2} is +8.37σ, about 2.22×10^4 times the tide.
- μ_std of that host, at the canon a_0 = 1.1607×10^{-10} m s^{-2}, is 0.853. The constant is visible if it is handed to μ_std.
- For two collinear accelerations equal to a_0, μ_std(g) g fails additivity by 0.375 a_0. A response equal to g is additive. One function of the total g cannot delete a constant piece and remain μ_std.
- P^{00} = 0 and c_T^2 = 1 reproduce the two Lean facts above. The tensor-speed identity does not read Y.

## What this does not do

It does not derive the quasistatic galaxy equation from the AeST action in the free-fall frame. That bridge is still the one named in `PHYSICAL_ONTOLOGY_MAPPING_2026-12-12.md`. It does not refit SPARC, move a_0, or score the dwarfs again. The dwarf column already in the ledger, χ² = 306.1, is the sum of the 45 separate residuals. Each dwarf is scored on its own field. The constant-host column, χ² = 625.2, stays the extrapolation R1 placed outside the galaxy law.
