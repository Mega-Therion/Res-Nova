# Lead [O]: carried (per-radian) versus closed (per-turn) loops (2026-12-03)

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
