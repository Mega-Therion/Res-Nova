# K(Q): FLRW scalar dispersion — the rung PR #516 left open (2026-12-19)

- **Script:** `kq_flrw_dispersion.py`
- **Numbers:** `KQ_FLRW_DISPERSION.json`
- **Builds on:** `KQ_K2_INTERVAL_V2_2026-12-19.md` (PR #516, `cd408003`)
- **Question:** PR #516 verified the AeST scalar dispersion on Minkowski
  space (`c_s² = 3.75/K2`, `Mcal = 0.2449 Mpc⁻¹`) and flagged "FLRW
  corrections owed [O]". Does expansion renormalize `c_s²` or `M²` on
  the Cosh background — and which branch carries `δ`?

## Method

The published FLRW linear system — SZ Letter `arXiv:2007.00082`
eqs. 9–14, vendored from the corpus' validated
`cmb_aest/boltzmann_units_fixed_gammafix_2026-10-21.py` (the
`γ = φ̇_b Π/(1+w)` corrected version) — is linear, `dy/dt = A(k,a) y`
with `y = (δ, θ, ℰ_α, α)`. At fixed `(k,a)` the eigenvalues of `A` are
the local (WKB) exponents; complex pairs `s = σ ± iω` are propagating
modes. The acoustic branch is the largest-`ω` pair under
`ω ≤ 3(k/a)+1` (excludes the stiff `K_Q`-dominated vector mode, which
only exists at `a ≲ 3×10⁻³` where WKB fails anyway). Fitted:
`ω² = c_s²(a)·(k/a)² + M²(a)` over `k ∈ [10⁻³, 20] Mpc⁻¹`, `a ≥ 0.03`.

## Validation of the machinery itself

Taking the same system to its Minkowski limit (`H=0`, `K_Q=0`,
`φ̇_b=Q0`, `c_ad²=w=0`, gravity decoupled) reproduces the *Letter's*
`λ_s=0` dispersion exactly: `ω² = [(2−K_B)/(K_2K_B)]k² + (2−K_B)Q0²/K_B`
— `M²=0.03`, not the `λ_s=1` value `0.06`. **The Letter's FLRW system
carries no `λ_s`/`F_Y` term**; its Minkowski limit is `λ_s=0`.

## Result: no measurable FLRW renormalization at `a ≳ 0.1`

| vertex | K2 | `c_s²` fit (a=1) | Letter `λ_s=0` | `M` fit | Letter `λ_s=0` |
|---|---|---|---|---|---|
| SZ_fig1 | 834100 | 0.00000 | 3.6e-6 | 0.1734 | 0.17321 |
| w1e-8_r3e-3 | 118.4 | 0.02525 | 0.02533 | 0.1734 | 0.17321 |
| fl3e-8_r3e-3 | 37.5 | 0.07985 | 0.08009 | 0.1734 | 0.17321 |
| w1e-7_r3e-3 | 11.8 | 0.25253 | 0.25329 | 0.1734 | 0.17321 |
| w3e-7_r3e-3 | 3.95 | 0.75759 | 0.75986 | 0.1734 | 0.17321 |
| w1e-6_r3e-3 | 1.18 | 2.52529 | 2.53288 | 0.1734 | 0.17321 |

- **`c_s²` and `M²` are `a`-independent** for `a ≳ 0.1` (a=0.3 and a=1
  agree to 4 digits) and **`k`-independent** (fit rms ~1e-9–1e-12) — no
  running sound speed, no k-dependent correction in this sector.
- Agreement with the Letter-`λ_s=0` values is **≤0.7%** at `a=1`
  (residual ~0.3% systematic, likely fit bias/expansion remnant);
  `a=0.03` shows ~3–5% epoch dependence, converged by `a=0.1`.
- **The `λ_s=1` corpus values are NOT what this system carries** — the
  observed `c_s²` is exactly `0.8×` the `λ_s=1` Minkowski value because
  `1/(1+K_Bλ_s/2) = 0.8` at `λ_s=1`. That factor is the `F_Y`
  truncation, *not* an expansion effect.
- **Branch question answered for this sector**: the massive propagating
  mode is the acoustic branch; at low `k` its eigenvector polarizes
  into `(ℰ_α, α)` (the mass gap lives in the aether sector), crossing
  to `δ/θ`-dominated at high `k`. The near-zero Minkowski mode acquires
  an expansion-induced frequency `ω ~ 0.5H` at `a=0.03` decaying to
  `~10⁻³` by `a=0.1` and becoming real by `a=1` — consistent with a
  constraint/gauge artifact, not a propagating mode **[O]**.
- Growth rates: real eigenvalues `σ ~ ±H` — ordinary dust-like growth,
  no runaway at window parameters (`K_B=0.5`).

## Consequences for the K2 interval (PR #516)

1. **The interval is not modified by FLRW effects in the computed
   sector.** `c_s² ≈ const`, `M ≈ const` through the matter era — the
   feared "sound speed runs into the MPS window" scenario is absent.
2. For the `λ_s=1` completion the Minkowski values
   (`c_s² = 3.75/K2`, `Mcal = 0.2449`) remain the estimate; this run
   bounds the *expansion* correction at <1% but cannot see the `F_Y`
   sector at all.
3. `k_J`: with `c_s²` constant and `M ≈ 0.17–0.24 Mpc⁻¹` above the MPS
   window top (~0.2), the massive branch sits at `ω ≳ M` for all `k` —
   the Jeans cutoff stays above the linear-MPS range, consistent with
   D5 §3.3's conclusion, now with the FLRW dispersion computed rather
   than assumed.

## Honest boundaries **[O]**

- **`λ_s` truncation**: the Letter system has no `F(Y,Q)` term. The
  `λ_s=1` FLRW dispersion requires deriving the perturbed equations
  with `F_Y` retained — the genuine remaining rung.
- **Single-species Poisson closure** (AeST = only matter source):
  matter-era toy, not a Boltzmann solve; nothing quoted for `a < a_eq`.
- **`a < 0.03` not computed**: stiff `K_Q/(K_BH)` regime + WKB failure
  (`H ≳ ω`). The radiation era needs the real species anyway.
- The ~0.3% `c_s²` residual and the `a=0.03` epoch drift are reported,
  not fitted away.

## Reproduce

```
python3 kq_flrw_dispersion.py   # ~40 s, writes KQ_FLRW_DISPERSION.json
```
