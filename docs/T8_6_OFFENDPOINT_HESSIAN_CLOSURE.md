# T8.6 — Off-endpoint Hessian: closed determinant, unique vertex

**Date:** 2026-12-19
**Lean:** `05_lean_formalization/AeSTOffEndpointHessian.lean`
**Checker:** `scripts/verify_t86_offendpoint_hessian.py` (4/4 PASS)
**Source:** Bridge 001J leftover; extends T7.3 / T8.5

## Result

For `U(ν) = Q₀²ν/(1 − ν/(2K₂))`, the coupled `(σ,ν)` Hessian off endpoint is

    H = [[2ν, 2σ], [2σ, −U''(ν)]],   U''(ν) = 8K₂²Q₀²/(2K₂ − ν)³

whose determinant collapses to the closed form `[P]`:

    det H = −4σ² − 16K₂²Q₀²ν/(2K₂ − ν)³

On the physical branch (`K₂ > 0`, `Q₀ ≠ 0`, `0 ≤ ν < 2K₂`):

| Statement | Tier |
|---|---|
| `det H ≤ 0` everywhere on the branch | `[P]` `det_nonpos_on_branch` |
| `det H = 0` iff `σ = 0 ∧ ν = 0` — the endpoint vertex is the **unique** rank-drop | `[P]` `det_eq_zero_iff_vertex` |
| Endpoint limit reproduces T7.3's `det = −4Q₀²` | `[P]` `det_at_vertex` |
| Full rank off endpoint ⇒ no new second-class pair, no new primary constraint | `[D]` (Legendre regularity consequence) |

## Consequence for the Dirac table

The T8.5 primary/secondary classification was endpoint-derived. Because the
reduced Hessian keeps full rank at every off-endpoint point of the physical
branch, the Legendre map stays regular there and **no new constraints can
appear off endpoint** — the T8.5 table is the complete reduced Dirac table on
the physical branch, not merely the endpoint one. The vertex remains the
special stratum (tangent-cone structure already in
`Bridge001DDiracSlice.lean`).

## Non-claims

- Reduced-sector finite-dimensional Hessian only. **No functional ADM Dirac
  algorithm** — H3-P1's "full functional Poisson expansion from the live
  reduced action" is still cited from Bridge 001H/BSZ, not re-derived
  term-by-term. That leg stays `[C]`.
- No global nonlinear stability (T7.8 scope holds).
- Branch restriction `ν < 2K₂` is the domain of `U`; nothing is claimed across
  the pole.
