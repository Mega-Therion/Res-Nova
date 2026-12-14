# Lead [O]: carried (per-radian) versus closed (per-turn) loops (2026-12-03)

Status update 2026-12-11: `05_lean_formalization/SameTwoPi.lean` proves the conical zero and the thermal divisor are the same `2π`. Dividing only one horizon by that period is an extra rule, not a consequence of either closure. The three conditions below for a derivation remain unmet. No tier change.

Source: R.W. Yett's direction (session 2026-12-03), written up by Claude. Builds on `README.md` in this
folder, which shows that counting both horizon loops the same way gives a = cH0 (the 2pi cancels).

## Standard structure the lead rests on
- Euclidean Rindler plane: the horizon is the fixed point (0); our wedge sits at angle 0 (+1); the
  hidden wedge at angle pi, e^{i pi} = -1 (Bisognano-Wichmann); angle 2pi returns, fixing T = hbar a/(2 pi c k).
  The trit {-1, 0, +1} is this geometry. Unruh heat on one side exists because the other side is
  traced out ("a is because b wasn't").
- Bosons return +1 and fermions -1 after one loop (fermions need 4pi), so the same loop is already
  counted differently by different carriers.

## The lead (R.W. Yett's holonomic reading)
Position is known by carriage: you know you are at c because you were at b, and at b because you were
at a. Information is carried step by step around a holonomic loop. Such a carried loop accumulates
arc over radius, ds/r: radians (Euclid's measure). A loop that cannot be traversed, the cosmic horizon,
is known only as a whole period: turns (Eratosthenes' measure).

Candidate principle: the galaxy side is a carried loop (counted per radian); the cosmic horizon is a
closed loop (counted per turn). Equating them gives a = cH0/2pi.

## What would make it a derivation, not a relabel
1. A definition, from the action, of which loops are carried and which are closed, given before
   computing a0.
2. A second, independent prediction of the same rule (another place where carried vs closed must
   differ by 2pi), checked against data.
3. Pre-registration before either.

Status: [O]. No tier change.

## First check of condition 2: which horizon is the closed loop? (2026-12-03, arithmetic, post hoc)
The rule must name the closed loop. Two candidates, with a = c H_closed / 2pi:

| Closed loop | H_closed | a (H0=67.4) | a (H0=73) |
|---|---|---|---|
| Hubble sphere = flat-FRW apparent horizon | H0 | 1.0422e-10 | 1.1288e-10 |
| de Sitter event horizon of Lambda (Omega_L = 0.685) | H0 sqrt(Omega_L) | 0.8626e-10 | 0.9342e-10 |

Against the consistent-scale SPARC value 1.0796e-10 [0.9939, 1.1553] (H0 = 67.4 scale;
`02_galaxy_dynamics/a0_h0_scale_2026-12-03/`): the apparent horizon is inside the 68% interval; the
event horizon is below it. So the data pick the apparent horizon. That sits uneasily with "a closed loop
is one that cannot be traversed", since the apparent horizon can be crossed; the definition in
condition 1 must account for this. This is post hoc and does not count as condition 2.

The independent forward prediction the rule then makes: a0(z) = c H(z) / 2pi, tracking the apparent
horizon at each redshift. That is the existing O4 test, currently CONFOUNDED by the radial-normalization
degeneracy (`04_cosmology/O4_JWST_A0Z_RECORD_2026-11-26.md`). Breaking that degeneracy is the data
route to condition 2.

## Condition 2 against the data in hand: a0(z) already disfavours the n = 1 version (2026-12-03)

Frozen outputs only, plus a read-only per-bin recomputation with the frozen RC100 likelihood
(`04_cosmology/o4_highz_run.py` logic, `route = fdm`, a0 in 1e-10 m/s^2, Delta-chi2 = 1 intervals):

| Data | z (bin median) | a0_hat | information-weighted E(z) |
|---|---|---|---|
| RC100 bin 1 (N = 32) | 0.83 | 3.01 [2.67, 3.47] | 1.653 |
| RC100 bin 2 (N = 68) | 2.14 | 2.67 [2.47, 2.84] | 2.948 |

Within one survey and one method, a0 proportional to H(z) predicts a rise of x1.78 between the bins;
the data give x0.89. The frozen shape test rejects the H(z) shape at Delta-chi2 = -16.56 (4.1 sigma).
JWST (MSA-3D + ALPINE-CRISTAL) gives n = +0.15 [-0.31, +0.50]; RC100 + JWST together give
n = -0.34 [-0.62, -0.01] (`OPEN_PROBLEMS_AND_TESTS.md` O4). So the version of the rule in which the
closed loop is the source galaxy's own apparent horizon at its epoch (n = 1) is disfavoured by data
already in hand. A rescue would have to show a redshift-dependent bias of about x2.0 in a0_hat
between z ~ 0.8 and z ~ 2.1 inside RC100 (gas masses from scaling relations, pressure-support
corrections and f_DM modelling all trend with z). That is the specific thing a rescue must exhibit.

**The fork this leaves for the rule.** If a0 does not evolve (n ~ 0), the closed loop must be one that
does not change with the source's epoch:
- Lambda's event horizon tends to a fixed size, but its value is 17-25% low on either consistent
  distance scale (cH_Lambda/2pi = 0.863 vs 1.035 Planck scale; 0.934 vs 1.181 ladder scale). Disfavoured.
- A fixed present-epoch loop matches the value on both consistent scales (ratios 0.993 and 1.046;
  `02_galaxy_dynamics/a0_h0_scale_2026-12-03/ADDENDUM_SCALE_CONSISTENT.json`) and the flat shape.
  Then a0 is a constant that equals cH/2pi now, and the rule owes an account of why the present
  loop (or an epoch-independent quantity equal to it today) sets a constant felt at all epochs. Open.

**The normalization: settled as a property of the route (2026-12-03, pre-registered `ed1ca08d`).**
High-z a0_hat sits x2.4-5.6 above the local value, and RC100 and MSA-3D disagree at the same
redshift (3.0 vs 5.0 at z ~ 0.8-1.1). The same f_DM route was run at z ~ 0 on MaNGA DynPop
(Zhu et al. 2023, Paper I; Lu et al. 2024, MNRAS 530, 4474, Paper V) for 500 late-type galaxies
matched to RC100 in acceleration and stellar mass. It returns a0_hat = 4.41 x the local value with
stellar-population masses (the registered primary), 6.49 x with SED masses and 1.76 x with the JAM
dark-halo decomposition. RC100 on the same distance scale gives 2.38 x. All 18 registered variants
of the primary stay above the high-z level. Inside the matched sample a0_hat climbs with acceleration
(2.9 x to 7.5 x across quartiles). A baryon mass heavier by 0.18 dex, about the Salpeter-Chabrier
difference, would bring the z ~ 0 value down to the high-z level. So the high-z normalization is no
evidence that a0 changes with z: on every mass route the same method is already offset at z ~ 0,
by about two-thirds of the high-z offset in log (the IMF-free JAM decomposition) or by more than all
of it (both stellar-mass routes). The evidence on a0(z) is the within-survey shape above, and it does
not follow H(z). The fixed-present-epoch branch of the fork therefore faces no step at z ~ 0.6; why
the constant equals cH/2pi today stays open. Post hoc, the same data open a z ~ 0 question of their
own: no standard IMF brings this route to SPARC's a0 at R_e (Salpeter masses still read 1.36-2.69 x;
the IMF-free route reads 1.76 x), and the climb with acceleration has the shape of a constant
baryon-mass offset. Whether the residual is the dynamical modelling or the law is open [O].
Record: `04_cosmology/o4_dynpop_anchor_2026-12-03/RECORD.md` [D].
