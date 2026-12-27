# K(Q): early-instability saturation — where linear theory dies (2026-12-19)

- **Script:** `kq_flrw_early_saturation.py`
- **Numbers:** `KQ_FLRW_EARLY_SATURATION.json`
- **Builds on:** `KQ_FLRW_EARLY_TWOSPECIES_2026-12-19.md` (PR #521), which
  left tagged `[O]`: "the nonlinear fate of the early-time growing mode".
  This rung is that fate, quantified.
- **Question:** PR #519/#521 established a transient instability
  (`g ≈ +25`/e-fold at `k=10`, `a~1e-3`) in the physical two-species
  system, with `~10²⁶` attractor amplification. At what scale factor
  does the *physical* evolution — seeded by the corpus' own adiabatic
  ICs — actually go nonlinear, on which scales, and in which sector?

## Method

Same patched `two_species_corrected_2026-10-21.py` system as #521
(7 dof, `λ_s=1`, `w1e-7_r3e-3` vertex, res-nova background). Instead of
the state-transition matrix, integrate the **state itself** from
`ts.ics(a=3e-4, Φ0=−1e-5)` — the corpus' slaved leading-balance
adiabatic state, which sits at `χ≈0` (the growing mode's home) — to
`a=0.3`, LSODA `rtol 1e-8`, 800 log-samples. Because the system is
linear, one run gives all amplification factors; absolute crossings
scale with seed as `Δln a = ln(seed ratio)/g_eff`.

Nonlinear thresholds (estimates): `|δ|,|δ_r|,|Π_eff| ≥ 1`;
`|Φ| ≥ 0.1,1`; `|θ+α| = |χ/φ̇_b| ≥ 0.1,1` (fractional vector-sector
perturbation — the `K(Q)` Taylor-expansion breakdown scale);
`v/c = kθ/a ≥ 0.1,1`; `|G| ≥ 1`; `|E|/H ≥ 1`.

## Result: a critical wavenumber `k_crit ≈ 0.12–0.15 Mpc⁻¹`

First threshold crossing per `k` (earliest of all diagnostics):

| k [Mpc⁻¹] | first nonlinear `a` | `δ=1` at | `max|δ|` (a≤0.3) | `Φ_crit` for `δ→1` |
|---|---|---|---|---|
| 0.01 | — | never | 6.3e-3 | 1.6e-3 |
| 0.05 | — | never | 1.4e-2 | 7.0e-4 |
| 0.1 | — | never (peak 0.40 @ a≈0.025) | 0.40 | 2.5e-5 |
| 0.15 | — | **a ≈ 8.3e-3** | 2.9 | 3.5e-6 |
| 0.2 | — | a ≈ 5.3e-3 | 12.9 | 7.7e-7 |
| 0.25 | — | a ≈ 3.9e-3 | 44.4 | 2.3e-7 |
| 0.3 | **a ≈ 2.8e-3** (`G=1`) | a ≈ 3.1e-3 | 128 | 7.8e-8 |
| 1 | **a ≈ 8.1e-4** | a ≈ 8.4e-4 | 7.7e5 | 1.3e-11 |
| 3 | **a ≈ 4.1e-4** | a ≈ 4.2e-4 | 2.0e11 | 5.0e-17 |
| 10 | **a ≈ 3.2e-4** | a ≈ 3.3e-4 | 4.8e23 | 2.1e-29 |

(`Φ_crit` = primordial `|Φ0|` amplitude that would push `δ` to 1 —
seed-independent measure; our ICs used `|Φ0|=1e-5`.)

- **`k ≲ 0.1` survives**: `δ` peaks at `~0.4` around `a≈0.025` then
  decays/oscillates — `k=0.1` is *marginal*, seed-sensitive by ~3×.
- **`k ≳ 0.15` goes nonlinear within the first windows**: `δ=1` by
  `a~3e-3–8e-3` at `k~0.15–0.3`, and by `a~4e-4–8e-4` at `k~1–3`.
- **`k ≳ 3` is already dead at the floor**: first crossings at
  `a≈3.2–4.1×10⁻⁴` — inside the first window, plausibly *before* it.
  `K_Q/H ∝ a^{-3/2}` was larger earlier still, so the true onset for
  high `k` likely sits in the radiation era neither code covers.
- **`λ_crit = 2π/k_crit ≈ 45 Mpc` comoving** — the boundary sits
  between CMB scales (`k≲0.1`, `l≲1500`, safe) and galaxy-formation
  scales (`k~0.1–10`, dead). Suspicious placement, either way.

## Anatomy: excitation via the vector sector, manifestation in δ

Window-1 propagator eigen-decomposition (`k=10`, `[3e-4,1e-3]`,
`g=+18.6`):

- **Right eigenvector ≈ pure `δ`** — by window end the runaway lives
  entirely in the matter overdensity.
- **Left eigenvector concentrated on `(α, E, θ)`** — weights
  `{α:0.99, E:0.12, θ:0.09}` at `k=10`, `{α:0.97, θ:0.24, E:0.03}` at
  `k=1`; `δ, δ_r, θ_r, Φ` weights ≈ 0. The mode is *fed* by the
  vector/scalar sector and *expressed* as matter clustering.
- **Adiabatic ICs project weakly but sufficiently**: overlap
  `|w†ŷ0| ≈ 5.7e-3` (`k=10`), `6.7e-3` (`k=1`) — a ~150–400× seed
  suppression that is irrelevant against `e^{18}–e^{65}` growth.

This is the χ-sector instability made concrete: `χ≈0` slaved ICs are
orthogonal to the danger direction, but not protected — the vector
sector's own perturbations (`α,E,θ`) source it immediately.

## Controls

- **`cdm=True` skeleton** (dust+radiation, `E=α=0` enforced, same ICs):
  `k=10` reaches `max|δ|≈6.6e3` (vs AeST `4.8e23` — ~20 orders less);
  `k=1` reaches `~66` (vs `7.7e5`). Early-time readjustment transient
  then ordinary `δ∝a` growth. **The runaway lives in the `(E,α)`
  sector**, not the matter+radiation+Φ skeleton. (cdm `δ>1` at high
  `k` is ordinary small-scale nonlinearity, exaggerated by our
  scale-free `Φ0=1e-5` ICs — real seeds are transfer-suppressed.)
- **Driver tracking**: `K_Q/H` falls `237→0.29` across the five
  windows — the measured growth `g` tracks it (`+25` at `K_Q/H~48`,
  `~0.5` at `K_Q/H~0.3`). The "transient shutdown" of #521 is the
  `K_Q` driver weakening ∝ `a^{-3/2}`, not a stabilization.
- **Late-time caveat**: `θ+α` keeps growing to `~O(10–20)` by
  `a~0.14` at high `k` in the linear extrapolation — the vector
  sector does not even shut off where `δ` does.

## Interpretation and honest boundaries **[O]**

- **Linear theory is internally inconsistent for `k ≳ 0.15` on all
  post-`a_eq` scales probed.** This is no longer "an instability that
  might be a toy artifact" (#521 closed that) — it is a statement that
  *the linear truncation itself* cannot describe the early universe
  on galaxy scales and below.
- **Two live readings, undecided:**
  1. **Pathology**: the `K(Q)` Taylor truncation or the two-species
     closure misses a stabilizing term; the true nonlinear AeST
     dynamics regularizes it. No public nonlinear AeST code exists —
     this is the blocking gap.
  2. **The mechanism**: the vector/scalar sector going nonlinear on
     exactly galaxy scales could *be* the MOND regime announcing
     itself — AeST's raison d'être. A runaway `δ~10²³` is not a gentle
     transition, but the linear system cannot say what the nonlinear
     endpoint is.
- **`a < 3e-4` is genuinely unknown**: `K_Q/H` rises ∝ `a^{-3/2}`
  backward, so for `k ≳ 3` the onset plausibly precedes our floor —
  inside the radiation era where neither code's matter-era background
  applies. The instability may operate through all of
  matter–radiation equality, not just after it.
- Scale-free `Φ0=−1e-5` ICs exaggerate absolute amplitudes on small
  `k` (real seeds are Meszaros/transfer-suppressed ~`1e-7–1e-10` at
  `k~1–10`); irrelevant for `k ≳ 0.5` (`Φ_crit ~ 1e-11–1e-29`) but it
  moves `k_crit` by ~`±0.05` — the boundary is seed-sensitive exactly
  where growth is moderate.
- `λ_s=1`, one vertex, no baryons, no anisotropic stress, no
  backreaction — all carried caveats from #521 still apply.

## Reproduce

```
python3 kq_flrw_early_saturation.py   # ~5 min, writes KQ_FLRW_EARLY_SATURATION.json
```
