# K(Q): FLRW scalar dispersion at λ_s = 1 — F_Y retained (2026-12-19)

- **Script:** `kq_flrw_dispersion_lams1.py`
- **Numbers:** `KQ_FLRW_DISPERSION_LAMS1.json`
- **Symbolic receipt:** `cmb_aest/FY_PIECES_2026-12-19.json` +
  `cmb_aest/fy_check_2026-12-19.log` (re-run of
  `aest_flrw_rederivation_2026-10-21.py` with `∂E/∂F_Y` dumped)
- **Builds on:** `KQ_FLRW_DISPERSION_2026-12-19.md` (PR #517, `03ccc871`)
- **Question:** PR #517 computed the FLRW dispersion on the SZ Letter
  system, which carries **no `F_Y`/`λ_s` term** — its Minkowski limit is
  `λ_s = 0`. RY's open list named the `λ_s = 1` FLRW system as "the one
  real perturbation-sector gap". This rung closes it.

## Where F_Y actually enters (symbolic receipt)

Re-running the corpus action re-derivation with `F_Y` kept gives

```
∂E_varphi/∂F_Y = k²a·(−φ̄̇α − varphi)      = −k²a·χ
∂E_alpha/∂F_Y  = k²a·φ̄̇·(−φ̄̇α − varphi)  = −k²a·φ̄̇·χ
```

with `χ = varphi + φ̄̇α = φ̄̇(θ + α)` the same combination the Letter uses.
Since `E_alpha = −k²a·SZ14` (verified ratio, residual 0), the vector
equation becomes

```
K_B(Ė + HE) = [SZ RHS] − F_Y·φ̄̇·χ ,   F_Y = (2 − K_B)λ_s
```

and the on-shell check `SZ eq.9, eq.10 residuals = 0` was re-verified
**with `F_Y` kept in both field equations** — the fluid-sector equations
are `F_Y`-blind; `F_Y`'s entire perturbative effect funnels through the
single term `−F_Y·φ̄̇·χ` in the vector equation. The Poisson/constraint
sector is untouched (`F_Y·Y` is `O(ε²)` with no `O(ε)` metric
variation). This is exactly the modification already implemented in the
corpus' `two_species_corrected_2026-10-21.py:73` — now proven complete
for the scalar sector, not assumed.

## Numerical implementation

`matrix_lams(a,k,bg,λ_s)` = PR #517's matrix with one change: the `dE`
numerator gains `−FYv·pd·chi`, `FYv = (2−K_B)λ_s`. Everything else —
`δ`, `θ` equations, `Π`, single-species Poisson closure — is identical.
Same eigen-analysis, same acoustic-branch selection, same fit
`ω² = c_s²(k/a)² + M²`, same 6 vertices × 7 epochs × 45-k grid.

**G1 regression:** `λ_s = 0` reproduces `KQ_FLRW_DISPERSION.json`
bit-for-bit (`d_cs2 = d_M = 0` at all six vertices, a = 1).

## Result: F_Y rescales the FLRW dispersion exactly as Minkowski predicts

At every vertex and every fitted epoch (`a ≥ 0.03`):

| relation | observed | predicted |
|---|---|---|
| `c_s²(λ_s=1) / c_s²(λ_s=0)` | **1.2500** (≤0.02% off at a=0.03) | `(2 + K_Bλ_s)/2 = 1.25` |
| `M²(λ_s=1) − M²(λ_s=0)` | **+0.0300** Mpc⁻² | `(2−K_B)λ_sQ0²/K_B = 0.03` |

`a = 1` values vs the exact Minkowski `λ_s = 1` targets
(`c_s² = 3.75/K2`, `M = √0.06 = 0.24495`):

| vertex | K2 | `c_s²` fit | Minkowski | `M` fit | Minkowski |
|---|---|---|---|---|---|
| SZ_fig1 | 834100 | 0.00000 | ~0 | 0.2451 | 0.24495 |
| w1e-8_r3e-3 | 118.4 | 0.03157 | 0.03166 | 0.2451 | 0.24495 |
| fl3e-8_r3e-3 | 37.5 | 0.09981 | 0.10011 | 0.2451 | 0.24495 |
| w1e-7_r3e-3 | 11.8 | 0.31566 | 0.31661 | 0.2451 | 0.24495 |
| w3e-7_r3e-3 | 3.95 | 0.94698 | 0.94983 | 0.2451 | 0.24495 |
| w1e-6_r3e-3 | 1.18 | 3.15661 | 3.16610 | 0.2451 | 0.24495 |

- `c_s²` deviations from Minkowski are **−0.28% to −0.30%** — the same
  fit systematic PR #517 documented for `λ_s = 0`, not a new effect.
- `M` is high by **+0.06%** (`λ_s=0`: +0.11%).
- `c_s²` and `M²` remain `a`- and `k`-independent for `a ≳ 0.1`
  (a=0.3 vs a=1 agree to 4 digits; fit rms ~1e-8). The `a = 0.03`
  suppression is *identical in ratio* for both `λ_s` — an expansion
  effect, not an `F_Y` effect.
- **The `λ_s=1` FLRW dispersion is therefore the Minkowski one to
  <1%**: `c_s² ≈ 3.75/K2`, `M ≈ 0.2449 Mpc⁻¹`. The `F_Y` truncation
  factor `1/(1+K_Bλ_s/2) = 0.8` from PR #517 is now confirmed
  dynamically — turning `F_Y` on moves `c_s²` by exactly `1.25×` and
  `M²` by exactly `+0.03`.

## Growth-mode finding: the χ-orthogonal growing mode survives λ_s = 1

Growth scan (`max Re eig / H` per e-fold, `k ∈ [10⁻³, 20]`):

| epoch | λ_s=0 | λ_s=1 |
|---|---|---|
| a=0.03 | 1.18–1.24 | identical |
| a=0.1 | 1.19–1.22 | identical |
| a=0.3 | 1.19 | identical |
| a=1 | 0.695 | identical |

The fastest-growing mode sits at `k ~ 0.001–0.005` and its eigenvector
has `θ ≈ −α` to ~5 digits — i.e. **`χ = φ̄̇(θ+α) ≈ 0`**, `ℰ_α ≈ 0`,
`δ ~ 3%`. Since `F_Y` couples *only* through `χ`, this mode is
`F_Y`-blind by construction: identical eigenvalue to 4+ digits at both
`λ_s`. **The vector-sector growing mode flagged in
`SIGN_CONVENTION_REDERIVATION_2026-10-21.md` §3 persists at `λ_s = 1`** —
the "physical or toy artifact" question is now proven `λ_s`-independent.

Secondary effect at high `k`: at `k = 1`, `a = 1` the `λ_s=0` real
 growing/decaying `δ`-pair (`+5.1×10⁻⁵`, `−4.9×10⁻⁵`) becomes a weakly
oscillating near-marginal pair (`+1.0×10⁻⁶ ± 9.1×10⁻⁵i`) at `λ_s = 1` —
`F_Y` stabilizes the `χ`-coupled sector even though the `χ ≈ 0` mode is
untouched. (The `δ`-mode's `θ,α` admixture is ~10⁻⁴, but the `F_Y`
coefficient `F_Y·φ̄̇ ~ 0.15` exceeds `K_Q ~ 5×10⁻⁷` by ~10⁵, so even that
admixture is `F_Y`-controlled.)

## Consequences

1. **RY's open item #1 is closed**: the `λ_s = 1` FLRW perturbation
   system exists, is complete (symbolically proven), and its dispersion
   equals the Minkowski `λ_s = 1` values to <1% — the same bound PR #517
   proved for `λ_s = 0`. No expansion renormalization of `c_s²` or `M²`
   at either `λ_s`.
2. The K2-interval conclusion of PR #516 is unchanged and now covers the
   physical (`λ_s = 1`) sector: `c_s² ≈ const`, `M ≈ const` through the
   matter era.
3. The `χ ≈ 0` growing mode is the one sector `F_Y` cannot reach. Its
   status (physical instability vs single-species-toy artifact) is the
   natural next perturbation question — it survives every `λ_s`.

## Honest boundaries **[O]**

- **Single-species Poisson closure** (AeST = only matter source):
  matter-era toy, not a Boltzmann solve; nothing quoted for `a < a_eq`.
- **`a < 0.03` not computed**: stiff `K_Q` regime + WKB failure — the
  `a < 0.03` dispersion rung (RY's open item #2) is still owed and now
  needs oscillation-averaged integration.
- The ~0.3% `c_s²` fit systematic and the `a = 0.03` epoch drift are
  reported, not fitted away (identical at both `λ_s`).
- The `χ ≈ 0` growing mode's physical status is unresolved — flagged,
  not adjudicated.
- `F_Y` placement rests on the corpus action re-derivation
  (`aest_flrw_rederivation_2026-10-21.py`), which this run re-verified
  with `F_Y` retained; the Letter itself contains no `F_Y` term.

## Reproduce

```
python3 kq_flrw_dispersion_lams1.py   # ~80 s, writes KQ_FLRW_DISPERSION_LAMS1.json
# symbolic receipt (cmb_aest/, ~5 min):
python3 aest_flrw_rederivation_fy_check_2026-12-19.py   # writes FY_PIECES_2026-12-19.json
```
