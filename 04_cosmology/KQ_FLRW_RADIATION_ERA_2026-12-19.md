# K(Q): radiation-era extension — the instability turns on at horizon entry (2026-12-19)

- **Script:** `kq_flrw_radiation_era.py`
- **Numbers:** `KQ_FLRW_RADIATION_ERA.json`
- **Builds on:** `KQ_FLRW_EARLY_SATURATION_2026-12-19.md` (PR #522),
  which flagged: "for `k ≳ 3` the onset plausibly precedes `a_eq` —
  inside the radiation era neither code covers." This rung covers it.
- **Question:** does the χ-sector instability operate below
  matter–radiation equality, and does starting the physical ICs at
  `a=10⁻⁹` (instead of the `3×10⁻⁴` floor) move the nonlinearity
  boundary?

## Method

Same patched `two_species_corrected_2026-10-21.py` system as #521/#522
(7 dof, radiation a real species, `λ_s=1`, `w1e-7_r3e-3`). Integrate
the **state** from `ts.ics(a=10⁻⁹, Φ0=−1e-5)` — scale-free adiabatic —
to `a=0.3`, LSODA `rtol 1e-7`, 1500 log samples, and bin the **local**
growth `g(a) = d ln|y|/d ln a` per e-fold across 16 bins spanning
`10⁻⁹–0.3`. `a_eq ≈ 2.9×10⁻⁴`; horizon-entry estimate
`a_enter ≈ H0√Ω_r/k` (`k=10 → 2×10⁻⁷`, `k=0.01 → 2×10⁻⁴`).

Validation: binned `g` reproduces the #521 window exponents
(`k=10`: `+17.3` vs `+18.6` in `[3e-4,1e-3]`; `+23.6` vs `+25.5` in
`[1e-3,3e-3]`).

## Result: three-era structure

Local `g(a)` profile (state-norm growth per e-fold), rows = `k`:

| k | a≲1e-7 | ~1e-6–1e-4 | ~3e-4–1e-3 | 1e-3–3e-3 | ≳3e-3 |
|---|---|---|---|---|---|
| 0.01 | ~0 | 0.8–1.2 | 0.6 | 1.6 | ~1.0 |
| 0.03 | ~0 | 0.8–1.2 | 0.0 | 1.5 | 0.8→0.3 |
| 0.1 | ~0 | 0.8–1.2 | 1.6 | 1.1 | 4.2→0.7→−0.8 |
| 0.3 | ~0 | 0.9–1.9 | 1.0–1.8 | 4.0 | 3.7→0.4 |
| 1 | ~0 | 1.0–1.7 | 2.9–4.3 | 6.2 | 4.3→0.4 |
| 3 | ~0 | 1.6–2.9 | 4.4 | 11.0 | 4.7→0.4 |
| 10 | ~0 | 1.2–4.5 | 8.9 | 17.3 | 23.6→4.7→0.4→−0.4 |

- **`a ≲ 10⁻⁷` (deep radiation era, all `k` super-horizon): `g ≈ 0`** —
  the state is *frozen*, not growing. No instability operates there.
- **Horizon entry → `a_eq`**: `g` rises smoothly from ~0 to
  `O(1–9)` depending on `k` — a *gentle* sub-horizon radiation-era
  growth, strongest for high `k`. The instability "turns on" at
  horizon entry (`a_enter`), not at equality.
- **`a ~ 10⁻⁴ → 3×10⁻³`**: the violent matter-era spike
  (`g → +24` at `k=10`), then shutdown by `a ~ 0.02–0.03`
  (`g ~ 0.4 → −0.4`).

## Nonlinearity boundary moves — and nearly closes

`δ=1` crossings with ICs started at `a=10⁻⁹` (vs `3×10⁻⁴` in #522):

| k | #522 crossing | now | shift |
|---|---|---|---|
| 0.01 | never (a≤0.3) | **a ≈ 0.11** | late, via persistent low-k mode |
| 0.03 | never | never (max δ = 0.91) | — |
| 0.1 | never (peak 0.40) | **a ≈ 5.0e-3** | pushed over by radiation-era head start |
| 0.3 | a ≈ 3.1e-3 | **a ≈ 1.5e-3** | ~0.7 e-fold earlier |
| 1 | a ≈ 8.4e-4 | **a ≈ 4.8e-4** | ~0.6 e-fold earlier |
| 3 | a ≈ 4.2e-4 | **a ≈ 1.9e-4** | into radiation era |
| 10 | a ≈ 3.3e-4 | **a ≈ 7.3e-5** | `z ≈ 1.4×10⁴` — deep radiation era |

- **`k_crit` drops below 0.1**: `k=0.1` now crosses (`a≈5e-3`);
  `k=0.03` misses by a hair (`max δ = 0.909`). The boundary sits at
  `k_crit ≈ 0.02–0.05` for this IC normalization — and `k=0.01`
  crosses *late* (`a≈0.11`) through the persistent low-`k` growing
  mode (`g ≈ +1` sustained to `a=0.3`), a channel #522's shorter
  baseline could not see.
- **For `k ≳ 3` nonlinearity now sets in inside the radiation era**
  proper (`a < a_eq`), `z ~ 10⁴–10⁵` — before recombination, before
  the matter era the toy was built for.
- The deep-radiation-era freeze (`g≈0` for `a≲1e-7`) means there is
  no instability at inflationary/BBN scales in *this* system — the
  danger window is `a ~ 10⁻⁷ → 0.1`, i.e. horizon entry through the
  matter era.

## Interpretation and honest boundaries **[O]**

- **The pathology reading strengthens**: with the radiation era
  included, essentially the whole observable `k` range goes nonlinear
  — `k_crit ~ 0.02–0.05` and even the largest scales (`k=0.01`,
  `λ~600 Mpc` comoving) cross via the persistent growing mode by
  `a~0.1`. Only a sliver near `k~0.02–0.05` stays marginal.
- **But the caveats compound**: (a) radiation here is a
  *perfect fluid* — no Silk damping, no photon–baryon acoustic
  physics, no decoupling at `a~9×10⁻⁴`; real early-universe damping
  could suppress exactly the high-`k` tail this finds unstable.
  (b) The AeST background is extrapolated to `z ~ 10⁹`, far outside
  its tested regime. (c) Scale-free `Φ0=1e-5` ICs at `a=10⁻⁹` —
  real primordial seeds are scale-dependent.
- **Super-horizon freeze is a real check**: `g≈0` for
  `a≲1e-7` where all `k` are outside the horizon — the system does
  not manufacture growth acausally; the instability respects horizon
  entry, which is what a physical instability should do.
- The `k=0.01` late crossing needs a caveat of its own: at
  `k~0.01–0.03` the modes are near-horizon through much of the
  evolution; the SZ linear system is relativistic so the math holds,
  but the matter-era background extrapolation is weakest exactly
  there.

## Reproduce

```
python3 kq_flrw_radiation_era.py   # ~1 min, writes KQ_FLRW_RADIATION_ERA.json
```
