# K(Q): early matter-era FLRW perturbations — finite-time propagator (2026-12-19)

- **Script:** `kq_flrw_dispersion_early.py`
- **Numbers:** `KQ_FLRW_EARLY.json`
- **Builds on:** `KQ_FLRW_DISPERSION_LAMS1_2026-12-19.md` (PR #518)
- **Question:** PR #517/#518 computed the *local* eigenvalue dispersion
  for `a ≥ 0.03` and flagged `a < 0.03` as "stiff `K_Q` regime + WKB
  failure". RY's open item #2 named it: needs oscillation-averaged
  integration. This rung does exactly that.

## Why the local analysis fails at `a < 0.03` (measured)

Frozen-coefficient spectra inspected directly: at `a ≤ 3×10⁻³` the
system is dominated by `O(H)`–`O(10H)` **real** eigenvalues — overdamped
growth/decay with no clean acoustic pair at low `k` — and the
coefficients churn on e-fold timescales comparable to mode periods.
The `[0.03, 0.1]` control window confirms the propagator method
reproduces local eigenvalues where WKB holds (acoustic pair agrees to
~1%); in the earlier windows the two disagree by `O(1)` factors —
real growing modes convert into oscillatory growing pairs, and the
ultra-fast stiff mode (`~10²–10³` rad/e-fold locally) averages into a
slow `−0.5`/e-fold damped envelope.

## Method

For each window `W_j = [a_j, a_{j+1}]` (`5` windows spanning
`a ∈ [3×10⁻⁴, 0.1]`, the matter-era toy floor `a_eq ≈ 2.9×10⁻⁴`),
integrate the 4×4 state-transition matrix `Φ_j` of
`dy/d ln a = (A(k,a)/H(a))·y` with LSODA (`rtol 1e-8`), `Φ_j(a_j)=I`.
The propagator `U_j = Φ_j(a_{j+1})` gives the **exact** window-averaged
exponents for arbitrary initial data:

- growth `g_i = ln|μ_i|/Δln a` per e-fold
- phase `ν_i = arg(μ_i)/Δln a` rad/e-fold (`ω_phys = ν·H(a_mid)`)

Validation: `ln|det U|` vs `∫ tr(N) d ln a` (Liouville) agrees to
`9×10⁻⁹`; LSODA vs Radau(`1e-9`) eigenvalues identical on test cases.

Runs: `λ_s ∈ {0,1}`; vertices `w1e-7_r3e-3` (candidate point),
`SZ_fig1`, `w1e-6_r3e-3`; `k ∈ logspace(−3, 1, 13)`.

## Result: the early matter era is a transient instability

Dominant exponent `g` (growth/e-fold) by window, `w1e-7`, `λ_s=1`
(`ν` = phase/e-fold where oscillatory):

| k [Mpc⁻¹] | 3e-4–1e-3 | 1e-3–3e-3 | 3e-3–1e-2 | 1e-2–3e-2 | 3e-2–1e-1 |
|---|---|---|---|---|---|
| 0.001–0.01 | +1.74 | +1.98 | +1.78 | +0.7–1.2 | +1.1–1.2 |
| 0.022–0.046 | +1.8 | +2.0–2.1 | +1.8–2.0 | −0.06 | ~0 |
| 0.1–0.215 | +1.9–2.2 | +2.4–2.9 | +1.2–2.1 (+1.8j) | −0.1 | ~0 |
| 0.464–1.0 | +2.7–3.5 | +3.6–4.4 (+2.9j) | +3.1–4.5 (+2.6j) | −0.1 | ~0 |
| 2.15–4.64 | +4.8–10.3 | +9.5–15.5 (+2.9j) | +5.6–6.4 (+2.6j) | ~0 | ~0 |
| 10 | +18.6 | +25.5 (+2.9j) | +6.9 (+2.6j) | +0.3 | +0.01 |

- **Low `k` (`≲0.02`)**: a persistent real growing mode, `g ≈ +1.7–2.0`
  at `a ~ 10⁻³` easing to `+1.1` by `a ~ 0.05` — the early-era ancestor
  of the `χ≈0` (`θ≈−α`) mode found at `λ_s=1` in PR #518. `k`-independent,
  `F_Y`-blind (see below).
- **High `k` (`≳0.05`)**: violent *oscillatory* instability concentrated
  at `a ~ 10⁻³–3×10⁻³`: growth up to `+15–25`/e-fold with phase
  `ν ≈ 2.6–2.9` rad/e-fold. By `a ~ 0.02` it has shut off (`g ≤ ~0`);
  only the low-`k` growing mode remains.
- **`[0.03, 0.1]` control**: propagator reproduces the local acoustic
  pair (`g ≈ 0`, `ν ≈ 1.0` — the known damped `σ≈−10⁻⁴` mode) and the
  stiff mode appears only as its `−0.5`/e-fold damped envelope.

### Total dominant-mode amplification `a = 3×10⁻⁴ → 0.1` (`w1e-7`, `λ_s=1`)

| k | amplification |
|---|---|
| 0.001–0.01 | `~10³–10⁴` |
| 0.1 | `~1.4×10³` |
| 1 | `~1.5×10⁶` |
| 2.15 | `~9×10⁹` |
| 4.64 | `~9×10¹⁵` |
| 10 | `~4×10²⁵` |

(Attractor estimate — the fastest-growing direction per window;
saturation/nonlinear breakdown is immediate at high `k`.)

### `λ_s` and vertex dependence

- **`λ_s` is nearly irrelevant early**: dominant exponents agree to
  `<1%` in all early windows (`K_Q ~ 10²–10⁴` vs `F_Y·φ̇_b ~ 0.15`).
  The only visible `F_Y` effect is at `k=10`, `a~5×10⁻³` where the
  growth rate differs by ~18% (`8.0` vs `6.9`/e-fold).
- **`SZ_fig1` (`c_s²≈0`)**: real growth only — no oscillatory
  instability. The `ν≈2.9` phase requires finite sound speed; it is an
  *acoustic-sector* instability, not a pure vector one.
- **`w1e-6` (`c_s²≈3`)**: nearly identical to `w1e-7` — the instability
  is not a `c_s²>1` edge effect.

### Mode mixing is severe

Local vs propagator disagree by `O(1)` in windows 1–4: e.g. at `k=1`,
`[0.001,0.003]` local gives `{+3.55 real, +1.86±5.63j, −8.26}` while the
propagator gives `{+4.37±2.86j, +2.16±2.86j, +0.62, −8.14}` — a real
growing mode and a fast pair have merged into two growing oscillatory
pairs. The frozen-(k,a) eigenvalues are qualitatively wrong here.

## Interpretation and honest boundaries **[O]**

- **The instability is real within the toy** — it is not a fitting or
  branch-selection artifact; the propagator is exact for the stated
  system. But the system is the *single-species Poisson closure*
  (AeST = only matter source): no radiation (`a < a_eq` anyway), no
  baryon/photon physics, no nonlinear saturation. Whether this is a
  genuine AeST early-time instability or a toy artifact is **unresolved**
  — it joins the `χ≈0` growing mode as the second χ-sector puzzle.
- If physical, linear theory breaks down almost immediately at
  `k ≳ 0.05` — any statement about `a ≲ 0.01` requires the real
  multi-species system (or a nonlinear treatment), which does not
  exist publicly for AeST.
- The instability is **transient and self-limiting**: it shuts off by
  `a ~ 0.02`, so late-time linear physics (`a ≳ 0.03`, CMB, structure)
  is unaffected *within this toy*.
- `a < 3×10⁻⁴` remains out of scope (radiation era; the toy's matter
  assumption fails there anyway).
- Growth rates quoted are per-e-fold of `a`; `ν` rad/e-fold converts
  via `ω = ν·H(a_mid)`.

## Reproduce

```
python3 kq_flrw_dispersion_early.py   # ~10 min, writes KQ_FLRW_EARLY.json
```
